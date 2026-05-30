from typing import Dict, List


class RetrievalRouter:
    """根据检索质量在严格RAG、软RAG和纯模型回答之间动态路由。"""

    STRICT_THRESHOLD = 0.75
    SOFT_THRESHOLD = 0.45
    DEFINITION_STRICT_THRESHOLD = 0.68
    CORE_CONCEPTS = {
        "生命周期",
        "所有权",
        "借用",
        "泛型",
        "trait",
        "特征",
        "option",
        "result",
        "字符串",
        "string",
        "&str",
        "vec",
        "结构体",
        "枚举",
    }

    def decide(self, question: str, classification: Dict, retrieved_docs: List[Dict]) -> Dict:
        if not retrieved_docs:
            return {
                "mode": "llm_only",
                "confidence_score": 0.0,
                "confidence_level": "low",
                "reason": "知识库未检索到相关证据"
            }

        top1_score = min(float(retrieved_docs[0].get("score", 0.0)), 1.0)
        avg_top3_score = min(
            sum(float(doc.get("score", 0.0)) for doc in retrieved_docs[:3]) / max(len(retrieved_docs[:3]), 1),
            1.0
        )
        keyword_coverage = min(
            sum(float(doc.get("coverage_ratio", 0.0)) for doc in retrieved_docs[:3]) / max(len(retrieved_docs[:3]), 1),
            1.0
        )
        category_match = 1.0 if any(doc.get("category_match") for doc in retrieved_docs[:3]) else 0.0
        code_support = self._compute_code_support(classification, retrieved_docs)

        confidence_score = (
            0.35 * top1_score +
            0.20 * avg_top3_score +
            0.20 * keyword_coverage +
            0.15 * category_match +
            0.10 * code_support
        )

        confidence_score += self._definition_focus_bonus(question, classification, retrieved_docs)
        confidence_score = min(confidence_score, 1.0)

        if self._should_use_definition_strict_mode(question, classification, retrieved_docs, confidence_score):
            mode = "strict_rag"
            level = "high"
        elif confidence_score >= self.STRICT_THRESHOLD:
            mode = "strict_rag"
            level = "high"
        elif confidence_score >= self.SOFT_THRESHOLD:
            mode = "soft_rag"
            level = "medium"
        else:
            mode = "llm_only"
            level = "low"

        reason = self._build_reason(
            top1_score=top1_score,
            keyword_coverage=keyword_coverage,
            category_match=category_match,
            code_support=code_support,
            mode=mode
        )

        return {
            "mode": mode,
            "confidence_score": round(confidence_score, 3),
            "confidence_level": level,
            "reason": reason
        }

    def _definition_focus_bonus(self, question: str, classification: Dict, retrieved_docs: List[Dict]) -> float:
        if (classification or {}).get("label") != "definition" or not retrieved_docs:
            return 0.0

        top_doc = retrieved_docs[0]
        question_lower = question.lower()
        topic_lower = str(top_doc.get("topic", "")).lower()
        bonus = 0.0

        if topic_lower and topic_lower in question_lower:
            bonus += 0.08

        core_topics = [
            "生命周期", "所有权", "借用", "trait", "泛型", "结构体", "枚举",
            "option", "result", "string", "&str", "vec"
        ]
        if any(topic in question_lower and topic in topic_lower for topic in core_topics):
            bonus += 0.06

        return bonus

    def _should_use_definition_strict_mode(
        self,
        question: str,
        classification: Dict,
        retrieved_docs: List[Dict],
        confidence_score: float
    ) -> bool:
        if (classification or {}).get("label") != "definition" or not retrieved_docs:
            return False

        top_doc = retrieved_docs[0]
        question_lower = question.lower()
        topic_lower = str(top_doc.get("topic", "")).lower()
        matched_keywords = {str(keyword).lower() for keyword in top_doc.get("matched_keywords", [])}
        concept_hit = topic_lower and topic_lower in question_lower
        keyword_hit = any(token in question_lower for token in matched_keywords if len(token) >= 2)
        core_concept_hit = any(concept in question_lower for concept in self.CORE_CONCEPTS)
        top_doc_is_core = any(
            concept in topic_lower
            or concept in {str(tag).lower() for tag in top_doc.get("tags", [])}
            or concept in {str(keyword).lower() for keyword in top_doc.get("keywords", [])}
            for concept in self.CORE_CONCEPTS
        )

        if core_concept_hit and top_doc_is_core and confidence_score >= 0.58:
            return True

        return confidence_score >= self.DEFINITION_STRICT_THRESHOLD and (concept_hit or keyword_hit)

    def _compute_code_support(self, classification: Dict, retrieved_docs: List[Dict]) -> float:
        label = (classification or {}).get("label", "")
        needs_code = label in {"usage", "error_debug", "code"}
        has_code = any(doc.get("has_code") for doc in retrieved_docs[:3])
        if needs_code:
            return 1.0 if has_code else 0.0
        return 0.5 if has_code else 0.0

    def _build_reason(
        self,
        top1_score: float,
        keyword_coverage: float,
        category_match: float,
        code_support: float,
        mode: str
    ) -> str:
        parts = []
        if top1_score >= 0.7:
            parts.append("Top1结果相关度较高")
        elif top1_score >= 0.4:
            parts.append("Top1结果相关度中等")
        else:
            parts.append("Top1结果相关度偏低")

        if keyword_coverage >= 0.5:
            parts.append("问题关键词覆盖较充分")
        else:
            parts.append("问题关键词覆盖有限")

        if category_match:
            parts.append("检索类别与问题类型一致")
        else:
            parts.append("检索类别与问题类型匹配不足")

        if code_support >= 1.0:
            parts.append("检索结果包含可用代码证据")
        elif code_support > 0:
            parts.append("检索结果包含部分代码线索")

        route_text = {
            "strict_rag": "适合走证据约束回答",
            "soft_rag": "适合走检索辅助回答",
            "llm_only": "建议回退到通用模型回答"
        }.get(mode, "")
        if route_text:
            parts.append(route_text)

        return "；".join(parts)
