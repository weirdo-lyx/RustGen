"""
应用配置中心：集中管理所有环境配置与参数常量
核心作用：
- 从.env文件加载环境变量（兼容默认值）
- 统一存储数据库、服务器、AI接口、日志等配置
- 提供类型转换与默认值保障，确保配置可用性
涉及Python特性：环境变量处理、类属性集中管理、类型转换、配置解耦
"""

# 导入操作系统接口：用于读取环境变量
import os
# 导入日志模块：用于配置日志级别常量
import logging
from env_loader import load_project_env

load_project_env()


class Config:
    """配置类：所有应用配置的统一载体，通过类属性暴露配置值"""



    # -------------------------- 数据库配置（异步连接） --------------------------
    # 从环境变量获取数据库用户名，默认值为'postgres'
    # 对应.env中的DB_USER配置项
    DB_USER = os.getenv('DB_USER', 'postgres')
    # 从环境变量获取数据库密码
    # 对应.env中的DB_PASSWORD配置项（敏感信息，通过.env管理）
    DB_PASSWORD = os.getenv('DB_PASSWORD')
    # 从环境变量获取数据库主机地址，默认值为本地'127.0.0.1'
    # 对应.env中的DB_HOST配置项
    DB_HOST = os.getenv('DB_HOST', '127.0.0.1')
    # 从环境变量获取数据库端口，默认值为PostgreSQL默认端口'5432'
    # 对应.env中的DB_PORT配置项
    DB_PORT = os.getenv('DB_PORT', '5432')
    # 从环境变量获取数据库名称，默认值为'postgres'
    # 对应.env中的DB_NAME配置项
    DB_NAME = os.getenv('DB_NAME', 'postgres')

    # 异步数据库连接URI：拼接上述参数，使用asyncpg驱动（PostgreSQL异步驱动）
    # 格式：postgresql+asyncpg://用户名:密码@主机:端口/数据库名
    # 作用：供SQLAlchemy异步引擎使用，建立与数据库的异步连接
    SQLALCHEMY_DATABASE_URI = f"postgresql+asyncpg://{DB_USER}:{DB_PASSWORD}@{DB_HOST}:{DB_PORT}/{DB_NAME}"
    # 禁用SQLAlchemy的修改跟踪功能（异步模式下无需此功能，减少性能损耗）
    SQLALCHEMY_TRACK_MODIFICATIONS = False




    # -------------------------- 数据库连接池配置 --------------------------
    # 连接池默认大小：5个持久连接
    DB_POOL_SIZE = 5
    # 连接池溢出上限：允许临时创建5个额外连接（超过池大小的最大连接数）
    DB_MAX_OVERFLOW = 5
    # 连接回收时间：1800秒（5分钟），避免连接长时间闲置被数据库主动关闭
    DB_POOL_RECYCLE = 1800
    # 是否打印SQL语句：False表示不打印（生产环境禁用，避免日志冗余）
    DB_ECHO = False




    # -------------------------- 服务器配置 --------------------------
    # 服务器监听端口：从环境变量获取，默认9999（转为整数类型，因为os.getenv返回字符串）
    # 对应.env中的PORT配置项
    PORT = int(os.getenv('PORT', 9999))
    # 调试模式开关：从环境变量获取，默认False（转为布尔值，环境变量读取为字符串，需处理大小写）
    # 对应.env中的DEBUG配置项（开发环境可设为True，生产环境必须为False）
    DEBUG = os.getenv('DEBUG', 'False').lower() == 'true'




    # -------------------------- Spark 配置 --------------------------
    SPARK_API_KEY = os.getenv('SPARK_API_KEY')
    SPARK_BASE_URL = os.getenv('SPARK_BASE_URL', 'https://spark-api-open.xf-yun.com/v1')
    SPARK_MODEL = os.getenv('SPARK_MODEL', 'lite')
    SPARK_MODEL_DISPLAY = os.getenv('SPARK_MODEL_DISPLAY', 'Spark Lite')







    # -------------------------- 日志配置 --------------------------
    # 日志级别：默认INFO（INFO及以上级别日志会被记录）
    LOG_LEVEL = logging.INFO
    # 应用日志文件路径
    APP_LOG_FILE = 'logs/app.log'
    # 请求日志文件路径
    REQUEST_LOG_FILE = 'logs/memory_agent.log'
    # 单个日志文件最大大小：5MB（1024*1024*5字节）
    LOG_MAX_BYTES = 1024 * 1024 * 5
    # 日志文件备份数量：最多保留10个历史日志文件（超过后自动删除最旧的）
    LOG_BACKUP_COUNT = 10
