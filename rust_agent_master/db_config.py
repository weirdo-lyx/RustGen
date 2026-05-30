import os
import psycopg2
from psycopg2 import pool
import hashlib
from typing import Optional, Dict, Any

from env_loader import load_project_env

loaded_env = load_project_env()
if loaded_env:
    print(f"已加载环境变量文件: {loaded_env}")

# PostgreSQL数据库配置
# 使用与.env文件一致的环境变量名称
PG_HOST = os.getenv('DB_HOST', '127.0.0.1')
PG_PORT = os.getenv('DB_PORT', '5432')
PG_DATABASE = os.getenv('DB_NAME', 'postgres')
PG_USER = os.getenv('DB_USER', 'postgres')
PG_PASSWORD = os.getenv('DB_PASSWORD', '12345678')

# 连接池配置
MIN_CONN = 1
MAX_CONN = 5

# 全局连接池
connection_pool = None

def init_connection_pool():
    """初始化PostgreSQL连接池"""
    global connection_pool
    try:
        connection_pool = psycopg2.pool.ThreadedConnectionPool(
            minconn=MIN_CONN,
            maxconn=MAX_CONN,
            host=PG_HOST,
            port=PG_PORT,
            database=PG_DATABASE,
            user=PG_USER,
            password=PG_PASSWORD
        )
        print("PostgreSQL连接池初始化成功")
        return True
    except Exception as e:
        print(f"PostgreSQL连接池初始化失败: {str(e)}")
        return False

def get_connection():
    """从连接池获取数据库连接"""
    global connection_pool
    if not connection_pool:
        if not init_connection_pool():
            print("连接池初始化失败，无法获取数据库连接")
            return None

    if connection_pool:
        try:
            return connection_pool.getconn()
        except Exception as e:
            print(f"获取数据库连接失败: {str(e)}")
            return None

    print("连接池未初始化")
    return None

def release_connection(conn):
    """释放连接回连接池"""
    global connection_pool
    if connection_pool and conn:
        try:
            connection_pool.putconn(conn)
        except Exception as e:
            print(f"释放连接失败: {str(e)}")

def close_all_connections():
    """关闭所有连接"""
    global connection_pool
    if connection_pool:
        try:
            connection_pool.closeall()
            print("所有数据库连接已关闭")
        except Exception as e:
            print(f"关闭连接失败: {str(e)}")
        finally:
            connection_pool = None

def hash_password(password: str) -> str:
    """密码哈希处理"""
    return hashlib.sha256(password.encode()).hexdigest()

def validate_phone_number(phone: str) -> bool:
    """验证phone格式 - 放宽验证规则，允许任何合理的字符串"""
    # 只检查基本长度限制，不限制格式
    return len(phone) >= 1 and len(phone) <= 50

def execute_query(query: str, params: tuple = None, fetch: bool = False) -> Any:
    """执行SQL查询"""
    conn = get_connection()
    if not conn:
        return None
    
    try:
        cursor = conn.cursor()
        cursor.execute(query, params or ())
        
        if fetch:
            result = cursor.fetchall()
            cursor.close()
            return result
        else:
            conn.commit()
            cursor.close()
            return True
    except Exception as e:
        conn.rollback()
        print(f"执行查询失败: {str(e)}")
        return None
    finally:
        release_connection(conn)
