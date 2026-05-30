# 关键词检索模块

import json
import os
import re
from typing import List, Dict
import logging

# 配置日志（默认设置为WARNING级别以减少性能影响）
logging.basicConfig(level=logging.WARNING, format='%(asctime)s - %(name)s - %(levelname)s - %(message)s')
logger = logging.getLogger(__name__)

# 尝试导入jieba进行中文分词
try:
    import jieba
    import logging as jieba_logging
    
    JIEBA_AVAILABLE = True
    # 禁用jieba的日志输出以提高性能
    jieba_logging.basicConfig(level=logging.ERROR)
except ImportError:
    print("警告: jieba库未安装，将使用简单分词方法，对中文支持有限")
    JIEBA_AVAILABLE = False


# 下载faiss，numpy，sentence_transformers：pip install faiss-cpu numpy sentence-transformers

class SemanticRetriever:
    def __init__(self, kb_path='rust_knowledge_base/rust_docs_sample.json'):
        self.kb_path = kb_path
        self.knowledge_base = self._load_knowledge_base()
        self.core_topics = {
            "生命周期", "所有权", "借用", "trait", "泛型", "结构体", "枚举",
            "match", "option", "result", "迭代器", "闭包", "string", "&str", "vec"
        }
        
        # 仅保留token缓存
        self.token_cache = {}
    
    def _load_knowledge_base(self) -> List[Dict]:  # 知识库加载并标准化
        """加载知识库并转换为统一格式"""
        if os.path.exists(self.kb_path):
            with open(self.kb_path, 'r', encoding='utf-8') as f:
                raw_docs = json.load(f)

            # 转换格式以匹配代码期望的结构
            converted_docs = []
            for i, doc in enumerate(raw_docs):
                # 优先使用知识库中已有的tags：如果存在且非空，直接使用；否则自动提取
                if 'tags' in doc and doc['tags']:  # 检查tags字段存在且不为空（空列表/空字符串都不满足）
                    tags = doc['tags']
                    # 可选：对已有tags做简单清洗（去重、过滤短词，保持数据一致性）
                    tags = list(dict.fromkeys([t.strip() for t in tags if len(t.strip()) > 1]))[:10]
                else:
                    # 无已有tags，自动从内容提取关键词作为标签
                    tags = []
                    if 'content' in doc:
                        # 简单的关键词提取，实际项目中可以使用更复杂的NLP方法
                        content_words = doc['content'].lower().split()
                        # 过滤掉常见停用词和短词
                        common_stopwords = set(
                            ['的', '了', '和', '是', '在', '有', '我', '他', '她', '它', '这', '那', '为', '与', '而',
                             '就', '都', '但', '及', '于', '要', '把', '将', '被', '也', '更', '还', '你', '您', '们'])
                        keywords = [word.strip('.,;!?\n') for word in content_words if
                                    word not in common_stopwords and len(word) > 2]
                        # 去重并取前10个关键词作为标签
                        tags = list(dict.fromkeys(keywords))[:10]

                # 优先使用知识库中已有的category：如果存在且非"unknown"，直接使用；否则自动分类
                category = doc.get('category', 'unknown')  # 先读取已有category，默认unknown
                if category == 'unknown' or not category:  # 仅当category为unknown或空时，执行自动分类
                    title_lower = doc.get('title', '').lower()
                    content_lower = doc.get('content', '').lower()

                    # 简单的分类规则
                    if any(word in title_lower or word in content_lower for word in
                           ['什么是', '什么', '定义', '概念', '介绍']):
                        category = 'definition'
                    elif any(word in title_lower or word in content_lower for word in
                             ['如何', '使用', '用法', '怎么', '步骤']):
                        category = 'usage'
                    elif any(word in title_lower or word in content_lower for word in
                             ['错误', '问题', 'debug', '修复', '解决']):
                        category = 'error_debug'
                    elif any(word in title_lower or word in content_lower for word in
                             ['比较', '区别', 'vs', 'vs.', '对比']):
                        category = 'comparison'
                    else:
                        category = 'faq'  # 默认归为常见问题

                keywords = doc.get('keywords') or []
                if not keywords:
                    keywords = tags[:]

                related_topics = doc.get('related_topics') or []
                error_types = doc.get('error_types') or []

                # 标准化文档格式（统一字段）
                converted_doc = {
                    "id": doc.get("id", f"k{i + 1:03d}"),
                    "topic": doc.get("title", ""),  # 使用title作为topic
                    "content": doc.get("content", ""),
                    "tags": tags,  # 优先用已有tags，无则自动提取
                    "category": category,  # 优先用已有category，无则自动分类
                    "code": doc.get("code", ""),
                    "difficulty": doc.get("difficulty", "beginner"),
                    "source": doc.get("source", "Rust 教学知识库"),
                    "chapter": doc.get("chapter", ""),
                    "keywords": list(dict.fromkeys([k.strip() for k in keywords if str(k).strip()]))[:12],
                    "related_topics": list(dict.fromkeys([t.strip() for t in related_topics if str(t).strip()]))[:8],
                    "error_types": list(dict.fromkeys([t.strip() for t in error_types if str(t).strip()]))[:8],
                }
                converted_docs.append(converted_doc)

            print(
                f"知识库加载完成，共{len(converted_docs)}条记录，平均每文档标签数: {sum(len(doc['tags']) for doc in converted_docs) / len(converted_docs):.1f}")
            return converted_docs
        else:
            # 若知识库文件不存在，返回默认知识库
            return [
                {
                    "id": "k001",
                    "topic": "生命周期",
                    "content": "Rust的生命周期用于确保引用始终有效。生命周期是引用保持有效的作用域。",
                    "tags": ["生命周期", "引用", "作用域"],
                    "category": "definition",
                    "code": "fn longest<'a>(x: &'a str, y: &'a str) -> &'a str {\n    if x.len() > y.len() { x } else { y }\n}"
                },
                {
                    "id": "k002",
                    "topic": "所有权",
                    "content": "Rust的所有权系统是内存安全的核心。每个值都有一个所有者，当所有者离开作用域时，值会被丢弃。",
                    "tags": ["所有权", "内存管理", "作用域"],
                    "category": "definition",
                    "code": "let s1 = String::from(\"hello\");\nlet s2 = s1; // s1的所有权移动到s2"
                },
                {
                    "id": "k003",
                    "topic": "可变变量",
                    "content": "使用mut关键字声明可变变量，允许修改变量的值。",
                    "tags": ["变量", "mut", "可变性"],
                    "category": "usage",
                    "code": "let mut x = 5;\nx = 10; // 可以修改"
                },
                {
                    "id": "k004",
                    "topic": "借用检查器错误",
                    "content": "借用检查器错误通常是由于违反了Rust的借用规则导致的。常见错误包括同时存在可变和不可变借用。",
                    "tags": ["借用检查器", "错误", "调试"],
                    "category": "error_debug",
                    "code": "let mut v = vec![1, 2, 3];\nlet first = &v[0];\nv.push(4); // 错误：同时存在可变和不可变借用"
                },
                {
                    "id": "k005",
                    "topic": "Rust vs C++",
                    "content": "Rust和C++都是系统编程语言，但Rust通过所有权系统提供内存安全，而C++需要手动管理内存。",
                    "tags": ["Rust", "C++", "比较"],
                    "category": "comparison",
                    "code": "// Rust: 自动内存管理\nlet s = String::from(\"hello\");\n// C++: 手动内存管理\n// std::string s = \"hello\";"
                }
            ]

    def _tokenize_text(self, text: str) -> List[str]:  # 文本分词
        """
        对文本进行分词，支持中英文，并使用缓存避免重复计算
        """
        # 检查缓存
        if text in self.token_cache:
            return self.token_cache[text]
        
        # 去除空白字符和特殊字符
        text = re.sub(r'\s+|[,.!?;\n]', ' ', text.lower().strip())

        # 检查文本中是否包含中文字符
        if JIEBA_AVAILABLE and re.search(r'[\u4e00-\u9fff]', text):
            # 使用jieba分词处理中文
            result = list(jieba.cut(text))
        else:
            # 英文分词（按空格）+ 简单中文分词（按字）
            # 提取所有汉字作为单独的词
            chinese_chars = re.findall(r'[\u4e00-\u9fff]', text)
            # 提取英文单词
            english_words = re.findall(r'[a-zA-Z]+', text)
            # 合并结果
            result = chinese_chars + english_words
        
        # 存入缓存
        self.token_cache[text] = result
        return result
    


    def retrieve(self, question: str, question_type: str = None, top_k: int = 3, debug: bool = False) -> List[Dict]:
        """
        关键词检索相关文档
        """
        try:
            # 对问题进行分词
            question_tokens = set(self._tokenize_text(question))
            
            if debug:
                print(f"关键词检索问题: '{question}'")
                print(f"问题分词: {question_tokens}")
            
            results = []
            for doc in self.knowledge_base:
                # 提取文档的关键词
                doc_keywords = set()
                
                # 提取主题中的关键词
                if doc.get('topic'):
                    doc_keywords.update(self._tokenize_text(doc['topic']))
                
                # 提取分类中的关键词
                if doc.get('category'):
                    doc_keywords.update(self._tokenize_text(doc['category']))
                
                # 提取标签作为关键词
                if doc.get('tags'):
                    for tag in doc['tags']:
                        doc_keywords.update(self._tokenize_text(tag))

                # 提取显式keywords字段，提高门控判断的稳定性
                if doc.get('keywords'):
                    for keyword in doc['keywords']:
                        doc_keywords.update(self._tokenize_text(keyword))

                # 相关主题对边缘问题也有帮助
                if doc.get('related_topics'):
                    for topic in doc['related_topics']:
                        doc_keywords.update(self._tokenize_text(topic))
                
                # 提取内容中的关键词（取前100个字符进行分词）
                if doc.get('content'):
                    content_preview = doc['content'][:100]
                    doc_keywords.update(self._tokenize_text(content_preview))
                
                # 计算关键词匹配分数
                common_keywords = set()
                score = 0.0
                if question_tokens and doc_keywords:
                    # 计算交集的大小（共同关键词的数量）
                    common_keywords = question_tokens.intersection(doc_keywords)
                    score = len(common_keywords) / len(question_tokens)

                score += self._calculate_topic_bonus(question, question_tokens, doc)
                
                # 类型匹配加分
                category_match = bool(question_type and doc.get('category') == question_type)
                if category_match:
                    score += 0.1
                
                # 只保留有匹配的结果
                if score > 0:
                    content_text = doc.get('content', '')
                    snippet = content_text[:180] + ('...' if len(content_text) > 180 else '')
                    results.append({
                        **doc,
                        'score': float(score),
                        'matched_keywords': sorted(common_keywords),
                        'coverage_ratio': float(len(common_keywords) / len(question_tokens)) if question_tokens else 0.0,
                        'category_match': category_match,
                        'has_code': bool(doc.get('code')),
                        'evidence_snippet': snippet
                    })
            
            # 按分数排序并返回前top_k个结果
            results.sort(key=lambda x: x['score'], reverse=True)
            results = results[:top_k]

            for rank, result in enumerate(results, start=1):
                result['rank'] = rank
            
            if debug:
                print(f"关键词检索返回 {len(results)} 个结果")
            
            return results
        except Exception as e:
            print(f"关键词检索失败: {e}")
            return []

    def _calculate_topic_bonus(self, question: str, question_tokens: set, doc: Dict) -> float:
        """对生命周期/所有权等核心概念进行精确主题加权，减少宽泛召回。"""
        bonus = 0.0
        question_lower = question.lower()
        topic = doc.get('topic', '')
        topic_lower = topic.lower()
        tags_lower = {str(tag).lower() for tag in doc.get('tags', [])}
        keywords_lower = {str(keyword).lower() for keyword in doc.get('keywords', [])}

        # 标题精确命中优先级最高，避免“生命周期”问题被其他Rust概念挤掉
        if topic and topic in question:
            bonus += 0.35

        # 对核心概念做额外加权
        normalized_question_tokens = {token.lower() for token in question_tokens}
        mentioned_core_topics = {
            core for core in self.core_topics
            if core in question_lower or core in normalized_question_tokens
        }
        for core_topic in mentioned_core_topics:
            if core_topic in topic_lower:
                bonus += 0.30
            elif core_topic in tags_lower or core_topic in keywords_lower:
                bonus += 0.18

        # 对“讲解/解释/介绍某概念”这类问题，主题词在标题前部出现时额外加分
        for token in normalized_question_tokens:
            if len(token) >= 2 and topic_lower.startswith(token):
                bonus += 0.08
                break

        return bonus

        # """语义检索相关文档"""
        # # 向量检索模式（优先）
        # if self.model and self.index:
        #     try:
        #         return self._vector_retrieve(question, question_type, top_k)
        #     except Exception as e:
        #         print(f"向量检索失败: {str(e)}")
        #         print("切换到备用检索方法: 关键词匹配")
        # else:
        #     print("模型或索引未初始化，使用备用检索方法: 关键词匹配")
        # # 备用关键词匹配模式
        # return self._keyword_retrieve(question, question_type, top_k)

    # def _vector_retrieve(self, question: str, question_type: str = None, top_k: int = 3) -> List[Dict]:
    #     """使用向量检索相关文档"""
    #     # 将问题转换为向量
    #     query_embedding = self.model.encode([question], normalize_embeddings=True).astype(np.float32)
    #
    #     # 使用FAISS进行相似度搜索 - 增加搜索范围
    #     # search_k = min(top_k * 3, len(self.knowledge_base))
    #     total_docs = len(self.knowledge_base)
    #     search_k = min(total_docs, top_k * 10)
    #     scores, indices = self.index.search(query_embedding, search_k)
    #
    #     print(f"检索问题: '{question}'")
    #     print(f"搜索到 {len(indices[0])} 个候选结果")
    #
    #     results = []
    #     for i, (score, idx) in enumerate(zip(scores[0], indices[0])):
    #         if idx < len(self.knowledge_base):
    #             doc = self.knowledge_base[idx]
    #
    #             # 计算综合评分
    #             final_score = self._calculate_comprehensive_score(score, doc, question, question_type)
    #
    #             # 降低阈值并优化过滤逻辑
    #             # 1. 首先降低阈值到0.2，让更多文档能被检索到
    #             # 2. 对于特定情况可以进一步放宽限制
    #             is_relevant = False
    #
    #             # 基本条件：分数超过阈值
    #             if final_score > 0.2:
    #                 is_relevant = True
    #             # 如果问题和文档标题有较多重叠，即使分数略低也考虑
    #             elif final_score > 0.15:
    #                 question_tokens = set(self._tokenize_text(question))
    #                 topic_tokens = set(self._tokenize_text(doc.get('topic', '')))
    #                 if topic_tokens and len(question_tokens & topic_tokens) / len(topic_tokens) > 0.5:
    #                     print(f"DEBUG: 标题高度相关，破格录取: {doc.get('topic', '无标题')}")
    #                     is_relevant = True
    #
    #             # 分类匹配可以适当放宽
    #             category_match = not question_type or doc.get('category') == question_type or question_type == "unknown"
    #
    #             if is_relevant and category_match:
    #                 results.append({
    #                     **doc,
    #                     'score': float(final_score)
    #                 })
    #
    #             # 如果已经收集到足够的文档，提前结束
    #             if len(results) >= top_k:
    #                 break
    #
    #     # 按分数排序
    #     results.sort(key=lambda x: x['score'], reverse=True)
    #     print(f"返回 {len(results)} 个最终结果")
    #     return results
    #
    # def _keyword_retrieve(self, question: str, question_type: str = None, top_k: int = 3) -> List[Dict]:
    #     """备用关键词检索方法"""
    #     results = []
    #
    #     for doc in self.knowledge_base:
    #         score = 0
    #
    #         # 基于问题类型的过滤
    #         if question_type and doc.get('category') == question_type:
    #             score += 0.5
    #
    #         # 关键词匹配（使用改进的分词方法）
    #         question_tokens = set(self._tokenize_text(question))
    #         content_tokens = set(self._tokenize_text(doc['content']))
    #         tag_tokens = set()
    #         for tag in doc.get('tags', []):
    #             tag_tokens.update(self._tokenize_text(tag))
    #
    #         # 计算匹配度
    #         content_match = len(question_tokens & content_tokens) / len(question_tokens) if question_tokens else 0
    #         tag_match = len(question_tokens & tag_tokens) / len(question_tokens) if question_tokens else 0
    #
    #         score += content_match * 0.3 + tag_match * 0.2
    #
    #         if score > 0:
    #             results.append({
    #                 **doc,
    #                 'score': score
    #             })
    #
    #     # 按分数排序并返回top_k
    #     results.sort(key=lambda x: x['score'], reverse=True)
    #     return results[:top_k]

    def add_document(self, doc: Dict):
        """
        添加新文档到知识库
        """
        if 'id' not in doc:
            doc['id'] = f"k{len(self.knowledge_base) + 1:03d}"
        self.knowledge_base.append(doc)

        # 保存到文件
        try:
            with open(self.kb_path, 'w', encoding='utf-8') as f:
                json.dump(self.knowledge_base, f, ensure_ascii=False, indent=2)
            print(f"成功添加文档: {doc.get('topic', '无标题')}")
        except Exception as e:
            print(f"警告: 保存文档到文件失败: {str(e)}")

if __name__ == "__main__":
    print("开始测试语义检索模块...")
    # 创建检索器实例，默认不使用调试模式
    retriever = SemanticRetriever()

    # 测试问题
    test_questions = [
        "变量如何声明？",
        "什么是可变变量？",
        "如何定义函数？"
    ]

    # 启用调试模式进行测试
    for question in test_questions:
        print(f"\n=== 测试问题: {question} ===")
        results = retriever.retrieve(question, top_k=2, debug=True)

        for i, result in enumerate(results):
            print(f"{i + 1}. 主题: {result['topic']}, 分数: {result['score']:.4f}")
            print(f"   内容: {result['content']}")
            print()
