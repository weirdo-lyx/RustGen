#主模块import json
import os
from question_classifier import QuestionClassifier
from semantic_retriever import SemanticRetriever
from answer_generator import AnswerGenerator
from retrieval_router import RetrievalRouter
from performance_timer import global_timer, StepTimer, APITimer
from multimodal_renderer import MultimodalRenderer
from context_manager import ContextManager
from video_retriever import VideoRetriever
import json

class KnowledgeExplanationAgent:
    def __init__(self):
        self.classifier = QuestionClassifier()
        self.retriever = SemanticRetriever()
        self.generator = AnswerGenerator()
        self.router = RetrievalRouter()
        self.renderer = MultimodalRenderer()
        self.context_manager = ContextManager()
        self.video_retriever = VideoRetriever()

    def process_question(self, user_id, question, session_id=None, preferred_model=None):
        """处理用户问题的完整流程"""
        try:
            # M1: 问题分类
            with StepTimer("问题分类"):
                classification = self.classifier.classify(question)
                global_timer.add_info("问题类型", classification['label'])
                print(f"问题分类: {classification}")
            
            # # M2: 语义检索（可选，当前知识库为空可跳过或返回空列表）
            # retrieved_docs = []  # 暂不使用知识库

            # M2: 语义检索
            with StepTimer("语义检索"):
                retrieved_docs = self.retriever.retrieve(question, classification['label'])
                global_timer.add_info("检索结果数量", len(retrieved_docs))

            with StepTimer("检索路由"):
                route_info = self.router.decide(question, classification, retrieved_docs)
                global_timer.add_info("回答模式", route_info['mode'])
            
            # M5: 上下文管理
            with StepTimer("获取上下文"):
                context = self.context_manager.get_context(session_id or user_id)
            
            # M3: 回答生成
            with StepTimer("回答生成"):
                answer_markdown = self.generator.generate(
                    question=question,
                    classification=classification,
                    retrieved_docs=retrieved_docs,
                    context=context,
                    preferred_model=preferred_model,
                    route_info=route_info
                )
            
            # 添加视频搜索结果
            with StepTimer("视频检索"):
                video_results = self.video_retriever.retrieve_relevant_videos(question, top_k=3)
                if video_results:
                    formatted_videos = self.video_retriever.format_search_results(video_results)
                    # 将视频结果添加到回答末尾
                    video_section = "\n\n### 📺 相关视频资源\n\n"
                    for i, video in enumerate(formatted_videos):
                        video_section += f"**推荐视频 {i+1}**\n"
                        video_section += f"- 📺 视频名称: {video['video_name']}\n"
                        video_section += f"- 🔗 视频链接: [{video['video_url']}]({video['video_url']})\n"
                        video_section += f"- ⭐ 相关度: {video['relevance_score']:.2%}\n\n"
                    answer_markdown += video_section
            
            # M4: 更新上下文（记录对话历史）
            with StepTimer("更新上下文"):
                self.context_manager.update_context(
                    session_id or user_id,
                    question,
                    answer_markdown,
                    classification
                )
            
            # 只返回Markdown内容，不做多模态HTML渲染
            return {
                'status': 'success',
                'classification': classification,
                'answer_markdown': answer_markdown,
                'route_info': route_info
            }
        except Exception as e:
            return {
                'status': 'error',
                'message': f'处理问题时出错: {str(e)}'
            }

if __name__ == "__main__":
    agent = KnowledgeExplanationAgent()
    
    print("=== 知识解释智能体系统 ===")
    print("支持的问题类型: definition, usage, error_debug, comparison, faq, code")
    print("输入 'exit' 退出\n")
    
    while True:
        user_id = input("用户ID: ")
        if user_id.lower() == 'exit':
            break
            
        question = input("问题: ")
        if question.lower() == 'exit':
            break
            
        result = agent.process_question(user_id, question)
        
        if result['status'] == 'success':
            print(f"\n=== 处理结果 ===")
            print(f"问题类型: {result['classification']['label']}")
            print(f"置信度: {result['classification']['confidence']:.3f}")
            print(f"\n=== 生成的回答 ===")
            print(result['answer_markdown'])
        else:
            print(f"错误: {result['message']}")
        
        print("\n" + "="*50 + "\n")
