# 问题分类模块
import json

import openai

from config import QUESTION_LABELS, SPARK_API_KEY, SPARK_BASE_URL, SPARK_MODEL
from model_status import model_status


class QuestionClassifier:
    def __init__(self, api_key=SPARK_API_KEY):
        self.client = openai.OpenAI(api_key=api_key, base_url=SPARK_BASE_URL)
        self.labels = QUESTION_LABELS

    def classify(self, question):
        """分类用户问题"""
        system_prompt = """你是一个Rust编程问题分类专家。请将用户的问题分类为以下7种类型之一：

1. greeting - 问候语类：打招呼、问候、寒暄等
2. definition - 概念定义类：询问Rust概念、术语的定义和含义
3. usage - 用法说明类：询问如何使用某个功能、语法或API
4. error_debug - 错误调试类：询问编译错误、运行时错误或调试问题
5. comparison - 语言/概念对比类：比较Rust与其他语言或概念的异同
6. faq - 常见问题类：一般性的Rust学习问题或最佳实践
7. code - 编程代码类：关于代码的解释和详解，包括代码运行逻辑、含义、作用等

请只返回JSON格式：{"label": "分类标签", "confidence": 置信度}"""

        if model_status.status['spark']['available']:
            try:
                response = self.client.chat.completions.create(
                    model=SPARK_MODEL,
                    messages=[
                        {"role": "system", "content": system_prompt},
                        {"role": "user", "content": f"请分类这个问题：{question}"}
                    ],
                    max_tokens=100,
                    temperature=0.1
                )
                result_text = response.choices[0].message.content.strip()
                result = json.loads(result_text)
                if result['label'] not in self.labels:
                    result['label'] = 'faq'
                model_status.update_status('spark', True)
                model_status.switch_model('spark')
                return result
            except Exception as e:
                print(f"Spark分类API调用失败: {e}")
                model_status.update_status('spark', False, str(e))

        print("使用本地规则分类作为备用方案")
        model_status.update_status('fallback', True)
        model_status.switch_model('fallback')
        return self._rule_based_classify(question)

    def _rule_based_classify(self, question):
        """基于规则的备用分类方法"""
        question_lower = question.lower()

        greeting_keywords = ['你好', 'hello', 'hi', '早上好', '下午好', '晚上好', '你好吗', 'how are you', 'good morning', 'good afternoon', 'good evening']
        definition_keywords = ['是什么', '什么意思', '定义', '概念', '术语', '讲解', '解释', '介绍', '说说', '聊聊']
        usage_keywords = ['怎么', '如何', '使用', '用法', '语法']
        error_keywords = ['错误', '编译', '运行', '调试', '问题', '失败']
        comparison_keywords = ['区别', '不同', '比较', 'vs', '对比']
        code_keywords = ['代码', '这段', '解释', '详解', '逻辑', '作用', '含义', '分析']
        core_concept_keywords = [
            '生命周期', '所有权', '借用', 'trait', '泛型', '枚举', '结构体', '闭包',
            '迭代器', '引用', 'move', 'copy', 'clone', 'result', 'option'
        ]

        if any(keyword in question_lower for keyword in greeting_keywords):
            return {"label": "greeting", "confidence": 0.9}
        if any(keyword in question_lower for keyword in code_keywords) and ("\n" in question or "```" in question or "fn " in question or "let " in question):
            return {"label": "code", "confidence": 0.8}
        if any(keyword in question_lower for keyword in definition_keywords) and any(
            keyword in question_lower for keyword in core_concept_keywords
        ):
            return {"label": "definition", "confidence": 0.9}
        if any(keyword in question_lower for keyword in definition_keywords):
            return {"label": "definition", "confidence": 0.8}
        if any(keyword in question_lower for keyword in core_concept_keywords):
            return {"label": "definition", "confidence": 0.75}
        if any(keyword in question_lower for keyword in usage_keywords):
            return {"label": "usage", "confidence": 0.8}
        if any(keyword in question_lower for keyword in error_keywords):
            return {"label": "error_debug", "confidence": 0.8}
        if any(keyword in question_lower for keyword in comparison_keywords):
            return {"label": "comparison", "confidence": 0.8}
        return {"label": "faq", "confidence": 0.6}
