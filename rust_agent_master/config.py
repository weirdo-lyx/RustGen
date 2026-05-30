import os

from env_loader import load_project_env

load_project_env()

# Spark Lite 配置
SPARK_API_KEY = os.getenv('SPARK_API_KEY')
SPARK_BASE_URL = os.getenv(
    'SPARK_BASE_URL',
    'https://spark-api-open.xf-yun.com/v1'
)
SPARK_MODEL = os.getenv('SPARK_MODEL', 'lite')
SPARK_MODEL_DISPLAY = os.getenv('SPARK_MODEL_DISPLAY', 'Spark Lite')

# 兼容旧代码中的历史配置名，统一映射到 Spark Lite
OPENAI_API_KEY = SPARK_API_KEY
DEEPSEEK_API_KEY = SPARK_API_KEY
XINGHE_API_KEY = SPARK_API_KEY
GEMINI_API_KEY = SPARK_API_KEY
XINGHE_BASE_URL = SPARK_BASE_URL
OPENAI_MODEL = SPARK_MODEL
DEEPSEEK_MODEL = SPARK_MODEL
XINGHE_MODEL = SPARK_MODEL

# 应用配置
FLASK_SECRET_KEY = os.getenv('FLASK_SECRET_KEY')
DEBUG_MODE = os.getenv('APP_DEBUG', 'true').lower() == 'true'
APP_HOST = os.getenv('APP_HOST', '0.0.0.0')
APP_PORT = int(os.getenv('APP_PORT', '5000'))

# 默认用户配置
DEFAULT_USERS = {
    'admin': {'password': '123456', 'role': 'admin', 'name': '管理员'},
    'student': {'password': '123456', 'role': 'student', 'name': '学生'},
    'teacher': {'password': '123456', 'role': 'teacher', 'name': '教师'}
}

# 知识库配置
KNOWLEDGE_BASE_PATH = 'rust_knowledge_base/rust_docs_sample.json'

# 问题分类标签
QUESTION_LABELS = ["greeting", "definition", "usage", "error_debug", "comparison", "code", "faq"]
