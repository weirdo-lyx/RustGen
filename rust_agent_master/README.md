# 知识解释智能体系统

一个基于多智能体架构的Rust编程知识解释系统，支持智能问答、多轮对话、个性化讲解和多模态内容渲染。

## 🏗️ 系统架构

### 核心模块

| 模块编号 | 模块名称 | 主要功能 |
|---------|---------|---------|
| M1 | 问题分类模块 | 识别问题意图类型（定义/用法/错误调试/比较/FAQ） |
| M2 | 语义检索模块 | 向量化检索，返回最相关的知识片段 |
| M3 | 回答生成模块 | 调用大模型生成结构化、多模态讲解内容 |
| M4 | 多模态渲染模块 | 将Markdown内容渲染为交互式网页 |
| M5 | 上下文管理模块 | 管理对话session，支持多轮追问 |

### 技术栈

- **后端**: Python 3.8+
- **大模型**: 
  - OpenAI GPT-3.5-turbo (主要模型)
  - DeepSeek Chat (备用模型)
  - 本地备用方案 (API不可用时)
- **知识库**: JSON格式结构化数据
- **渲染**: Markdown + Mermaid + Prism.js
- **存储**: 本地文件存储（可扩展为Redis/数据库）

## 🚀 快速开始

### 1. 环境准备

```bash
# 克隆项目
git clone <repository-url>
cd 知识解释智能体实现

# 安装依赖
pip install -r requirements.txt
```

### 2. 配置API密钥

系统支持多模型架构，包括：
- **OpenAI GPT-3.5-turbo** (主要模型)
- **DeepSeek Chat** (备用模型)
- **本地备用方案** (当API不可用时)

API密钥配置在 `config.py` 文件中：
```python
OPENAI_API_KEY = "your-openai-api-key"
DEEPSEEK_API_KEY = "your-deepseek-api-key"
```

#### 多模型故障转移机制
1. 优先使用OpenAI GPT-3.5-turbo
2. 如果OpenAI不可用，自动切换到DeepSeek
3. 如果两个API都不可用，使用本地备用方案
4. 实时监控模型状态和错误次数

### 3. 运行系统

#### 方式一：Web界面（推荐）
```bash
# 启动带登录功能的Web应用
python start_with_auth.py

# 或启动基础Web应用
python start_web.py

# 或直接运行
python app.py
```

**带登录功能的版本：**
- 登录页面：http://localhost:5000/login
- 主页面：http://localhost:5000/dashboard
- 默认用户：admin/123456, student/123456, teacher/123456

**基础版本：**
- 直接访问：http://localhost:5000

#### 方式二：命令行界面
```bash
# 启动交互式问答
python main.py

# 运行完整测试
python test_system.py

# 测试多模型系统
python test_multi_model.py
```

## 📖 使用示例

### Web界面使用

1. **启动Web应用**
```bash
python start_web.py
```

2. **访问界面**
打开浏览器访问：http://localhost:5000

3. **开始对话**
- 输入用户ID
- 在聊天框中输入Rust相关问题
- 查看智能体的回答和问题分类

### 命令行界面

```bash
$ python main.py
=== 知识解释智能体系统 ===
支持的问题类型: definition, usage, error_debug, comparison, faq
输入 'exit' 退出

用户ID: user_001
问题: 生命周期是什么？
```

### 支持的问题类型

1. **定义类** (`definition`): "生命周期是什么？"
2. **用法类** (`usage`): "如何使用迭代器？"
3. **错误调试类** (`error_debug`): "这个编译错误怎么解决？"
4. **对比类** (`comparison`): "Rust和C++有什么区别？"
5. **FAQ类** (`faq`): "Rust适合什么项目？"

## 🔧 核心功能

### 1. 智能问题分类 (M1)

- 基于GPT-3.5的问题意图识别
- 支持5种问题类型分类
- 置信度评估
- 备用规则分类机制

### 2. 语义知识检索 (M2)

- 关键词匹配 + 类型过滤
- 相似度评分排序
- 支持Top-K检索
- 可扩展为向量检索

### 3. 结构化回答生成 (M3)

- 基于问题类型的模板化生成
- 支持Markdown格式输出
- 代码高亮和Mermaid图表
- 上下文感知回答

### 4. 多模态内容渲染 (M4)

- Markdown转HTML
- 代码语法高亮
- Mermaid图表渲染
- 响应式设计

### 5. 上下文管理 (M5)

- 多轮对话支持
- 会话状态跟踪
- 学习进度评估
- 主题提取

## 📁 项目结构

```
知识解释智能体实现/
├── main.py                    # 主入口，整合所有模块
├── question_classifier.py     # M1: 问题分类模块
├── semantic_retriever.py      # M2: 语义检索模块
├── answer_generator.py        # M3: 回答生成模块
├── multimodal_renderer.py     # M4: 多模态渲染模块
├── context_manager.py         # M5: 上下文管理模块
├── config.py                  # 配置文件（API密钥等）
├── model_status.py            # 模型状态监控模块
├── app.py                    # Flask Web应用
├── start_web.py              # Web应用启动脚本
├── start_with_auth.py        # 带登录功能的启动脚本
├── test_system.py            # 系统测试脚本
├── test_multi_model.py       # 多模型系统测试脚本
├── requirements.txt          # 依赖包列表
├── README.md                # 项目说明文档
├── templates/               # HTML模板
│   ├── index.html          # 主页面模板
│   └── login.html          # 登录页面模板
├── static/                 # 静态资源
│   ├── css/
│   │   ├── style.css       # 主页面样式
│   │   └── auth.css        # 登录页面样式
│   └── js/
│       ├── app.js          # 主页面JavaScript
│       └── auth.js         # 登录页面JavaScript
└── rust_knowledge_base/     # Rust知识库
    └── rust_docs_sample.json
```

## 🔄 API接口

### 系统状态接口
```bash
GET /api/status
```
返回系统状态和模型状态信息：
```json
{
  "status": "success",
  "message": "系统运行正常",
  "version": "1.0.0",
  "model_status": {
    "current_model": "openai",
    "available_models": ["openai", "deepseek", "fallback"],
    "status": {
      "openai": {
        "available": true,
        "error_count": 0,
        "model": "gpt-3.5-turbo"
      },
      "deepseek": {
        "available": true,
        "error_count": 0,
        "model": "deepseek-chat"
      },
      "fallback": {
        "available": true,
        "error_count": 0,
        "model": "local-fallback"
      }
    }
  }
}
```

### 主要接口

```python
class KnowledgeExplanationAgent:
    def process_question(self, user_id: str, question: str, session_id: str = None) -> Dict:
        """
        处理用户问题的完整流程
        
        Args:
            user_id: 用户ID
            question: 用户问题
            session_id: 会话ID（可选）
            
        Returns:
            Dict: {
                "status": "success|error",
                "classification": {...},
                "answer_markdown": "...",
                "rendered_html": "...",
                "context_length": 3
            }
        """
```

### 模块接口

```python
# 问题分类
classifier = QuestionClassifier()
result = classifier.classify("生命周期是什么？")

# 语义检索
retriever = SemanticRetriever()
docs = retriever.retrieve("生命周期", "definition")

# 回答生成
generator = AnswerGenerator()
answer = generator.generate(question, classification, docs, context)

# 多模态渲染
renderer = MultimodalRenderer()
html = renderer.render(markdown_content)

# 上下文管理
manager = ContextManager()
context = manager.get_context(session_id)
```

## 🛠️ 扩展指南

### 1. 扩展知识库

在 `rust_knowledge_base/rust_docs_sample.json` 中添加新的知识条目：

```json
{
  "id": "k006",
  "topic": "错误处理",
  "content": "Rust的错误处理机制...",
  "tags": ["错误处理", "Result", "Option"],
  "category": "usage",
  "code": "fn divide(a: i32, b: i32) -> Result<i32, String> {\n    if b == 0 {\n        Err(\"除数不能为零\".to_string())\n    } else {\n        Ok(a / b)\n    }\n}"
}
```

### 2. 集成向量检索

替换 `semantic_retriever.py` 中的检索逻辑：

```python
# 使用FAISS进行向量检索
import faiss
import numpy as np

class VectorRetriever:
    def __init__(self):
        self.index = faiss.IndexFlatIP(768)  # 768维向量
        self.documents = []
    
    def retrieve(self, query_vector, top_k=3):
        # 向量相似度搜索
        scores, indices = self.index.search(query_vector, top_k)
        return [self.documents[i] for i in indices[0]]
```

### 3. 添加数据库支持

```python
# 使用SQLite存储会话数据
import sqlite3

class DatabaseContextManager:
    def __init__(self, db_path="sessions.db"):
        self.db_path = db_path
        self.init_database()
    
    def init_database(self):
        # 创建会话表
        pass
```

### 4. 集成Redis缓存

```python
import redis

class RedisContextManager:
    def __init__(self):
        self.redis_client = redis.Redis(host='localhost', port=6379, db=0)
    
    def get_context(self, session_id):
        # 从Redis获取上下文
        pass
```

## 🧪 测试

运行完整测试套件：

```bash
python test_system.py
```

测试覆盖：
- 问题分类准确性
- 语义检索效果
- 回答生成质量
- 上下文管理功能
- 多模态渲染效果

## 📊 性能优化

### 1. 缓存策略

- 问题分类结果缓存
- 知识检索结果缓存
- 生成的回答缓存

### 2. 并发处理

- 异步API调用
- 多线程知识检索
- 连接池管理

### 3. 内存优化

- 上下文长度限制
- 大模型响应流式处理
- 知识库分片加载

## 🤝 贡献指南

1. Fork 项目
2. 创建功能分支
3. 提交更改
4. 推送到分支
5. 创建 Pull Request

## 📄 许可证

MIT License

## 📞 联系方式

如有问题或建议，请提交 Issue 或联系开发团队。

---

**注意**: 请确保在使用前配置正确的OpenAI API密钥，并遵守相关使用条款。 