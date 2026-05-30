# 视频检索模块
# 用于基于用户问题检索相关视频

import re
from typing import List, Dict, Set
from video_database import VideoDatabase

# 尝试导入jieba进行中文分词
JIEBA_AVAILABLE = False
try:
    import jieba
    import logging
    import logging as jieba_logging
    JIEBA_AVAILABLE = True
    # 禁用jieba的日志输出以提高性能
    jieba_logging.basicConfig(level=logging.ERROR)
except ImportError:
    print("警告: jieba库未安装，将使用简单分词方法，对中文支持有限")

# 如果jieba可用，设置日志级别
if JIEBA_AVAILABLE:
    import logging
    jieba.setLogLevel(logging.INFO)

class VideoRetriever:
    def __init__(self):
        """
        初始化视频检索器
        """
        self.database = VideoDatabase()
        self.token_cache = {}
    
    def _tokenize_text(self, text: str) -> List[str]:
        """
        对文本进行分词
        :param text: 输入文本
        :return: 分词结果列表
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
        
        # 过滤掉停用词和太短的词
        stopwords = set([
            '的', '了', '和', '是', '在', '有', '我', '他', '她', '它', '这', '那',
            '为', '与', '而', '就', '都', '但', '及', '于', '要', '把', '将', '被',
            '也', '更', '还', '你', '您', '们', 'a', 'an', 'the', 'and', 'or', 'but',
            'is', 'are', 'was', 'were', 'to', 'of', 'in', 'on', 'at', 'for', 'with'
        ])
        
        # 过滤停用词和长度为1的词（除非是中文字符）
        filtered_result = []
        for word in result:
            word = word.strip()
            if word and word not in stopwords:
                # 保留中文字符（长度为1也保留）和长度大于1的其他词
                if len(word) > 1 or (len(word) == 1 and re.match(r'[\u4e00-\u9fff]', word)):
                    filtered_result.append(word)
        
        # 存入缓存
        self.token_cache[text] = filtered_result
        return filtered_result
    
    def calculate_relevance_score(self, question: str, video: Dict) -> float:
        """
        计算问题与视频的相关性分数
        :param question: 用户问题
        :param video: 视频信息
        :return: 相关性分数（0-1之间）
        """
        # 对问题进行分词
        question_tokens = set(self._tokenize_text(question))
        if not question_tokens:
            return 0.0
        
        # 提取视频中的所有关键词信息
        video_keywords = set()
        
        # 从视频名称提取关键词
        if video.get('name'):
            video_keywords.update(self._tokenize_text(video['name']))
        
        # 从视频关键词字段提取关键词
        if video.get('keywords'):
            for keyword in video['keywords']:
                # 对每个关键词也进行分词
                video_keywords.update(self._tokenize_text(keyword))
        
        # 计算共同关键词的数量
        common_keywords = question_tokens.intersection(video_keywords)
        
        # 计算匹配分数
        if question_tokens:
            # 基础分数：共同关键词占问题关键词的比例
            base_score = len(common_keywords) / len(question_tokens)
            
            # 增强因子：如果视频名称中包含问题关键词，给予更高分数
            name_tokens = set(self._tokenize_text(video.get('name', '')))
            name_match_score = 0
            if name_tokens and question_tokens:
                name_match_count = len(question_tokens.intersection(name_tokens))
                name_match_score = name_match_count / len(question_tokens) * 0.3  # 额外30%的加分
            
            # 综合分数
            final_score = min(1.0, base_score + name_match_score)
            return final_score
        
        return 0.0
    
    def retrieve_relevant_videos(self, question: str, top_k: int = 3, min_score: float = 0.1) -> List[Dict]:
        """
        检索与问题相关的视频
        :param question: 用户问题
        :param top_k: 返回的最大视频数量
        :param min_score: 最小相关性分数阈值
        :return: 相关视频列表，按相关性分数排序
        """
        print(f"开始检索与问题相关的视频: '{question}'")
        
        # 获取所有视频
        all_videos = self.database.get_all_videos()
        if not all_videos:
            print("警告: 数据库中没有视频记录")
            return []
        
        # 计算每个视频的相关性分数
        scored_videos = []
        for video in all_videos:
            score = self.calculate_relevance_score(question, video)
            if score >= min_score:
                # 创建包含分数的副本
                scored_video = video.copy()
                scored_video['relevance_score'] = score
                scored_videos.append(scored_video)
        
        # 按相关性分数降序排序
        scored_videos.sort(key=lambda x: x['relevance_score'], reverse=True)
        
        # 返回前top_k个结果
        results = scored_videos[:top_k]
        
        # 输出检索结果信息
        print(f"检索完成，找到 {len(results)} 个相关视频 (共检查 {len(all_videos)} 个视频)")
        for i, video in enumerate(results):
            print(f"  {i+1}. {video['name']} - 相关度: {video['relevance_score']:.4f}")
        
        return results
    
    def format_search_results(self, results: List[Dict]) -> List[Dict]:
        """
        格式化搜索结果，只返回需要的信息
        :param results: 原始搜索结果
        :return: 格式化后的结果列表
        """
        formatted_results = []
        for video in results:
            formatted_results.append({
                'video_name': video['name'],
                'video_url': video['url'],
                'relevance_score': video.get('relevance_score', 0.0)
            })
        return formatted_results

# 测试代码
if __name__ == "__main__":
    print("开始测试视频检索功能...")
    
    # 初始化检索器
    retriever = VideoRetriever()
    
    # 测试问题
    test_questions = [
        "Python变量如何使用？",
        "什么是Rust所有权？",
        "机器学习算法有哪些？",
        "前端开发React教程",
        "python和rust有什么区别？"
    ]
    
    for question in test_questions:
        print(f"\n=== 测试问题: {question} ===")
        results = retriever.retrieve_relevant_videos(question, top_k=2)
        
        if results:
            print("\n相关视频:")
            formatted_results = retriever.format_search_results(results)
            for i, result in enumerate(formatted_results):
                print(f"{i+1}. 视频名称: {result['video_name']}")
                print(f"   视频链接: {result['video_url']}")
                print(f"   相关度: {result['relevance_score']:.4f}")
                print()
        else:
            print("未找到相关视频")
