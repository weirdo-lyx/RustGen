# 视频问答系统
# 提供用户交互界面，回答用户关于视频内容的问题

import os
import time
from video_retriever import VideoRetriever

class VideoQASystem:
    def __init__(self):
        """
        初始化视频问答系统
        """
        self.retriever = VideoRetriever()
        self.welcome_message = "欢迎使用视频问答系统！我可以帮您查找相关的教学视频。"
        self.exit_commands = ["退出", "quit", "exit", "q", "bye", "再见"]
        self.help_commands = ["帮助", "help", "h", "?"]
    
    def display_welcome(self):
        """
        显示欢迎信息
        """
        print("=" * 60)
        print(self.welcome_message)
        print("=" * 60)
        print("请输入您的问题，或者输入以下命令：")
        print("  - 帮助: 查看使用说明")
        print("  - 退出: 结束对话")
        print("=" * 60)
    
    def display_help(self):
        """
        显示帮助信息
        """
        print("\n使用说明：")
        print("1. 输入您的问题，系统会为您查找相关的教学视频")
        print("2. 您可以提问关于编程语言、技术概念、开发工具等方面的问题")
        print("3. 示例问题：")
        print("   - Python变量如何使用？")
        print("   - 什么是Rust所有权系统？")
        print("   - 机器学习算法有哪些？")
        print("4. 命令：")
        print("   - 帮助: 显示此帮助信息")
        print("   - 退出: 结束程序")
        print()
    
    def process_query(self, query: str):
        """
        处理用户查询
        :param query: 用户输入的查询
        """
        if not query or not query.strip():
            print("请输入有效的问题或命令。")
            return
        
        # 转换为小写进行命令匹配
        lower_query = query.lower().strip()
        
        # 检查退出命令
        if lower_query in self.exit_commands:
            self.display_goodbye()
            return True  # 表示需要退出
        
        # 检查帮助命令
        if lower_query in self.help_commands:
            self.display_help()
            return False
        
        # 处理实际问题
        self.handle_question(query)
        return False
    
    def handle_question(self, question: str):
        """
        处理用户问题，检索相关视频
        :param question: 用户问题
        """
        print(f"\n正在为您搜索相关视频...")
        start_time = time.time()
        
        try:
            # 检索相关视频
            results = self.retriever.retrieve_relevant_videos(question, top_k=3)
            
            # 计算搜索时间
            search_time = time.time() - start_time
            
            # 显示结果
            if results:
                formatted_results = self.retriever.format_search_results(results)
                self.display_results(formatted_results, search_time)
            else:
                self.display_no_results()
                
        except Exception as e:
            print(f"\n搜索过程中出现错误: {str(e)}")
            print("请稍后重试或尝试其他问题。")
    
    def display_results(self, results: list, search_time: float):
        """
        显示搜索结果
        :param results: 搜索结果列表
        :param search_time: 搜索耗时（秒）
        """
        print(f"\n搜索完成！耗时: {search_time:.2f} 秒")
        print(f"找到 {len(results)} 个相关视频：\n")
        
        for i, result in enumerate(results):
            print(f"【推荐视频 {i+1}】")
            print(f"📺 视频名称: {result['video_name']}")
            print(f"🔗 视频链接: {result['video_url']}")
            print(f"⭐ 相关度: {result['relevance_score']:.2%}")
            print("-" * 60)
    
    def display_no_results(self):
        """
        显示无结果信息
        """
        print("\n抱歉，未能找到与您的问题相关的视频。")
        print("建议您：")
        print("1. 尝试使用更具体的关键词")
        print("2. 检查拼写是否正确")
        print("3. 使用不同的表达方式")
    
    def display_goodbye(self):
        """
        显示告别信息
        """
        print("\n感谢使用视频问答系统！")
        print("祝您学习愉快！再见！")
    
    def run(self):
        """
        运行交互式问答系统
        """
        self.display_welcome()
        
        while True:
            try:
                print("\n请输入您的问题：")
                query = input("▶️ ")
                
                # 处理查询
                should_exit = self.process_query(query)
                if should_exit:
                    break
                    
            except KeyboardInterrupt:
                print("\n\n程序被用户中断。")
                self.display_goodbye()
                break
            except Exception as e:
                print(f"\n程序出现错误: {str(e)}")
                print("请重试或输入'帮助'查看使用说明。")

# 启动交互式问答系统
if __name__ == "__main__":
    print("正在初始化视频问答系统...")
    system = VideoQASystem()
    system.run()