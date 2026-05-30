import json
import asyncio
from datetime import datetime
from flask import current_app, g
from openai import OpenAI

from rust_agent_master.memory_mentor.app.entities.entities import (
    DictKnowledge,
    StudentKnowledgeCount,
    StudentCodeAnalysis,  # 新增：代码分析模型
    StudentComprehensiveGuidanceReport  # 新增：综合指导报告模型
)
from sqlalchemy.future import select
from sqlalchemy.exc import SQLAlchemyError
from sqlalchemy import update, insert  # 新增：数据库更新/插入操作
from sqlalchemy.dialects.postgresql import insert as pg_insert


class HttpClient:
    """
    异步HTTP客户端：专注于大模型API交互与学生知识点数据同步
    设计思路：通过配置初始化、API调用、响应解析、数据库更新的流程封装，
              实现"AI交互-数据处理-存储更新"的闭环，支持正式/测试双模式
    """

    def __init__(self, app):
        """
        初始化客户端：从Flask应用配置中加载大模型API参数，完成合法性校验
        参数：app - Flask应用实例（通过应用工厂模式创建，包含全局配置）
        核心逻辑：读取配置→设置默认值→校验必填项，确保API调用的基础条件
        """
        self.app = app  # 保存Flask应用实例，用于后续获取配置/日志

        self.api_key = app.config.get('SPARK_API_KEY', '')
        self.base_url = app.config.get('SPARK_BASE_URL', '')
        self.model = app.config.get('SPARK_MODEL', 'lite')
        self.model_display = app.config.get('SPARK_MODEL_DISPLAY', 'Spark Lite')

        if not self.api_key or not self.base_url:
            raise ValueError("❌ 未配置 SPARK_API_KEY 或 SPARK_BASE_URL（请在.env文件中补充）")

        self.client = OpenAI(api_key=self.api_key, base_url=self.base_url)

    async def _chat_completion(self, prompt: str, *, temperature: float = 0.2) -> str:
        """在线程池中调用同步 OpenAI SDK，避免阻塞当前事件循环。"""

        def _request() -> str:
            response = self.client.chat.completions.create(
                model=self.model,
                messages=[
                    {
                        "role": "system",
                        "content": "你是一个严谨的 Rust 教学助手。请严格遵循用户给定的输出格式，只返回任务需要的内容。"
                    },
                    {"role": "user", "content": prompt},
                ],
                temperature=temperature,
            )
            return (response.choices[0].message.content or "").strip()

        return await asyncio.to_thread(_request)

    async def check(self, raw_input: str) -> str:
        """
        AI输入有效性校验：判断用户输入是否与Rust学习相关
        核心逻辑：调用大模型API，强制返回"是"或"否"，确保结果可直接用于分支判断
        参数：raw_input - str，用户原始输入内容
        返回：str - "是"（相关）或"否"（不相关）
        异常：API调用失败、返回结果非预期时抛出异常（含日志追踪）
        """
        try:
            prompt = (
                "请判断下面这段学生输入是否与 Rust 学习或编程知识问答相关。"
                "只允许回答“是”或“否”，不要输出其他内容。\n\n"
                f"学生输入：{raw_input}"
            )
            result = await self._chat_completion(prompt, temperature=0.0)
        except Exception as e:
            current_app.request_logger.error(
                f"❌ AI check 接口调用失败：{str(e)}",
                extra={'request_id': g.request_id}
            )
            raise

        answer = result.strip() if result else ""
        if answer not in ["是", "否"]:
            current_app.request_logger.warning(
                f"check 接口返回非预期结果：{answer}（仅支持'是'/'否'）",
                extra={'request_id': g.request_id}
            )
            raise Exception(f"❌ check 接口返回非预期结果：{answer}（仅支持'是'/'否'）")

        current_app.request_logger.info(
            f"✅ AI check 校验完成，结果：{answer}",
            extra={'request_id': g.request_id}
        )
        return answer

    async def update_stu_knowledge_count(self, db_session, student_no: str, raw_input: str) -> None:
        """
        正式模式：更新学生知识点掌握情况（核心业务逻辑）
        流程：构造AI请求→调用API→解析响应→数据库Upsert（插入/更新）
        参数：
            db_session - SQLAlchemy异步会话对象（用于数据库操作）
            student_no - str，学生编号（唯一标识学生）
            raw_input - str，用户原始输入（用于AI分析知识点关联）
        异常：API调用失败、JSON解析失败、数据库操作失败时抛出异常（含回滚逻辑）
        """
        # 记录开始日志：关联学生编号和请求ID
        current_app.request_logger.info(
            f"🔧 开始处理学生 {student_no} 的知识点更新请求（模型：{self.model_display}）",
            extra={'request_id': g.request_id}
        )
        try:
            knowledge_result = await db_session.execute(
                select(DictKnowledge.knowledge_id, DictKnowledge.knowledge_name, DictKnowledge.knowledge_description)
                .order_by(DictKnowledge.knowledge_id.asc())
            )
            knowledge_rows = knowledge_result.all()
            knowledge_catalog = "\n".join(
                f"{row.knowledge_id}: {row.knowledge_name} - {row.knowledge_description or ''}"
                for row in knowledge_rows
            )
            prompt = (
                "你要从给定的 Rust 知识点字典里，识别学生提问涉及的知识点。"
                "只能返回 JSON，不要输出解释，不要使用 Markdown 代码块。\n"
                "返回格式必须是："
                '{"updated_result":[{"knowledge_id":1},{"knowledge_id":2}]}\n'
                "如果没有匹配知识点，返回：{\"updated_result\":[]}\n\n"
                f"知识点字典：\n{knowledge_catalog}\n\n"
                f"学生输入：{raw_input}"
            )
            content_str = await self._chat_completion(prompt, temperature=0.0)
        except Exception as e:
            current_app.request_logger.error(
                f"❌ 知识点更新 AI 接口调用失败：{str(e)}",
                extra={'request_id': g.request_id}
            )
            raise

        if not content_str or content_str.strip() == "":
            current_app.request_logger.error(
                "❌ AI 响应内容为空（无知识点更新数据）",
                extra={'request_id': g.request_id}
            )
            raise Exception("❌ AI 响应内容为空（无知识点更新数据）")

        cleaned_json_str = self.clean_json_code_block(content_str)

        current_app.request_logger.info(
            f"📥 AI 返回清理后内容：{cleaned_json_str}",
            extra={'request_id': g.request_id}
        )

        try:
            content_json = json.loads(cleaned_json_str)  # 解析为字典
        except json.JSONDecodeError as e:
            # 解析失败时，携带原始内容抛出异常（便于排查AI返回格式问题）
            raise Exception(f"❌ 解析 AI 响应 JSON 失败：{str(e)}，原始内容：{cleaned_json_str}")

        # 提取知识点更新数据：AI返回的updated_result字段（数组格式）
        mastery_update = content_json.get("updated_result", [])
        if not isinstance(mastery_update, list):
            raise Exception(f"❌ updated_result 应为数组，实际类型：{type(mastery_update)}")

        # 4. 数据库Upsert操作：插入新记录或更新现有记录
        current_app.request_logger.info(
            f"🔧 开始 Upsert 学生 {student_no} 的知识点数据（共 {len(mastery_update)} 条）",
            extra={'request_id': g.request_id}
        )

        # 获取本地时区当前时间（对齐Rust端时间处理逻辑，带时区信息）
        current_local_time = datetime.now().astimezone()

        # 3. 新增：数据库事务异常回滚（严格按要求添加，不改动原有循环逻辑）
        try:
            for item in mastery_update:
                result = await db_session.execute(
                    select(StudentKnowledgeCount.question_count).filter(
                        StudentKnowledgeCount.student_no == student_no,
                        StudentKnowledgeCount.knowledge_id == item["knowledge_id"]
                    )
                )
                existing_count = result.scalar()  # 无记录则返回None
                new_question_count = existing_count + 1 if existing_count is not None else 1

                stmt = pg_insert(StudentKnowledgeCount).values(
                    student_no=student_no,
                    knowledge_id=item["knowledge_id"],
                    question_count=new_question_count,
                    last_question_ts=current_local_time
                ).on_conflict_do_update(
                    index_elements=[StudentKnowledgeCount.student_no, StudentKnowledgeCount.knowledge_id],
                    set_={
                        "question_count": new_question_count,
                        "last_question_ts": current_local_time
                    }
                )
                await db_session.execute(stmt)
                current_app.request_logger.info(
                    f"✅ 知识点 {item['knowledge_id']} 已更新（提问次数：{new_question_count}）",
                    extra={'request_id': g.request_id}
                )

            # 提交事务：确保所有Upsert操作生效
            await db_session.commit()
            current_app.request_logger.info(
                f"🎉 学生 {student_no} 的知识点更新完成",
                extra={'request_id': g.request_id}
            )
        except SQLAlchemyError as e:
            # 数据库操作异常时回滚事务
            await db_session.rollback()
            current_app.request_logger.error(
                f"❌ 数据库 Upsert 操作失败，已回滚事务：{str(e)}",
                extra={'request_id': g.request_id},
                exc_info=True
            )
            raise  # 向上层抛出异常

    async def update_stu_code_analysis(self, db_session, student_report) -> None:
        """
        处理学生代码分析数据，生成综合指导报告并更新数据库
        流程：查询历史记录→构造AI提示→调用API→更新指导报告与代码分析表
        参数：
            db_session - SQLAlchemy异步会话对象
            student_report - 学生代码分析请求参数（含grade、knowledge_mastery等字段）
        异常：API调用失败、数据库操作失败时抛出异常（含事务回滚）
        """
        student_no = student_report['student_no']
        current_app.request_logger.info(
            f"🔧 开始处理学生 {student_no} 的代码分析情况更新请求",
            extra={'request_id': g.request_id}
        )

        # 1. 查询历史代码分析记录（最近2条）
        result = await db_session.execute(
            select(StudentCodeAnalysis.grade, StudentCodeAnalysis.knowledge_mastery,
                   StudentCodeAnalysis.code_error, StudentCodeAnalysis.evaluate_report,
                   StudentCodeAnalysis.advice, StudentCodeAnalysis.update_time)
            .filter(StudentCodeAnalysis.student_no == student_no)
            .order_by(StudentCodeAnalysis.update_time.desc())
            .limit(2)
        )
        history_records = result.all()

        history_records_reversed = history_records[::-1] # 先反转（非原地反转，而是创造了新列表） 现在是从旧到新，直接append就可以了

        current_app.request_logger.info(
            f"[代码分析] 获得历史分析数据，共 {len(history_records)} 条",
            extra={'request_id': g.request_id}
        )

        # 2. 构建历史数据列表（含当前报告）
        history_data = []
        for record in history_records_reversed:
            history_data.append({
                "grade": record.grade,
                "knowledge_mastery": record.knowledge_mastery,
                "code_error": record.code_error,
                "evaluate_report": record.evaluate_report,
                "advice": record.advice,
                "update_time": record.update_time.isoformat()
            })
        # 添加当前报告
        history_data.append({
            "grade": student_report['grade'],  # 替换student_report.grade
            "knowledge_mastery": student_report['knowledge_mastery'],  # 替换.student_report.knowledge_mastery
            "code_error": student_report['code_error'],  # 替换.student_report.code_error
            "evaluate_report": student_report['evaluate_report'],  # 替换.student_report.evaluate_report
            "advice": student_report['advice'],  # 替换.student_report.advice
            "update_time": datetime.now().astimezone().isoformat()
        })

        prompt = (
            f"请根据以下学生 {student_no} 的历次代码分析结果，生成一份中文综合学习指导报告。"
            "输出为纯文本，不要使用 Markdown 代码块。"
            "内容应包括：整体进步趋势、当前主要问题、下一步学习建议、鼓励性总结。\n\n"
        )
        for idx, item in enumerate(history_data, 1):
            prompt += f"第 {idx} 次\n"
            prompt += f"成绩评分：{item['grade']}\n"
            prompt += f"知识点掌握程度：{item['knowledge_mastery']}\n"
            prompt += f"代码错误原因：{item['code_error']}\n"
            prompt += f"评估报告：{item['evaluate_report']}\n"
            prompt += f"后续建议：{item['advice']}\n"

        current_app.request_logger.info("[代码分析] 构建 Spark 请求", extra={'request_id': g.request_id})

        try:
            guidance_report = await self._chat_completion(prompt, temperature=0.4)
        except Exception as e:
            current_app.request_logger.error(
                f"❌ 代码分析 AI 接口调用失败：{str(e)}",
                extra={'request_id': g.request_id}
            )
            raise

        # 6. 校验指导报告非空
        if not guidance_report or guidance_report.strip() == "":
            current_app.request_logger.error(
                "❌ AI 响应内容为空（无指导报告数据）",
                extra={'request_id': g.request_id}
            )
            raise Exception("❌ AI 响应内容为空（无指导报告数据）")

        current_app.request_logger.info(
            f"[代码分析] 开始更新学生 {student_no} 的综合指导情况",
            extra={'request_id': g.request_id}
        )

        # 7. 数据库事务处理（更新旧报告、插入新报告和代码分析记录）
        try:
            # 将旧的综合指导报告设为无效
            await db_session.execute(
                update(StudentComprehensiveGuidanceReport)
                .where(StudentComprehensiveGuidanceReport.student_no == student_no)
                .values(is_enabled=False)
            )

            # 2. 修正：手动构造综合指导报告字典（只含表字段）
            current_local_time = datetime.now().astimezone()  # 统一获取时间，避免重复计算
            new_guidance_data = {
                "student_no": student_no,
                "guidance_report": guidance_report,
                "update_time": current_local_time,
                "is_enabled": True
            }
            await db_session.execute(
                insert(StudentComprehensiveGuidanceReport).values(**new_guidance_data)
            )

            current_app.request_logger.info(
                f"[代码分析] 学生 {student_no} 综合指导情况更新完毕",
                extra={'request_id': g.request_id}
            )

            # 插入新的代码分析记录
            new_code_analysis_data = {
                "student_no": student_no,
                "grade": student_report['grade'],
                "knowledge_mastery": student_report['knowledge_mastery'],
                "code_error": student_report['code_error'],
                "evaluate_report": student_report['evaluate_report'],
                "advice": student_report['advice'],
                "update_time": current_local_time
            }
            await db_session.execute(
                insert(StudentCodeAnalysis).values(**new_code_analysis_data)
            )

            current_app.request_logger.info(
                f"[代码分析] 成功完成 {student_no} 的代码分析表更新",
                extra={'request_id': g.request_id}
            )

            # 提交事务
            await db_session.commit()
        except SQLAlchemyError as e:
            await db_session.rollback()
            current_app.request_logger.error(
                f"❌ 数据库操作失败，已回滚事务：{str(e)}",
                extra={'request_id': g.request_id},
                exc_info=True
            )
            raise
        except Exception as e:
            await db_session.rollback()
            current_app.request_logger.error(
                f"❌ 处理过程中发生异常，已回滚事务：{str(e)}",
                extra={'request_id': g.request_id},
                exc_info=True
            )
            raise


    def clean_json_code_block(self, content: str) -> str:
        """
        辅助工具：清理AI响应中的JSON代码块标记（如```json ```）
        问题场景：AI可能返回带代码块包裹的JSON（如```json {"key": "value"} ```），导致解析失败
        参数：content - AI返回的原始content字符串
        返回：str - 清理后的纯JSON字符串
        """
        content = content.strip()  # 去除首尾空白
        # 移除开头的```json或```JSON标记
        if content.startswith(("```json", "```JSON")):
            content = content[len("```json"):].strip()
        # 移除结尾的```标记
        if content.endswith("```"):
            content = content[:-3].strip()
        return content
