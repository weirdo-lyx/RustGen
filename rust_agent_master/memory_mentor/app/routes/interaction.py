# 导入Flask核心组件：
# Blueprint：创建模块化路由蓝图，集中管理交互类接口（便于维护和拆分）
# request：获取HTTP请求信息（查询参数、请求体、请求方法等）
# jsonify：快速构建JSON格式响应，自动设置Content-Type为application/json
# current_app：获取当前Flask应用实例，用于访问配置、日志器等全局资源
# g：Flask请求级上下文对象，存储当前请求的共享数据（如request_id）
import json

from flask import Blueprint, request, jsonify, current_app, g
# 导入Pydantic数据验证相关组件：
# BaseModel：定义数据验证模型的基类，规范请求/响应数据结构
# ValidationError：数据验证失败时抛出的异常
# field_validator：字段级自定义验证装饰器，用于实现个性化参数校验逻辑
from pydantic import BaseModel, ValidationError, field_validator
# 导入枚举类基类：用于定义固定选项的枚举类型（如题目类型）
from enum import Enum
# 导入列表类型注解：用于标注参数/返回值的列表类型（如List[str]）
from typing import List, Optional
# 导入时区处理库pytz：解决时区转换问题，避免"无可用时区"错误，支持跨时区时间统一处理
import pytz

# 导入SQLAlchemy异步查询工具：
# select：构建查询语句的核心函数（异步模式）
# and_：逻辑与运算符，用于组合多个查询条件
from sqlalchemy.future import select
from sqlalchemy import and_,func

# 导入核心工具与服务：
# run_async_task：全局事件循环的异步任务执行函数，适配同步路由调用异步函数
# get_db：数据库会话依赖生成器，提供异步数据库会话（自动管理会话生命周期）
# HttpClient：AI服务交互客户端，用于与各类智能体（知识问答、代码分析等）通信
from rust_agent_master.memory_mentor.app.utils.global_loop_manager import run_async_task
from rust_agent_master.memory_mentor.app import get_db
from rust_agent_master.memory_mentor.app.services.chat import HttpClient
# 导入数据库模型类：对应数据库表结构，用于ORM查询与数据操作
from rust_agent_master.memory_mentor.app.entities.entities import (
    StudentKnowledgeCount,  # 学生知识点统计模型
    DictKnowledge,  # 知识点字典模型
    StudentComprehensiveGuidanceReport,  # 学生综合指导报告模型
    KnowledgePointsForPractice,  # 练习用知识点模型
    Questions,  # 练习题目模型
    StudentTimestamp, StudentAskQuestions, StudentCodeAnalysis, StudentPracticeAttempt
)
# 导入时间戳相关服务与枚举：
# insert_student_timestamp：更新或插入学生操作时间戳的核心函数
from rust_agent_master.memory_mentor.app.services.ope_student_timestamp import insert_student_timestamp
# 导入datetime工具：用于时间戳生成、时间计算（如时间阈值、时区转换）
from datetime import datetime, timedelta

# 创建交互类接口蓝图：
# 蓝图名称：'interaction'（标识蓝图用途）
# __name__：当前模块名，Flask用于定位蓝图资源
# URL前缀为空：接口路径直接以/interaction开头（在路由装饰器中定义）
# 核心作用：管理学生与各类智能体（知识问答、代码分析、练习生成等）的交互接口
interaction_bp = Blueprint('interaction', __name__,url_prefix='/api/interaction')






# ===================== 知识问答接口 - 模型 + 接口 =====================
class StudentRawInput(BaseModel):
    """知识问答接口（/interaction/knowledge-query）POST请求体验证模型"""
    student_no: str  # 学生编号（业务主键，必填项）
    raw_input: str  # 用户原始输入（学生的知识点提问内容，必填项）

    @field_validator('student_no')
    def validate_student_no(cls, v):
        """学生编号校验逻辑：去除前后空白后不可为空字符串"""
        if not v.strip():
            raise ValueError("学生编号（student_no）不能为空")
        return v

    @field_validator('raw_input')
    def validate_raw_input(cls, v):
        """用户输入校验逻辑：去除前后空白后不可为空字符串（确保有有效提问内容）"""
        if not v.strip():
            raise ValueError("提问内容（raw_input）不能为空")
        return v

@interaction_bp.route('/knowledge-query', methods=['POST','OPTIONS'])
def interact_with_knowledge_query():

    if request.method == "OPTIONS":
        # 使用 jsonify 创建空响应，然后添加头部
        response = jsonify({})
        response.headers.add("Access-Control-Allow-Origin", "*")
        response.headers.add("Access-Control-Allow-Headers", "*")
        response.headers.add("Access-Control-Allow-Methods", "*")
        response.headers.add("Access-Control-Max-Age", "3600")
        return response

    '''
        直接为这个接口，手动处理 OPTIONS 请求（预检请求） ------ CORS 跨域资源共享
        CORS 是浏览器采取的安全机制，只有这个接口会让浏览器调用（js代码），因此直接进行手动处理即可！
        其余的接口都是在后端（Python代码）调用的，不用担心会有这样的问题
    '''



    """
    学生与知识问答智能体交互接口（URL：/interaction/knowledge-query）
    核心功能：接收学生的知识点提问，校验输入有效性，更新知识点提问统计和交互时间戳
    请求方式：POST
    请求体：{"student_no": "学生编号", "raw_input": "提问内容"}
    响应格式：JSON（包含状态、提示信息、请求ID）
    """
    # 初始化数据库会话相关变量，用于后续资源清理（避免资源泄露）
    db_session_generator = None  # 数据库会话生成器（存储get_db()返回的异步生成器）
    db_session = None  # 数据库会话实例（实际用于执行SQL操作）

    try:
        # 1. 验证请求体参数：通过Pydantic模型校验数据格式和合法性
        input_data = StudentRawInput(**request.json)
        student_no = input_data.student_no  # 提取校验后的学生编号
        raw_input = input_data.raw_input  # 提取校验后的提问内容

        # 2. 记录请求接收日志：关联请求ID，便于链路追踪
        current_app.request_logger.info(
            f"📥 收到知识问答请求 - 学生：{student_no}，提问内容：{raw_input}",
            extra={'request_id': g.request_id}
        )

        # 3. 初始化AI客户端：用于与知识问答智能体通信，校验输入有效性
        client = HttpClient(current_app)
        # 调用AI客户端校验输入：判断是否为有效知识点提问（同步执行异步方法）
        check_result = run_async_task(client.check(raw_input))
        current_app.request_logger.info(
            f"✅ 知识问答输入校验结果：{check_result}",
            extra={'request_id': g.request_id}
        )

        if check_result == "是":
            # 4. 有效输入处理：更新知识点统计和时间戳
            current_app.request_logger.info(
                f"🔧 学生 {student_no} - 提问内容有效，执行知识点更新逻辑",
                extra={'request_id': g.request_id}
            )

            # 5. 获取数据库异步会话：用于执行SQL操作（更新统计、时间戳）
            db_session_generator = get_db()
            db_session = run_async_task(db_session_generator.__anext__())

            # 6. 更新学生知识点提问统计：累计提问次数、更新最后提问时间
            run_async_task(client.update_stu_knowledge_count(db_session, student_no, raw_input))



            # 8. 提交事务：确保上述更新操作持久化到数据库
            run_async_task(db_session.commit())
            current_app.request_logger.info(
                f"🎉 学生 {student_no} - 知识问答交互流程执行完成",
                extra={'request_id': g.request_id}
            )

            # 9. 返回成功响应
            return jsonify({
                "status": "success",
                "message": "和知识问答智能体的交互逻辑成功完成",
                "request_id": g.request_id
            })
        else:
            # 无效输入处理：直接返回成功响应，跳过后续业务逻辑
            current_app.request_logger.info(
                f"ℹ️ 学生 {student_no} - 提问内容无效，跳过知识点更新逻辑",
                extra={'request_id': g.request_id}
            )
            return jsonify({
                "status": "success",
                "message": "无效输入，跳过后续逻辑",
                "request_id": g.request_id
            })

    except ValidationError as e:
        # 捕获参数验证失败异常：返回400错误，包含具体错误详情
        current_app.request_logger.error(
            f"❌ 知识问答请求参数验证失败：{e.errors()}",
            extra={'request_id': g.request_id}
        )
        return jsonify({
            "status": "error",
            "message": "请求参数错误，请检查学生编号和提问内容是否合法",
            "errors": e.errors(),  # Pydantic自动生成的错误详情（字段、错误原因）
            "request_id": g.request_id
        }), 400

    except Exception as e:
        # 捕获所有其他异常（如数据库操作失败、AI客户端通信异常等）
        current_app.request_logger.error(
            f"❌ 知识问答接口处理失败：{str(e)}",
            extra={'request_id': g.request_id},
            exc_info=True  # 记录完整异常堆栈，便于后端定位根本问题
        )
        return jsonify({
            "status": "error",
            "message": f"服务器错误：{str(e)}（如需帮助，请提供request_id）",
            "request_id": g.request_id
        }), 500

    finally:
        # 10. 资源清理：确保数据库会话和生成器正确关闭，释放资源
        if db_session:
            try:
                run_async_task(db_session.close())  # 关闭数据库会话，归还连接池
                current_app.request_logger.info("✅ 知识问答数据库会话已关闭", extra={'request_id': g.request_id})
            except Exception as close_err:
                # 捕获会话关闭异常，记录警告日志（不中断流程）
                current_app.request_logger.warning(f"⚠️  关闭知识问答数据库会话失败：{str(close_err)}",
                                                   extra={'request_id': g.request_id})

        if db_session_generator:
            try:
                run_async_task(db_session_generator.aclose())  # 关闭会话生成器
            except Exception as aclose_err:
                pass






# **************************************************************
# **************************************************************
# **************************************************************





# ===================== 代码分析接口 - 模型 + 接口 =====================
class StudentCodeAnalysisParam(BaseModel):
    """代码分析接口（/interaction/code-analysis）POST请求体验证模型"""
    student_no: str  # 学生编号（业务主键，必填项）
    grade: int  # 代码评估等级（量化代码质量，范围1-100）
    knowledge_mastery: str  # 知识点掌握情况描述（分析代码体现的知识点掌握程度）
    code_error: str  # 代码错误详情（记录语法/逻辑错误及位置信息）
    evaluate_report: str  # 代码综合评估报告（对代码质量、规范性的整体评价）
    advice: str  # 代码改进建议（针对错误和不足的优化方向）

    @field_validator('student_no')
    def validate_student_no(cls, v):
        """学生编号校验逻辑：去除前后空白后不可为空字符串"""
        if not v.strip():
            raise ValueError("学生编号（student_no）不能为空")
        return v

    @field_validator('grade')
    def validate_grade(cls, v):
        """代码评估等级校验逻辑：必须在1-100的有效范围内"""
        if v < 1 or v > 100:
            raise ValueError("代码评估等级（grade）必须在1-100之间")
        return v

    @field_validator('knowledge_mastery', 'code_error', 'evaluate_report', 'advice')
    def validate_not_empty(cls, v):
        """多字段通用校验逻辑：去除前后空白后不可为空字符串（确保核心信息完整）"""
        if not v.strip():
            # 动态获取当前校验的字段名，生成精准错误提示
            field_name = cls.model_fields[cls._get_validator_field()].name
            raise ValueError(f"{field_name}字段不能为空或仅含空格")
        return v

@interaction_bp.route('/code-analysis', methods=['POST','OPTIONS'])
def interact_with_code_analysis():
    """
    学生与代码分析智能体交互接口（URL：/interaction/code-analysis）
    核心功能：接收学生的代码分析结果数据，更新数据库中的代码分析记录和交互时间戳
    请求方式：POST
    请求体：包含学生编号、代码评估等级、知识点掌握情况等核心字段
    响应格式：JSON（包含状态、提示信息、请求ID）
    """


    if request.method == "OPTIONS":
        # 使用 jsonify 创建空响应，然后添加头部
        response = jsonify({})
        response.headers.add("Access-Control-Allow-Origin", "*")
        response.headers.add("Access-Control-Allow-Headers", "*")
        response.headers.add("Access-Control-Allow-Methods", "*")
        response.headers.add("Access-Control-Max-Age", "3600")
        return response


    db_session_generator = None
    db_session = None

    try:
        # 1. 验证请求体参数：通过Pydantic模型校验数据完整性和合法性
        input_data = StudentCodeAnalysisParam(**request.json)
        student_no = input_data.student_no
        # 构造学生代码分析报告字典：整合所有核心字段，便于后续数据库操作
        student_report = {
            "student_no": student_no,
            "grade": input_data.grade,
            "knowledge_mastery": input_data.knowledge_mastery,
            "code_error": input_data.code_error,
            "evaluate_report": input_data.evaluate_report,
            "advice": input_data.advice,
            "update_time": datetime.now(pytz.UTC)  # 统一使用UTC时间（带时区），确保时间一致性
        }

        # 2. 记录请求接收日志
        current_app.request_logger.info(
            f"📥 收到代码分析请求 - 学生：{student_no}，代码评估等级：{student_report['grade']}",
            extra={'request_id': g.request_id}
        )

        # 3. 初始化AI客户端：用于调用代码分析记录更新逻辑
        client = HttpClient(current_app)

        # 4. 获取数据库异步会话
        db_session_generator = get_db()
        db_session = run_async_task(db_session_generator.__anext__())

        # 5. 更新学生代码分析记录：插入或更新数据库中的代码分析数据
        run_async_task(
            client.update_stu_code_analysis(db_session, student_report)
        )


        # 7. 提交事务：确保更新操作持久化
        run_async_task(db_session.commit())
        current_app.request_logger.info(
            f"🎉 学生 {student_no} - 代码分析交互逻辑完成",
            extra={'request_id': g.request_id}
        )

        # 8. 返回成功响应
        return jsonify({
            "status": "success",
            "message": "和代码分析智能体的交互逻辑完成",
            "request_id": g.request_id
        })

    except ValidationError as e:
        # 捕获参数验证失败异常
        current_app.request_logger.error(
            f"❌ 代码分析请求参数验证失败：{e.errors()}",
            extra={'request_id': g.request_id}
        )
        return jsonify({
            "status": "error",
            "message": "请求参数错误，请检查字段完整性和合法性",
            "errors": e.errors(),
            "request_id": g.request_id
        }), 400

    except Exception as e:
        # 捕获其他异常
        current_app.request_logger.error(
            f"❌ 代码分析接口处理失败：{str(e)}",
            extra={'request_id': g.request_id},
            exc_info=True
        )
        return jsonify({
            "status": "error",
            "message": f"服务器错误：{str(e)}（如需帮助，请提供request_id）",
            "request_id": g.request_id
        }), 500

    finally:
        # 资源清理
        if db_session:
            try:
                run_async_task(db_session.close())
                current_app.request_logger.info(
                    f"✅ 学生 {student_no} - 代码分析数据库会话已关闭",
                    extra={'request_id': g.request_id}
                )
            except Exception as close_err:
                current_app.request_logger.warning(
                    f"⚠️  关闭代码分析数据库会话失败：{str(close_err)}",
                    extra={'request_id': g.request_id}
                )

        if db_session_generator:
            try:
                run_async_task(db_session_generator.aclose())
            except Exception as aclose_err:
                pass




# **************************************************************
# **************************************************************
# **************************************************************





# ===================== 练习生成接口 - 模型 + 接口 =====================
class StudentPracticeParam(BaseModel):
    """练习生成接口（/interaction/make-practice）GET请求参数验证模型"""
    student_no: str  # 学生编号（业务主键，必填项）

    @field_validator('student_no')
    def validate_student_no(cls, v):
        """学生编号校验逻辑：去除前后空白后不可为空字符串"""
        if not v.strip():
            raise ValueError("学生编号（student_no）不能为空或仅含空格")
        return v


@interaction_bp.route('/make-practice', methods=['GET'])
def interact_with_make_practice():
    """
    学生与练习生成智能体交互接口（URL：/interaction/make-practice）
    核心功能：根据学生编号查询有效综合指导报告，更新练习生成交互时间戳
    请求方式：GET
    请求参数：student_no（查询字符串参数，学生编号）
    响应格式：JSON（包含状态、提示信息、指导报告数据、请求ID）
    """
    db_session_generator = None
    db_session = None

    try:
        # 1. 验证请求参数：从查询字符串提取学生编号，通过Pydantic校验
        param_data = {"student_no": request.args.get('student_no', '')}
        input_param = StudentPracticeParam(**param_data)
        student_no = input_param.student_no

        # 2. 记录请求接收日志
        current_app.request_logger.info(
            f"📥 收到练习生成请求 - 学生：{student_no}",
            extra={'request_id': g.request_id}
        )

        # 3. 获取数据库异步会话
        db_session_generator = get_db()
        db_session = run_async_task(db_session_generator.__anext__())

        # 4. 查询学生有效综合指导报告：过滤条件（学生编号、报告有效状态）
        query = select(StudentComprehensiveGuidanceReport.guidance_report).filter(
            StudentComprehensiveGuidanceReport.student_no == student_no,
            StudentComprehensiveGuidanceReport.is_enabled == True
        )
        # 执行查询并获取结果（同步执行异步查询）
        result = run_async_task(db_session.execute(query))
        report_record = result.scalars().first()  # 提取指导报告内容

        # 5. 校验报告是否存在：不存在则抛出异常
        if not report_record:
            raise Exception(f"未找到学生 {student_no} 的有效综合指导报告")


        # 7. 提交事务
        run_async_task(db_session.commit())

        current_app.request_logger.info(
            f"🎉 学生 {student_no} - 练习生成交互逻辑完成，已获取指导报告",
            extra={'request_id': g.request_id}
        )

        # 8. 返回成功响应：包含指导报告数据
        return jsonify({
            "status": "success",
            "message": "和练习生成智能体的交互逻辑完成",
            "data": {"guidance_report": report_record},  # 指导报告内容
            "request_id": g.request_id
        })

    except ValidationError as e:
        # 捕获参数验证失败异常
        current_app.request_logger.error(
            f"❌ 练习生成请求参数验证失败：{e.errors()}",
            extra={'request_id': g.request_id}
        )
        return jsonify({
            "status": "error",
            "message": "请求参数错误，请检查学生编号是否合法",
            "errors": e.errors(),
            "request_id": g.request_id
        }), 400

    except Exception as e:
        # 捕获其他异常（如报告不存在、数据库操作失败等）
        current_app.request_logger.error(
            f"❌ 练习生成接口处理失败：{str(e)}",
            extra={'request_id': g.request_id},
            exc_info=True
        )
        return jsonify({
            "status": "error",
            "message": str(e),
            "request_id": g.request_id
        }), 500

    finally:
        # 资源清理
        if db_session:
            try:
                run_async_task(db_session.close())
                current_app.request_logger.info(
                    f"✅ 学生 {student_no} - 练习生成数据库会话已关闭",
                    extra={'request_id': g.request_id}
                )
            except Exception as close_err:
                current_app.request_logger.warning(
                    f"⚠️  关闭练习生成数据库会话失败：{str(close_err)}",
                    extra={'request_id': g.request_id}
                )

        if db_session_generator:
            try:
                run_async_task(db_session_generator.aclose())
            except Exception as aclose_err:
                pass







# **************************************************************
# **************************************************************
# **************************************************************






# ===================== 习题查询接口 - 模型 + 接口 =====================
class QuestionType(str, Enum):
    """题目类型枚举：定义系统支持的练习题目类型，统一类型标识"""
    Reading = "rea"  # 阅读题（枚举值：rea）
    Selection = "sel"  # 选择题（枚举值：sel）
    Essay = "ess"  # 简答题（枚举值：ess）
    FillBlank = "fil"  # 填空题（枚举值：fil）
    Programming = "pro"  # 编程题（枚举值：pro）

    def as_db_str(self) -> str:
        """将枚举值转换为数据库存储的中文名称（统一数据存储格式）"""
        match self:
            case QuestionType.Reading:
                return "阅读题"
            case QuestionType.Selection:
                return "选择题"
            case QuestionType.Essay:
                return "简答题"
            case QuestionType.FillBlank:
                return "填空题"
            case QuestionType.Programming:
                return "编程题"

class GetQuestionsParam(BaseModel):
    """习题查询接口（/interaction/get-questions）POST请求体验证模型"""
    knowledge_names: List[str]  # 知识点名称列表（需查询习题的目标知识点）
    question_types: List[QuestionType]  # 题目类型列表（需查询的习题类型，枚举值）

    @field_validator('knowledge_names')
    def validate_knowledge_names(cls, v):
        """知识点名称列表校验逻辑：至少包含一个有效名称（非空、非纯空格）"""
        # 过滤空字符串和纯空格字符串
        valid_names = [item.strip() for item in v if item.strip()]
        if not valid_names:
            raise ValueError("知识点名称列表（knowledge_names）不能为空，至少需包含一个有效名称")
        return valid_names  # 返回过滤后的有效列表

class QuestionResponse(BaseModel):
    """习题查询接口单个习题的响应数据模型：规范单道习题的返回格式"""
    name: str  # 知识点名称（习题对应的知识点）
    question_type: str  # 题目类型（中文名称，如"选择题"）
    question_content: str  # 题目内容（完整题干描述）
    answer: str  # 题目答案（客观题标准答案，主观题参考标准）
    explanation: str  # 题目解析（解题思路、步骤及知识点延伸）

class ResponseQuestions(BaseModel):
    """习题查询接口整体响应数据模型：规范接口的最终返回格式"""
    questions: List[QuestionResponse]  # 习题列表（包含多道符合条件的习题）




@interaction_bp.route('/query-questions', methods=['POST','OPTIONS'])
def query_questions():
    """
    习题查询接口（URL：/interaction/query-questions）
    核心功能：根据知识点名称和题目类型，查询符合条件的练习题目（关联知识点和题目表）
    请求方式：POST
    请求体：{"knowledge_names": ["知识点1", "知识点2"], "question_types": ["sel", "pro"]}
    响应格式：JSON（包含状态、提示信息、习题列表、请求ID）
    """

    if request.method == "OPTIONS":
        # 使用 jsonify 创建空响应，然后添加头部
        response = jsonify({})
        response.headers.add("Access-Control-Allow-Origin", "*")
        response.headers.add("Access-Control-Allow-Headers", "*")
        response.headers.add("Access-Control-Allow-Methods", "*")
        response.headers.add("Access-Control-Max-Age", "3600")
        return response


    db_session_generator = None
    db_session = None

    try:
        # 1. 验证请求体参数：通过Pydantic模型校验知识点列表和题目类型列表
        input_data = GetQuestionsParam(**request.json)
        knowledge_names = input_data.knowledge_names  # 过滤后的有效知识点名称列表
        question_types = input_data.question_types  # 题目类型枚举列表

        # 2. 记录请求接收日志：打印知识点和题目类型（枚举值转字符串）
        current_app.request_logger.info(
            f"📥 收到习题查询请求 - 知识点列表：{knowledge_names}，题目类型列表：{[qt.value for qt in question_types]}",
            extra={'request_id': g.request_id}
        )

        # 初始化习题结果列表：存储最终查询到的习题数据
        answer = []
        # 3. 获取数据库异步会话
        db_session_generator = get_db()
        db_session = run_async_task(db_session_generator.__anext__())

        # 4. 遍历知识点名称，查询对应习题
        for knowledge_name in knowledge_names:
            current_app.request_logger.info(
                f"🔧 开始查询知识点ID - 条件：知识点名称={knowledge_name}",
                extra={'request_id': g.request_id}
            )

            # 4.1 查询知识点ID：根据知识点名称从练习用知识点表获取主键ID
            query_knowledge = select(KnowledgePointsForPractice.id).filter(
                KnowledgePointsForPractice.name == knowledge_name
            )
            knowledge_result = run_async_task(db_session.execute(query_knowledge))
            knowledge_id = knowledge_result.scalars().first()  # 提取知识点ID

            if knowledge_id is not None:
                # 4.2 知识点存在：遍历题目类型，查询对应习题
                current_app.request_logger.info(
                    f"🔧 开始查询习题 - 知识点ID={knowledge_id}，题目类型列表：{[qt.as_db_str() for qt in question_types]}",
                    extra={'request_id': g.request_id}
                )

                for question_type in question_types:
                    # 4.3 关联查询习题：关联练习用知识点表和题目表，过滤知识点ID和题目类型
                    query_questions = select(
                        KnowledgePointsForPractice.name,  # 知识点名称
                        Questions.question_type,  # 题目类型（中文）
                        Questions.question_content,  # 题目内容
                        Questions.answer,  # 答案
                        Questions.explanation  # 解析
                    ).join(
                        KnowledgePointsForPractice,
                        Questions.knowledge_id == KnowledgePointsForPractice.id  # 关联条件：知识点ID
                    ).filter(
                        and_(
                            Questions.knowledge_id == knowledge_id,  # 匹配当前知识点ID
                            Questions.question_type == question_type.as_db_str()  # 匹配当前题目类型（中文）
                        )
                    )

                    # 执行查询并获取结果
                    questions_result = run_async_task(db_session.execute(query_questions))
                    question_records = questions_result.all()  # 所有符合条件的习题记录

                    # 4.4 格式化习题数据：转换为响应模型要求的格式
                    for record in question_records:
                        answer.append(QuestionResponse(
                            name=record.name,
                            question_type=record.question_type,
                            question_content=record.question_content,
                            answer=record.answer,
                            explanation=record.explanation
                        ).model_dump())  # 转为字典格式，便于JSON序列化

                current_app.request_logger.info(
                    f"✅ 知识点 {knowledge_name} 习题查询完成 - 累计查询到 {len(answer)} 道习题",
                    extra={'request_id': g.request_id}
                )
            else:
                # 4.5 知识点不存在：返回400错误
                current_app.request_logger.error(
                    f"❌ 未查询到知识点ID - 输入的知识点名称={knowledge_name}",
                    extra={'request_id': g.request_id}
                )
                return jsonify({
                    "status": "error",
                    "message": f"传入的知识点名称「{knowledge_name}」不存在",
                    "data": ResponseQuestions(questions=[]).model_dump(),
                    "request_id": g.request_id
                }), 400

        # 5. 所有知识点查询完成：返回习题列表
        current_app.request_logger.info(
            f"✅ 所有习题查询完成 - 共查询到 {len(answer)} 道习题",
            extra={'request_id': g.request_id}
        )
        return jsonify({
            "status": "success",
            "message": "习题查询成功",
            "data": ResponseQuestions(questions=answer).model_dump(),  # 按响应模型格式化
            "request_id": g.request_id
        })

    except ValidationError as e:
        # 捕获参数验证失败异常
        current_app.request_logger.error(
            f"❌ 习题查询请求参数验证失败：{e.errors()}",
            extra={'request_id': g.request_id}
        )
        return jsonify({
            "status": "error",
            "message": "请求参数错误，请检查知识点列表和题目类型是否合法",
            "errors": e.errors(),
            "request_id": g.request_id
        }), 400

    except Exception as e:
        # 捕获其他异常
        current_app.request_logger.error(
            f"❌ 习题查询接口处理失败：{str(e)}",
            extra={'request_id': g.request_id},
            exc_info=True
        )
        return jsonify({
            "status": "error",
            "message": f"服务器错误：{str(e)}（如需帮助，请提供request_id）",
            "request_id": g.request_id
        }), 500

    finally:
        # 资源清理
        if db_session:
            try:
                run_async_task(db_session.close())
                current_app.request_logger.info(
                    "✅ 习题查询数据库会话已关闭",
                    extra={'request_id': g.request_id}
                )
            except Exception as close_err:
                current_app.request_logger.warning(
                    f"⚠️  关闭习题查询数据库会话失败：{str(close_err)}",
                    extra={'request_id': g.request_id}
                )

        if db_session_generator:
            try:
                run_async_task(db_session_generator.aclose())
            except Exception as aclose_err:
                pass







# **************************************************************
# **************************************************************
# **************************************************************


# ===================== 练习作答记录接口 - 模型 + 接口 =====================
class PracticeAttemptParam(BaseModel):
    """练习作答记录接口POST请求体验证模型"""
    student_no: str
    knowledge_name: str
    question_type: Optional[str] = None
    is_correct: bool
    score: Optional[int] = None
    mistake_detail: Optional[str] = None

    @field_validator('student_no', 'knowledge_name')
    def validate_required_text(cls, v):
        if not v.strip():
            raise ValueError("学生编号和知识点名称不能为空")
        return v.strip()

    @field_validator('score')
    def validate_score(cls, v):
        if v is not None and (v < 0 or v > 100):
            raise ValueError("score必须在0-100之间")
        return v


@interaction_bp.route('/record-practice-attempt', methods=['POST', 'OPTIONS'])
def record_practice_attempt():
    """
    记录学生练习作答结果。
    URL：/api/interaction/record-practice-attempt
    请求体：{"student_no": "...", "knowledge_name": "所有权", "question_type": "选择题", "is_correct": true, "score": 100, "mistake_detail": ""}
    """
    if request.method == "OPTIONS":
        response = jsonify({})
        response.headers.add("Access-Control-Allow-Origin", "*")
        response.headers.add("Access-Control-Allow-Headers", "*")
        response.headers.add("Access-Control-Allow-Methods", "*")
        response.headers.add("Access-Control-Max-Age", "3600")
        return response

    db_session_generator = None
    db_session = None

    try:
        input_data = PracticeAttemptParam(**request.json)

        current_app.request_logger.info(
            f"📥 收到练习作答记录 - 学生：{input_data.student_no}，知识点：{input_data.knowledge_name}",
            extra={'request_id': g.request_id}
        )

        db_session_generator = get_db()
        db_session = run_async_task(db_session_generator.__anext__())

        attempt = StudentPracticeAttempt(
            student_no=input_data.student_no,
            knowledge_name=input_data.knowledge_name,
            question_type=input_data.question_type.strip() if input_data.question_type else None,
            is_correct=input_data.is_correct,
            score=input_data.score,
            mistake_detail=input_data.mistake_detail.strip() if input_data.mistake_detail else None,
            created_at=datetime.now(pytz.UTC)
        )
        db_session.add(attempt)
        run_async_task(db_session.commit())

        return jsonify({
            "status": "success",
            "message": "练习作答记录保存成功",
            "request_id": g.request_id
        })

    except ValidationError as e:
        current_app.request_logger.error(
            f"❌ 练习作答记录参数验证失败：{e.errors()}",
            extra={'request_id': g.request_id}
        )
        return jsonify({
            "status": "error",
            "message": "请求参数错误，请检查作答记录字段",
            "errors": e.errors(),
            "request_id": g.request_id
        }), 400

    except Exception as e:
        current_app.request_logger.error(
            f"❌ 练习作答记录接口处理失败：{str(e)}",
            extra={'request_id': g.request_id},
            exc_info=True
        )
        return jsonify({
            "status": "error",
            "message": f"服务器错误：{str(e)}（如需帮助，请提供request_id）",
            "request_id": g.request_id
        }), 500

    finally:
        if db_session:
            try:
                run_async_task(db_session.close())
            except Exception:
                pass
        if db_session_generator:
            try:
                run_async_task(db_session_generator.aclose())
            except Exception:
                pass





# ===================== 历史记录查询接口 - 模型 + 接口 =====================
class StudentParam(BaseModel):
    """历史记录查询接口（/interaction/show-history）GET请求参数验证模型"""
    student_no: str  # 学生编号（业务主键，必填项）
    duration: int  # 时间粒度（单位：天，默认7天，查询近N天的交互历史）

    @field_validator('student_no')
    def validate_student_no(cls, v):
        """学生编号校验逻辑：去除前后空白后不可为空字符串"""
        if not v.strip():
            raise ValueError("学生编号（student_no）不能为空")
        return v

class HistoryItem(BaseModel):
    """历史记录接口单个知识点的响应数据模型：规范单条知识点历史的返回格式"""
    knowledge_id: int  # 知识点ID（关联知识点字典表的主键）
    question_count: int  # 提问次数（学生对该知识点的累计提问次数）
    knowledge_name: str  # 知识点名称（便于前端展示）
    knowledge_description: str  # 知识点描述（知识点的核心内容说明）

class HistoryResponse(BaseModel):
    """历史记录接口整体响应数据模型：规范接口的最终返回格式"""
    history_data: List[HistoryItem]  # 知识点历史列表（包含学生近N天的知识点交互记录）


@interaction_bp.route('/show-history', methods=['GET'])
def get_history():
    """
    学生知识点交互历史查询接口（URL：/interaction/show-history）
    核心功能：查询学生近N天内的知识点提问历史（关联知识点统计和字典表）
    请求方式：GET
    请求参数：student_no（学生编号）、duration（时间粒度，默认7天）
    响应格式：JSON（包含状态、提示信息、历史记录列表、请求ID）
    """



    db_session_generator = None
    db_session = None

    try:
        # 1. 验证请求参数：从查询字符串提取参数，通过Pydantic校验
        param_data = {
            "student_no": request.args.get('student_no', ''),
            "duration": int(request.args.get('duration', 7))  # 默认查询近7天
        }
        param = StudentParam(**param_data)
        student_no = param.student_no
        duration_days = param.duration

        # 2. 获取数据库异步会话
        db_session_generator = get_db()
        db_session = run_async_task(db_session_generator.__anext__())

        # 3. 计算时间阈值：基于UTC时间，过滤近N天的记录
        current_utc_time = datetime.now(pytz.UTC)
        if duration_days < 0:
            # 时间粒度为负数时，查询所有历史记录（时间阈值设为当前时间）
            time_threshold = current_utc_time
        else:
            # 计算N天前的UTC时间（时间阈值）
            time_threshold = current_utc_time - timedelta(days=duration_days)

        current_app.request_logger.info(
            f"📥 查询学生 {student_no} 的历史知识点数据（近 {duration_days} 天），时间阈值：{time_threshold.isoformat()}",
            extra={'request_id': g.request_id}
        )

        # 4. 关联查询历史记录：关联学生知识点统计表和知识点字典表
        query = select(
            StudentKnowledgeCount.knowledge_id,  # 知识点ID
            StudentKnowledgeCount.question_count,  # 提问次数
            DictKnowledge.knowledge_name,  # 知识点名称
            DictKnowledge.knowledge_description  # 知识点描述
        ).join(
            DictKnowledge,
            StudentKnowledgeCount.knowledge_id == DictKnowledge.knowledge_id  # 关联条件：知识点ID
        ).filter(
            StudentKnowledgeCount.student_no == student_no,  # 匹配学生编号
            StudentKnowledgeCount.last_question_ts >= time_threshold,  # 过滤时间阈值之后的记录
        )

        # 执行查询并获取结果
        result = run_async_task(db_session.execute(query))
        history_records = result.all()  # 所有符合条件的历史记录

        # 5. 格式化历史数据：转换为前端可展示的格式
        history_data = []
        for record in history_records:
            history_data.append({
                "knowledge_id": record.knowledge_id,
                "question_count": record.question_count,
                "knowledge_name": record.knowledge_name,
                "knowledge_description": record.knowledge_description
            })

        current_app.request_logger.info(
            f"✅ 学生 {student_no} 历史数据查询完成，共 {len(history_data)} 条记录",
            extra={'request_id': g.request_id}
        )

        # 6. 返回成功响应：包含历史记录列表
        return jsonify({
            "status": "success",
            "message": "历史数据查询成功",
            "data": {"history_data": history_data},
            "request_id": g.request_id
        })

    except ValidationError as e:
        # 捕获参数验证失败异常
        current_app.request_logger.error(
            f"❌ 请求参数验证失败：{e.errors()}",
            extra={'request_id': g.request_id}
        )
        return jsonify({
            "status": "error",
            "message": "请求参数错误，请检查学生编号是否合法",
            "errors": e.errors(),
            "request_id": g.request_id
        }), 400

    except Exception as e:
        # 捕获其他异常
        current_app.request_logger.error(
            f"❌ 历史记录查询失败：{str(e)}",
            extra={'request_id': g.request_id},
            exc_info=True
        )
        return jsonify({
            "status": "error",
            "message": f"查询失败：{str(e)}（如需帮助，请提供request_id）",
            "request_id": g.request_id
        }), 500

    finally:
        # 资源清理
        if db_session:
            try:
                run_async_task(db_session.close())
                current_app.request_logger.info(
                    f"✅ 学生 {student_no} 数据库会话已关闭",
                    extra={'request_id': g.request_id}
                )
            except Exception as close_err:
                current_app.request_logger.warning(
                    f"⚠️  关闭数据库会话失败：{str(close_err)}",
                    extra={'request_id': g.request_id}
                )

        if db_session_generator:
            try:
                run_async_task(db_session_generator.aclose())
            except Exception as aclose_err:
                pass




# **************************************************************
# **************************************************************
# **************************************************************



# ===================== 学生提问数据插入接口 - 模型 + 接口 =====================
class StuAskQuestions(BaseModel):
    """学生提问数据插入接口POST请求体验证模型"""
    student_no: str  # 学生编号（业务主键，必填项）
    question: str    # 学生提问内容（必填项）
    code: str        # 学生提交的关联代码（必填项）
    answer: str      # 问题解答答案（必填项）
    explanation: str # 问题详细解析（必填项）

    @field_validator('student_no')
    def validate_student_no(cls, v):
        """学生编号校验逻辑：去除前后空白后不可为空字符串"""
        if not v.strip():
            raise ValueError("学生编号（student_no）不能为空或仅含空格")
        return v

    @field_validator('question', 'code', 'answer', 'explanation')
    def validate_not_empty(cls, v):
        """多字段通用校验逻辑：去除前后空白后不可为空字符串（确保核心信息完整）"""
        if not v.strip():
            # 动态获取当前校验的字段名，生成精准错误提示
            field_name = cls.model_fields[cls._get_validator_field()].name
            raise ValueError(f"{field_name}字段不能为空或仅含空格")
        return v

@interaction_bp.route('/put-ask-questions', methods=['POST', 'OPTIONS'])
def put_student_ask_questions():
    """
    学生提问数据插入接口（URL：/interaction/put-ask-questions）
    核心功能：接收学生的提问内容、关联代码及对应答案解析，插入到学生提问记录表
    请求方式：POST
    请求体：{"student_no": "学生编号", "question": "提问内容", "code": "关联代码", "answer": "答案", "explanation": "解析"}
    响应格式：JSON（包含状态、提示信息、请求ID）
    """
    if request.method == "OPTIONS":
        # 使用 jsonify 创建空响应，然后添加头部
        response = jsonify({})
        response.headers.add("Access-Control-Allow-Origin", "*")
        response.headers.add("Access-Control-Allow-Headers", "*")
        response.headers.add("Access-Control-Allow-Methods", "*")
        response.headers.add("Access-Control-Max-Age", "3600")
        return response

    # 初始化数据库会话相关变量，用于后续资源清理（避免资源泄露）
    db_session_generator = None  # 数据库会话生成器（存储get_db()返回的异步生成器）
    db_session = None            # 数据库会话实例（实际用于执行SQL操作）

    try:
        # 1. 验证请求体参数：通过Pydantic模型校验数据格式和合法性
        input_data = StuAskQuestions(**request.json)
        student_no = input_data.student_no
        question = input_data.question
        code = input_data.code
        answer = input_data.answer
        explanation = input_data.explanation

        # 2. 记录请求接收日志：关联请求ID，便于链路追踪
        current_app.request_logger.info(
            f"📥 收到学生提问数据插入请求 - 学生：{student_no}",
            extra={'request_id': g.request_id}
        )

        # 3. 获取数据库异步会话：用于执行SQL插入操作
        db_session_generator = get_db()
        db_session = run_async_task(db_session_generator.__anext__())

        # 4. 构建学生提问记录模型实例：设置字段值（时间戳使用UTC时间）
        ask_question_model = StudentAskQuestions(
            student_no=student_no,
            question=question,
            code=code,
            answer=answer,
            explanation=explanation,
            update_time=datetime.now(pytz.UTC)  # 统一使用UTC时间（带时区），确保时间一致性
        )

        # 5. 插入数据到数据库
        db_session.add(ask_question_model)
        # 提交事务：确保插入操作持久化到数据库
        run_async_task(db_session.commit())

        current_app.request_logger.info(
            f"🎉 学生 {student_no} - 提问数据插入student_ask_questions表完成",
            extra={'request_id': g.request_id}
        )

        # 6. 返回成功响应
        return jsonify({
            "status": "success",
            "message": "添加数据成功",
            "request_id": g.request_id
        })

    except ValidationError as e:
        # 捕获参数验证失败异常：返回400错误，包含具体错误详情
        current_app.request_logger.error(
            f"❌ 学生提问数据插入请求参数验证失败：{e.errors()}",
            extra={'request_id': g.request_id}
        )
        return jsonify({
            "status": "error",
            "message": "请求参数错误，请检查各字段是否合法",
            "errors": e.errors(),  # Pydantic自动生成的错误详情（字段、错误原因）
            "request_id": g.request_id
        }), 400

    except Exception as e:
        # 捕获所有其他异常（如数据库操作失败等）
        current_app.request_logger.error(
            f"❌ 学生提问数据插入接口处理失败：{str(e)}",
            extra={'request_id': g.request_id},
            exc_info=True  # 记录完整异常堆栈，便于后端定位根本问题
        )
        return jsonify({
            "status": "error",
            "message": f"服务器错误：{str(e)}（如需帮助，请提供request_id）",
            "request_id": g.request_id
        }), 500

    finally:
        # 7. 资源清理：确保数据库会话和生成器正确关闭，释放资源
        if db_session:
            try:
                run_async_task(db_session.close())  # 关闭数据库会话，归还连接池
                current_app.request_logger.info(
                    "✅ 学生提问数据插入数据库会话已关闭",
                    extra={'request_id': g.request_id}
                )
            except Exception as close_err:
                # 捕获会话关闭异常，记录警告日志（不中断流程）
                current_app.request_logger.warning(
                    f"⚠️  关闭学生提问数据插入数据库会话失败：{str(close_err)}",
                    extra={'request_id': g.request_id}
                )

        if db_session_generator:
            try:
                run_async_task(db_session_generator.aclose())  # 关闭会话生成器
            except Exception as aclose_err:
                pass  # 静默处理生成器关闭异常，不影响主流程




# **************************************************************
# **************************************************************
# **************************************************************





# ===================== 学生历史提问查询接口 - 模型 + 接口 =====================
# 复用已定义的 StudentParam 模型（历史记录查询接口）
class AskQuestions(BaseModel):
    """单个学生提问历史数据模型：规范单条提问记录的返回格式"""
    question: str    # 提问内容
    code: str        # 关联代码
    answer: str      # 问题答案
    explanation: str # 详细解析

class ResponseAskQuestions(BaseModel):
    """学生历史提问查询接口整体响应数据模型：规范接口返回格式"""
    history_data: List[AskQuestions]  # 提问历史列表

@interaction_bp.route('/get-ask-questions', methods=['GET'])
def get_student_ask_questions():
    """
    学生历史习题查询接口（URL：/interaction/get-ask-questions）
    核心功能：根据学生编号和时间粒度，查询近N天内的学生提问历史记录（含提问内容、代码、答案、解析）
    请求方式：GET
    请求参数：student_no（学生编号）、duration（时间粒度，单位：天）
    响应格式：JSON（包含状态、提示信息、提问历史列表、请求ID）
    """
    # 初始化数据库会话相关变量，用于后续资源清理（避免资源泄露）
    db_session_generator = None  # 数据库会话生成器（存储get_db()返回的异步生成器）
    db_session = None            # 数据库会话实例（实际用于执行SQL操作）

    try:
        # 1. 验证请求参数：从查询字符串提取参数，通过Pydantic校验（复用StudentParam模型）
        param_data = {
            "student_no": request.args.get('student_no', ''),
            "duration": int(request.args.get('duration', 7))  # 默认查询近7天，与show-history接口一致
        }
        input_param = StudentParam(**param_data)
        student_no = input_param.student_no
        duration_days = input_param.duration

        # 2. 计算时间阈值：UTC时间，当前时间减去duration天（无有效时间则用当前时间）
        current_utc_time = datetime.now(pytz.UTC)
        if duration_days < 0:
            # 修正：时间阈值设为1970年，匹配所有历史记录
            time_threshold = datetime(1970, 1, 1, tzinfo=pytz.UTC)
            current_app.request_logger.info(
                f"📌 检测到负数时间粒度（{duration_days}天），执行全量历史查询",
                extra={'request_id': g.request_id}
            )
        else:
            # 计算N天前的UTC时间（时间阈值）
            time_threshold = current_utc_time - timedelta(days=duration_days)

        # 3. 记录请求接收日志：关联请求ID，便于链路追踪（保持已有日志风格）
        current_app.request_logger.info(
            f"📥 收到学生提问历史查询请求 - 学生：{student_no}，时间粒度：{duration_days}天，时间阈值：{time_threshold.isoformat()}",
            extra={'request_id': g.request_id}
        )

        # 4. 获取数据库异步会话：用于执行SQL查询操作
        db_session_generator = get_db()
        db_session = run_async_task(db_session_generator.__anext__())

        # 5. 构建查询：过滤学生编号和时间阈值，仅查询指定4个字段（与Rust的select_only对应）
        query = select(
            StudentAskQuestions.question,
            StudentAskQuestions.code,
            StudentAskQuestions.answer,
            StudentAskQuestions.explanation
        ).filter(
            StudentAskQuestions.student_no == student_no,  # 匹配学生编号
            StudentAskQuestions.update_time >= time_threshold  # 大于等于时间阈值
        )

        # 6. 执行查询（同步执行异步查询）
        result = run_async_task(db_session.execute(query))
        question_records = result.all()  # 获取所有符合条件的记录

        # 7. 格式化查询结果：转换为响应模型要求的格式
        history_data = []
        for record in question_records:
            history_data.append(AskQuestions(
                question=record.question,
                code=record.code,
                answer=record.answer,
                explanation=record.explanation
            ).model_dump())  # 转为字典格式，便于JSON序列化

        current_app.request_logger.info(
            f"🎉 学生 {student_no} 提问历史查询完成，共查询到 {len(history_data)} 条记录",
            extra={'request_id': g.request_id}
        )

        # 8. 构造响应数据（按ResponseAskQuestions模型格式化）
        response_data = ResponseAskQuestions(history_data=history_data).model_dump()

        # 9. 返回成功响应（保持与已有接口一致的响应格式）
        return jsonify({
            "status": "success",
            "message": "历史交互习题查询成功",
            "data": response_data,
            "request_id": g.request_id
        })

    except ValidationError as e:
        # 捕获参数验证失败异常：返回400错误，包含具体错误详情
        current_app.request_logger.error(
            f"❌ 学生提问历史查询请求参数验证失败：{e.errors()}",
            extra={'request_id': g.request_id}
        )
        return jsonify({
            "status": "error",
            "message": "请求参数错误，请检查学生编号是否合法",
            "errors": e.errors(),
            "request_id": g.request_id
        }), 400

    except Exception as e:
        # 捕获所有其他异常（如数据库操作失败等）
        current_app.request_logger.error(
            f"❌ 学生提问历史查询接口处理失败：{str(e)}",
            extra={'request_id': g.request_id},
            exc_info=True  # 记录完整异常堆栈，便于后端定位根本问题
        )
        return jsonify({
            "status": "error",
            "message": f"服务器错误：{str(e)}（如需帮助，请提供request_id）",
            "request_id": g.request_id
        }), 500

    finally:
        # 10. 资源清理：确保数据库会话和生成器正确关闭，释放资源（与已有接口一致）
        if db_session:
            try:
                run_async_task(db_session.close())  # 关闭数据库会话，归还连接池
                current_app.request_logger.info(
                    f"✅ 学生 {student_no} 提问历史查询数据库会话已关闭",
                    extra={'request_id': g.request_id}
                )
            except Exception as close_err:
                # 捕获会话关闭异常，记录警告日志（不中断流程）
                current_app.request_logger.warning(
                    f"⚠️  关闭学生提问历史查询数据库会话失败：{str(close_err)}",
                    extra={'request_id': g.request_id}
                )


        if db_session_generator:
            try:
                run_async_task(db_session_generator.aclose())  # 关闭会话生成器
            except Exception as aclose_err:
                pass  # 静默处理生成器关闭异常，不影响主流程






# **************************************************************
# **************************************************************
# **************************************************************





# ===================== 登录时间戳接口 - 模型 + 接口 =====================
class StudentNoForTimeStamp(BaseModel):
    """登录/注册时间戳接口GET请求参数验证模型：校验学生编号的合法性"""
    student_no: str  # 学生编号（业务主键，必填项，唯一标识学生）

    @field_validator('student_no')
    def validate_student_no(cls, v):
        """学生编号校验逻辑：去除前后空白后不可为空字符串"""
        if not v.strip():
            raise ValueError("学生编号（student_no）不能为空或仅含空格")
        return v

@interaction_bp.route('/login-timestamp', methods=['GET'])
def get_and_insert_login_timestamp():
    """
    登录时间戳查询与更新接口（URL：/interaction/login-timestamp）
    核心功能：查询学生上一次登录时间戳，同时调用异步函数插入当前登录时间戳记录
    请求方式：GET
    请求参数：student_no（查询字符串参数，学生编号）
    响应格式：JSON（包含状态、提示信息、上一次登录时间、请求ID）
    """
    db_session_generator = None
    db_session = None

    try:
        # 1. 验证请求参数：从查询字符串提取学生编号，通过Pydantic校验
        param_data = {"student_no": request.args.get('student_no', '')}
        input_param = StudentNoForTimeStamp(**param_data)
        student_no = input_param.student_no

        # 2. 记录请求接收日志
        current_app.request_logger.info(
            f"📥 收到登录时间戳查询与记录请求 - 学生：{student_no}",
            extra={'request_id': g.request_id}
        )

        # 3. 获取数据库异步会话
        db_session_generator = get_db()
        db_session = run_async_task(db_session_generator.__anext__())

        # 4. 查询上一次登录时间：取最新的登录时间记录（按时间倒序取第一条）
        query = select(StudentTimestamp.last_login_time).filter(
            StudentTimestamp.student_no == student_no
        ).order_by(StudentTimestamp.last_login_time.desc()).limit(1)
        result = run_async_task(db_session.execute(query))
        last_login_time = result.scalars().first()  # 提取上一次登录时间（无则为None）

        # 5. 调用异步函数插入当前登录时间记录（复用已有插入逻辑）
        # 异步函数已处理：UTC时间生成、新记录创建、会话刷新，无需重复编码
        run_async_task(insert_student_timestamp(db_session, student_no))
        # 提交事务（异步函数仅flush未提交，由上层统一管理事务）
        run_async_task(db_session.commit())

        if last_login_time:
            # 6. 存在历史登录记录：时区转换后返回上一次登录时间
            shanghai_tz = pytz.timezone("Asia/Shanghai")
            last_login_shanghai = last_login_time.astimezone(shanghai_tz)

            current_app.request_logger.info(
                f"✅ 学生 {student_no} 登录时间戳记录成功，上一次登录时间：{last_login_shanghai.isoformat()}",
                extra={'request_id': g.request_id}
            )

            # 7. 返回成功响应：包含上一次登录时间（ISO格式）
            return jsonify({
                "status": "success",
                "message": "查找上一次登录的时间戳成功",
                "data": last_login_shanghai.isoformat(),
                "request_id": g.request_id
            })
        else:
            # 8. 无历史登录记录：提示第一次登录
            # 从异步函数日志已获取当前登录时间，接口层无需重复记录时间细节
            current_app.request_logger.info(
                f"✅ 学生 {student_no} 首次登录系统",
                extra={'request_id': g.request_id}
            )
            return jsonify({
                "status": "success",
                "message": "第一次登陆系统",
                "request_id": g.request_id
            }), 200

    except ValidationError as e:
        # 捕获参数验证失败异常
        # 使用内置的json()方法将ValidationError cxt里面的ValueError转换为JSON字符串
        error_details = json.loads(e.json())
        current_app.request_logger.error(
            f"❌ 登录时间戳请求参数验证失败：{error_details}",
            extra={'request_id': g.request_id}
        )
        return jsonify({
            "status": "error",
            "message": "请求参数错误，请检查学生编号是否合法",
            "errors": error_details,
            "request_id": g.request_id
        }), 400



    except Exception as e:
        # 捕获其他异常
        current_app.request_logger.error(
            f"❌ 登录时间戳接口处理失败：{str(e)}",
            extra={'request_id': g.request_id},
            exc_info=True
        )
        return jsonify({
            "status": "error",
            "message": f"服务器错误：{str(e)}（如需帮助，请提供request_id）",
            "request_id": g.request_id
        }), 500

    finally:
        # 资源清理
        if db_session:
            try:
                run_async_task(db_session.close())
            except Exception as close_err:
                current_app.request_logger.warning(
                    f"⚠️  关闭数据库会话失败：{str(close_err)}",
                    extra={'request_id': g.request_id}
                )

        if db_session_generator:
            try:
                run_async_task(db_session_generator.aclose())
            except Exception as aclose_err:
                pass






# **************************************************************
# **************************************************************
# **************************************************************





# ===================== 阶段报告元数据查询接口 - 模型 + 接口 =====================
class RequestForPhaseReport(BaseModel):
    """阶段报告元数据查询接口GET请求参数验证模型"""
    student_no: str  # 学生编号（业务主键，必填项）
    begin_time: str  # 开始时间（字符串格式：YYYY-MM-DD HH:MM:SS，东八区）
    end_time: str    # 结束时间（字符串格式：YYYY-MM-DD HH:MM:SS，东八区）

    @field_validator('student_no')
    def validate_student_no(cls, v):
        """学生编号校验：去除前后空白后不可为空"""
        if not v.strip():
            raise ValueError("学生编号（student_no）不能为空或仅含空格")
        return v

    @field_validator('begin_time', 'end_time')
    def validate_time_format(cls, v):
        """时间格式校验：必须为YYYY-MM-DD HH:MM:SS（东八区时间）"""
        try:
            # 验证格式合法性（不绑定时区，仅校验格式）
            datetime.strptime(v, "%Y-%m-%d %H:%M:%S")
            return v
        except ValueError:
            raise ValueError(f"时间格式错误（{v}），请使用YYYY-MM-DD HH:MM:SS格式（如2025-12-01 00:00:00）")

    @field_validator('begin_time', 'end_time')
    def validate_time_threshold(cls, v):
        """时间阈值校验：转换为UTC时间戳后需≥最小阈值（保持原有逻辑）"""
        min_timestamp = 1735660800  # 对应Rust的验证阈值
        # 转换为UTC时间戳并验证
        tz_sh = pytz.timezone('Asia/Shanghai')
        local_time = tz_sh.localize(datetime.strptime(v, "%Y-%m-%d %H:%M:%S"))
        utc_timestamp = int(local_time.astimezone(pytz.UTC).timestamp())
        if utc_timestamp < min_timestamp:
            field_name = cls._get_validator_field().name  # 获取当前验证的字段名
            raise ValueError(f"{field_name}（对应UTC时间戳{utc_timestamp}）需大于等于{min_timestamp}")
        return v

    @field_validator('end_time')
    def validate_time_range(cls, v, info):
        """时间范围校验：结束时间需晚于开始时间（保持逻辑一致性）"""
        if 'begin_time' in info.data:
            tz_sh = pytz.timezone('Asia/Shanghai')
            begin_dt = tz_sh.localize(datetime.strptime(info.data['begin_time'], "%Y-%m-%d %H:%M:%S"))
            end_dt = tz_sh.localize(datetime.strptime(v, "%Y-%m-%d %H:%M:%S"))
            if end_dt <= begin_dt:
                raise ValueError(f"结束时间（{v}）必须晚于开始时间（{info.data['begin_time']}）")
        return v

class KnowledgePointQuestionCount(BaseModel):
    """知识点答题统计响应模型（对应Rust的同名结构体）"""
    knowledge_name: str  # 知识点名称
    question_count: int  # 答题次数（匹配数据库INT4类型）

class CodeAnalysis(BaseModel):
    """代码分析报告响应模型（对应Rust的同名结构体）"""
    grade: int           # 代码评估等级
    knowledge_mastery: str  # 知识点掌握情况
    code_error: str      # 代码错误详情
    evaluate_report: str # 综合评估报告
    advice: str          # 改进建议

class RawMeta2PhaseReport(BaseModel):
    """阶段报告元数据整体响应模型（对应Rust的同名结构体）"""
    knowledge_points_count: List[KnowledgePointQuestionCount]  # 知识点答题统计列表
    code_analyses: List[CodeAnalysis]  # 代码分析报告列表



# -------------------------- 接口逻辑（仅修改时间转换部分） --------------------------
@interaction_bp.route('/phase-report-raw-meta', methods=['GET'])
def get_raw_meta_for_phase_report():
    """
    阶段报告元数据查询接口（URL：/api/interaction/phase-report-raw-meta）
    核心功能：为评估分析智能体查询学生指定时间段内的知识点答题统计和代码分析报告元数据
    请求方式：GET
    请求参数：student_no（学生编号）、begin_time（开始时间：YYYY-MM-DD HH:MM:SS）、end_time（结束时间：YYYY-MM-DD HH:MM:SS）
    响应格式：JSON（包含知识点统计列表和代码分析列表）
    """
    db_session_generator = None
    db_session = None

    try:
        # 1. 提取并验证查询参数（仅参数类型从int改为str，验证逻辑适配）
        param_data = {
            "student_no": request.args.get('student_no', ''),
            "begin_time": request.args.get('begin_time', ''),
            "end_time": request.args.get('end_time', '')
        }
        input_param = RequestForPhaseReport(**param_data)
        student_no = input_param.student_no
        begin_time_str = input_param.begin_time
        end_time_str = input_param.end_time

        # 2. 时间转换：东八区字符串 → UTC时间对象（替代原时间戳转换，保持最终UTC逻辑不变）
        try:
            tz_sh = pytz.timezone('Asia/Shanghai')
            # 绑定东八区时区 → 转换为UTC时间对象（与原逻辑的UTC时间对象完全一致）
            begin_time = tz_sh.localize(datetime.strptime(begin_time_str, "%Y-%m-%d %H:%M:%S")).astimezone(pytz.UTC)
            end_time = tz_sh.localize(datetime.strptime(end_time_str, "%Y-%m-%d %H:%M:%S")).astimezone(pytz.UTC)
        except Exception:
            raise ValueError("时间格式有误，无法转换为有效UTC时间")

        # 3. 记录请求日志（仅调整日志显示格式，逻辑不变）
        current_app.request_logger.info(
            f"📥 开始为评估分析智能体生成学生 {student_no} 的阶段报告元数据，时间范围：{begin_time_str}（东八区） ~ {end_time_str}（东八区）→ {begin_time} ~ {end_time}（UTC）",
            extra={'request_id': g.request_id}
        )

        # 4. 获取数据库异步会话（完全不变）
        db_session_generator = get_db()
        db_session = run_async_task(db_session_generator.__anext__())

        # 5. 知识点答题统计查询（双表联查：完全不变）
        query_knowledge = select(
            DictKnowledge.knowledge_name,
            StudentKnowledgeCount.question_count
        ).join(
            DictKnowledge,
            StudentKnowledgeCount.knowledge_id == DictKnowledge.knowledge_id  # 关联条件
        ).filter(
            and_(
                StudentKnowledgeCount.student_no == student_no,
                StudentKnowledgeCount.last_question_ts >= begin_time,
                StudentKnowledgeCount.last_question_ts <= end_time
            )
        )
        knowledge_result = run_async_task(db_session.execute(query_knowledge))
        knowledge_records = knowledge_result.all()

        # 格式化知识点统计数据（完全不变）
        knowledge_points_count = []
        for record in knowledge_records:
            knowledge_points_count.append(
                KnowledgePointQuestionCount(
                    knowledge_name=record.knowledge_name,
                    question_count=record.question_count
                ).model_dump()
            )
        current_app.request_logger.info(
            f"✅ 知识点部分查询完毕 - 共找到 {len(knowledge_points_count)} 个知识点",
            extra={'request_id': g.request_id}
        )

        # 6. 代码分析报告查询（单表查询：完全不变）
        query_code = select(
            StudentCodeAnalysis.grade,
            StudentCodeAnalysis.knowledge_mastery,
            StudentCodeAnalysis.code_error,
            StudentCodeAnalysis.evaluate_report,
            StudentCodeAnalysis.advice
        ).filter(
            and_(
                StudentCodeAnalysis.student_no == student_no,
                StudentCodeAnalysis.update_time >= begin_time,
                StudentCodeAnalysis.update_time <= end_time
            )
        )
        code_result = run_async_task(db_session.execute(query_code))
        code_records = code_result.all()

        # 格式化代码分析数据（完全不变）
        code_analyses = []
        for record in code_records:
            code_analyses.append(
                CodeAnalysis(
                    grade=record.grade,
                    knowledge_mastery=record.knowledge_mastery,
                    code_error=record.code_error,
                    evaluate_report=record.evaluate_report,
                    advice=record.advice
                ).model_dump()
            )
        current_app.request_logger.info(
            f"✅ 单次代码分析报告部分查询完毕 - 共找到 {len(code_analyses)} 份报告",
            extra={'request_id': g.request_id}
        )

        # 7. 构建响应数据（完全不变）
        answer = RawMeta2PhaseReport(
            knowledge_points_count=knowledge_points_count,
            code_analyses=code_analyses
        ).model_dump()

        current_app.request_logger.info(
            f"🎉 阶段报告元数据查询成功 - 学生：{student_no}",
            extra={'request_id': g.request_id}
        )

        # 8. 返回成功响应（完全不变）
        return jsonify({
            "status": "success",
            "message": "已找到满足要求的全部数据",
            "data": answer,
            "request_id": g.request_id
        })

    except ValidationError as e:
        # 参数验证失败异常处理（仅适配新的时间参数类型，提示逻辑不变）
        current_app.request_logger.error(
            f"❌ 阶段报告元数据查询参数验证失败：{e.errors()}",
            extra={'request_id': g.request_id}
        )
        return jsonify({
            "status": "error",
            "message": "请求参数错误，请检查学生编号和时间格式是否合法（时间格式：YYYY-MM-DD HH:MM:SS）",
            "errors": e.errors(),
            "request_id": g.request_id
        }), 400

    except ValueError as e:
        # 时间转换失败异常处理（仅提示适配新格式，逻辑不变）
        current_app.request_logger.error(
            f"❌ 阶段报告元数据查询时间处理失败：{str(e)}",
            extra={'request_id': g.request_id}
        )
        return jsonify({
            "status": "error",
            "message": str(e),
            "request_id": g.request_id
        }), 400

    except Exception as e:
        # 通用异常处理（完全不变）
        current_app.request_logger.error(
            f"❌ 阶段报告元数据查询接口处理失败：{str(e)}",
            extra={'request_id': g.request_id},
            exc_info=True
        )
        return jsonify({
            "status": "error",
            "message": f"服务器错误：{str(e)}（如需帮助，请提供request_id）",
            "request_id": g.request_id
        }), 500

    finally:
        # 资源清理：关闭数据库会话和生成器（完全不变）
        if db_session:
            try:
                run_async_task(db_session.close())
                current_app.request_logger.info(
                    f"✅ 阶段报告元数据查询数据库会话已关闭 - 学生：{student_no}",
                    extra={'request_id': g.request_id}
                )
            except Exception as close_err:
                current_app.request_logger.warning(
                    f"⚠️  关闭阶段报告元数据查询数据库会话失败：{str(close_err)}",
                    extra={'request_id': g.request_id}
                )

        if db_session_generator:
            try:
                run_async_task(db_session_generator.aclose())
            except Exception as aclose_err:
                pass
