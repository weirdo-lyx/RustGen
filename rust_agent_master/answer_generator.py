# 答案生成模块
import openai
from typing import Dict, List

from config import SPARK_API_KEY, SPARK_BASE_URL, SPARK_MODEL, SPARK_MODEL_DISPLAY
from knowledge_enhancer import zhiyuan_enhancer
from model_status import model_status
from performance_timer import APITimer, global_timer
from prompt_templates import prompt_templates


class AnswerGenerator:
    def __init__(self, api_key=SPARK_API_KEY):
        self.client = openai.OpenAI(api_key=api_key, base_url=SPARK_BASE_URL)

    def generate(
        self,
        question: str,
        classification: Dict,
        retrieved_docs: List[Dict],
        context: List[Dict],
        preferred_model: str = None,
        route_info: Dict = None
    ) -> str:
        """生成回答，统一使用 Spark Lite，失败时回退到本地模板。"""
        if classification.get('label') == 'greeting':
            return self._generate_greeting_response(question)

        route_info = route_info or {
            "mode": "soft_rag",
            "confidence_level": "medium",
            "confidence_score": 0.5,
            "reason": "未提供检索路由信息，默认使用检索辅助模式"
        }
        context_info = self._build_context_info(context)
        knowledge_info = self._build_knowledge_info(retrieved_docs)
        prompt_data = self._build_prompt_data(
            question=question,
            classification=classification,
            knowledge_info=knowledge_info,
            context_info=context_info,
            route_info=route_info
        )

        if model_status.status['spark']['available']:
            try:
                with APITimer("Spark Lite API"):
                    response = self.client.chat.completions.create(
                        model=SPARK_MODEL,
                        messages=[
                            {"role": "system", "content": prompt_data["system"]},
                            {"role": "user", "content": prompt_data["user"]}
                        ],
                        max_tokens=2000,
                        temperature=0.7
                    )

                model_status.update_status('spark', True)
                model_status.switch_model('spark')
                answer = response.choices[0].message.content

                with APITimer("Spark知识增强"):
                    enhanced_answer = zhiyuan_enhancer.enhance_answer_with_knowledge(question, answer, classification)

                global_timer.add_info("使用模型", SPARK_MODEL_DISPLAY)
                return self._prepend_route_notice(enhanced_answer, route_info, SPARK_MODEL_DISPLAY)
            except Exception as e:
                error_msg = str(e)
                print(f"Spark Lite API调用失败: {error_msg}")
                model_status.update_status('spark', False, error_msg)
                global_timer.add_info("Spark错误", error_msg[:100])

        print("使用本地备用回答生成")
        with APITimer("本地模板生成"):
            model_status.update_status('fallback', True)
            model_status.switch_model('fallback')
            fallback_answer = self._generate_fallback_answer(question, classification, retrieved_docs)
            enhanced_answer = zhiyuan_enhancer.enhance_answer_with_knowledge(question, fallback_answer, classification)

        global_timer.add_info("使用模型", "本地备用方案")
        return self._prepend_route_notice(enhanced_answer, route_info, "本地备用方案")

    def _generate_greeting_response(self, question: str) -> str:
        """生成问候语回复"""
        greeting_responses = [
            """# 👋 你好！

很高兴见到你！我是你的Rust编程学习助手。

## 🦀 我能为你做什么？

**Rust知识解答**：
- 解释Rust概念和语法
- 提供代码示例和最佳实践
- 协助调试和错误解决
- 回答编程相关问题

## 💡 开始学习

有什么Rust相关的问题想要了解吗？比如：
- "什么是所有权？"
- "如何使用Vec？"
- "生命周期是什么？"

随时提问，我会尽力帮助你！""",

            """# 🌟 欢迎！

你好！我是专业的Rust编程助手。

## 🚀 服务特色

**智能问答**：基于Spark Lite的专业回答
**知识增强**：结合智源研究院最新研究成果
**多模态输出**：支持代码高亮、图表、表格
**在线编程**：Monaco Editor集成，支持代码运行

## 🎯 开始探索

准备好开始你的Rust学习之旅了吗？有什么问题尽管问我！""",

            """# 🦀 Hello Rust!

很高兴认识你！我是你的Rust学习伙伴。

## 💪 我的能力

- **概念解释**：深入浅出地解释Rust概念
- **代码示例**：提供实用的代码示例
- **错误调试**：帮助解决编译和运行时问题
- **最佳实践**：分享Rust编程的最佳实践

## 🔥 立即开始

有什么Rust问题想要了解？我在这里等你！"""
        ]

        question_lower = question.lower()
        if 'hello' in question_lower or 'hi' in question_lower:
            return greeting_responses[0]
        if '你好' in question_lower:
            return greeting_responses[1]
        return greeting_responses[2]

    def _build_context_info(self, context: List[Dict]) -> str:
        """构建上下文信息"""
        if not context:
            return ""

        context_info = "**对话历史：**\n"
        for i, turn in enumerate(context[-3:], 1):
            context_info += f"{i}. 问：{turn['question']}\n   答：{turn['answer'][:100]}...\n\n"
        return context_info

    def _build_knowledge_info(self, docs: List[Dict]) -> str:
        """构建知识库信息"""
        if not docs:
            return "**相关知识点：** 未找到相关知识\n"

        knowledge_info = "**相关知识点：**\n"
        for idx, doc in enumerate(docs, 1):
            evidence_id = doc.get('id') or f"E{idx}"
            snippet = doc.get('evidence_snippet') or doc.get('content', '')
            knowledge_info += (
                f"- [E{idx}|{evidence_id}] **{doc['topic']}**"
                f"（score={doc.get('score', 0):.2f}, coverage={doc.get('coverage_ratio', 0):.2f}）："
                f"{snippet}\n"
            )
            if 'code' in doc:
                knowledge_info += f"  ```rust\n  {doc['code']}\n  ```\n"
        return knowledge_info

    def _build_prompt_data(
        self,
        question: str,
        classification: Dict,
        knowledge_info: str,
        context_info: str,
        route_info: Dict
    ) -> Dict[str, str]:
        mode = route_info.get("mode", "soft_rag")
        base_prompt = prompt_templates.format_prompt(
            classification['label'],
            question,
            knowledge_info,
            context_info
        )

        route_instructions = {
            "strict_rag": (
                "当前处于严格证据约束模式。你必须优先依据提供的证据回答，"
                "不要补充证据中没有明确支持的确定性结论。若证据不足，请明确写出“当前知识库证据不足”。"
                "关键结论后尽量附上对应的证据编号，如[E1]。"
            ),
            "soft_rag": (
                "当前处于检索辅助模式。请优先参考提供的证据回答；当证据不完整时，可以结合通用知识补充，"
                "但要使用保守表达，如“通常”“一般情况下”“结合现有证据推测”。"
            ),
            "llm_only": (
                "当前知识库证据不足，请以通用Rust知识回答，但不要伪造引用或声称知识库已覆盖相关内容。"
                "如果某些细节可能依赖具体上下文，请提醒用户进一步核对官方文档或编译器输出。"
            )
        }

        system_prompt = (
            f"{base_prompt['system']}\n\n"
            "附加要求：\n"
            f"1. {route_instructions.get(mode, route_instructions['soft_rag'])}\n"
            "2. 回答中应尽量避免绝对化表述。\n"
            "3. 若存在代码示例，请确保示例与问题紧密相关。\n"
        )

        user_prompt = (
            f"{base_prompt['user']}\n\n"
            f"当前路由模式：{mode}\n"
            f"检索置信度：{route_info.get('confidence_level', 'unknown')}"
            f"（score={route_info.get('confidence_score', 0)}）\n"
            f"路由原因：{route_info.get('reason', '无')}\n"
        )

        return {
            "system": system_prompt,
            "user": user_prompt
        }

    def _prepend_route_notice(self, answer: str, route_info: Dict, model_name: str) -> str:
        mode = route_info.get("mode", "soft_rag")
        notices = {
            "strict_rag": "本回答基于知识库证据生成，优先遵循检索到的Rust知识片段。",
            "soft_rag": "本回答优先参考知识库，并结合模型通用知识进行补充。",
            "llm_only": "当前知识库未检索到充分证据，以下内容主要基于模型通用知识生成，请结合官方资料进一步确认。"
        }
        return (
            f"## 🤖 使用模型: {model_name}\n\n"
            f"## 🧭 回答模式: {mode}\n"
            f"- 检索置信度: {route_info.get('confidence_level', 'unknown')} "
            f"({route_info.get('confidence_score', 0)})\n"
            f"- 路由说明: {route_info.get('reason', '无')}\n"
            f"- 提示: {notices.get(mode, notices['soft_rag'])}\n\n"
            f"{answer}"
        )

    def _generate_fallback_answer(self, question: str, classification: Dict, retrieved_docs: List[Dict]) -> str:
        """生成备用回答（当API调用失败时）"""
        if classification['label'] == 'definition':
            return self._generate_definition_fallback(question)
        if classification['label'] == 'usage':
            return self._generate_usage_fallback(question)
        if classification['label'] == 'error_debug':
            return self._generate_error_debug_fallback(question)
        if classification['label'] == 'comparison':
            return self._generate_comparison_fallback(question)
        return self._generate_faq_fallback(question)

    def _generate_definition_fallback(self, question: str) -> str:
        """生成定义类问题的备用回答，代码练习和综合案例根据用户问题动态生成"""
        code_ex1 = f"练习1：请编写一个函数，演示“{question}”相关的基本用法。"
        code_ex2 = f"练习2：请实现一个结构体或算法，体现“{question}”的核心特性。"
        case_req = f"案例要求：设计一个小项目，要求充分体现“{question}”的实际应用场景。"
        case_steps = "实现步骤：1. 明确项目目标和输入输出；2. 设计主要数据结构和函数；3. 实现核心功能；4. 编写测试用例验证。"
        return f"""
<div class=\"system-section\">
  <div class=\"system-section-title\"><i class=\"fas fa-book\"></i> 概念定义</div>
  <ol class=\"system-section-list\">
    <li><strong>{question.replace('是什么', '').replace('？', '').replace('什么意思', '')}</strong>是Rust编程语言中的一个重要概念。</li>
    <li>这是Rust的核心特性之一</li>
    <li>确保内存安全和线程安全</li>
    <li>编译时检查，运行时零开销</li>
    <li>提供强大的抽象能力</li>
  </ol>
  <div class=\"system-section-title\"><i class=\"fas fa-code\"></i> 代码练习</div>
  <ol class=\"system-section-list\">
    <li>{code_ex1}</li>
    <li>{code_ex2}</li>
  </ol>
  <div class=\"system-section-title\"><i class=\"fas fa-lightbulb\"></i> 综合案例</div>
  <ol class=\"system-section-list\">
    <li>{case_req}</li>
    <li>{case_steps}</li>
  </ol>
  <div class=\"system-section-title\"><i class=\"fas fa-edit\"></i> 实践练习</div>
  <p>想要实践这些代码练习？点击这里进入 <a href=\"/code_editor\" target=\"_blank\"><b>代码编辑器</b></a> 进行在线编程！</p>
</div>
"""

    def _generate_usage_fallback(self, question: str) -> str:
        """生成用法类问题的备用回答"""
        return f"""## 基本用法

以下是**{question.replace('怎么', '').replace('如何', '').replace('使用', '').replace('？', '')}**的基本用法：

### 代码示例
```rust
fn main() {{
    let result = example_function();
    println!("结果: {{}}", result);
}}

fn example_function() -> i32 {{
    42
}}
```

### 参数说明
- param1: 第一个参数的作用
- param2: 第二个参数的作用

### 最佳实践
1. 遵循Rust的命名约定
2. 使用适当的错误处理
3. 考虑性能影响
4. 编写清晰的文档

### 🔧 实践练习
想要运行这些代码示例？点击这里进入 <a href="/code_editor" target="_blank"><b>代码编辑器</b></a> 进行在线编程练习！"""

    def _generate_error_debug_fallback(self, question: str) -> str:
        """生成错误调试类问题的备用回答"""
        return f"""## 错误分析

您遇到的**{question.replace('错误', '').replace('问题', '').replace('？', '')}**通常是由于以下原因：

### 常见原因
- 借用检查器规则违反
- 生命周期不匹配
- 类型不匹配
- 所有权问题

### 解决方案
```rust
let mut v = vec![1, 2, 3];
v.push(4);
let first = &v[0];
```

### 调试技巧
1. 仔细阅读编译器错误信息
2. 使用 `cargo check` 进行静态检查
3. 逐步简化代码定位问题
4. 查看官方文档和示例
"""

    def _generate_comparison_fallback(self, question: str) -> str:
        """生成对比类问题的备用回答"""
        return f"""## 对比分析

**{question.replace('区别', '').replace('不同', '').replace('比较', '').replace('？', '')}**的主要差异：

### 核心差异
| 特性 | Rust | 其他语言 |
|------|------|----------|
| 内存管理 | 所有权系统 | 垃圾回收/手动管理 |
| 并发安全 | 编译时检查 | 运行时检查 |
| 性能 | 零开销抽象 | 可能有运行时开销 |
| 学习曲线 | 较陡峭 | 相对平缓 |
"""

    def _generate_faq_fallback(self, question: str) -> str:
        """生成FAQ类问题的备用回答"""
        return f"""## 问题解答

关于**{question.replace('？', '')}**的详细解答：

### 学习资源
- [Rust官方文档](https://doc.rust-lang.org/)
- [Rust Book](https://doc.rust-lang.org/book/)
- [Rust by Example](https://doc.rust-lang.org/rust-by-example/)
- [Rust社区](https://users.rust-lang.org/)
"""
