from typing import Optional, Dict, Any, Tuple
import os

# 加载.env文件中的环境变量
try:
    from dotenv import load_dotenv
    # 加载.env文件，指定.env文件的路径
    env_path = os.path.join(os.path.dirname(os.path.abspath(__file__)), 'memory_mentor', '.env')
    load_dotenv(env_path)
except ImportError:
    pass
except Exception as e:
    print(f"加载环境变量文件失败: {str(e)}")

from db_config import init_connection_pool, execute_query, hash_password, validate_phone_number

class UserDB:
    """用户数据库操作类"""
    
    def __init__(self):
        # 初始化连接池
        init_connection_pool()
    
    def init_user_table(self):
        """初始化用户表"""
        create_schema_query = "CREATE SCHEMA IF NOT EXISTS rust_memory_agent;"
        create_table_query = """
        CREATE TABLE IF NOT EXISTS rust_memory_agent.users (
            phone VARCHAR(11) PRIMARY KEY,
            password_hash VARCHAR(255) NOT NULL,
            nickname VARCHAR(50) NOT NULL,
            created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
            last_login TIMESTAMP WITH TIME ZONE,
            is_active BOOLEAN DEFAULT TRUE
        );
        """
        
        # 创建索引
        create_index_query = """
        CREATE INDEX IF NOT EXISTS idx_users_phone ON rust_memory_agent.users(phone);
        """
        create_metrics_table_query = """
        CREATE TABLE IF NOT EXISTS rust_memory_agent.system_metrics (
            metric_key VARCHAR(50) PRIMARY KEY,
            metric_value BIGINT NOT NULL DEFAULT 0,
            updated_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP
        );
        """
        init_login_metric_query = """
        INSERT INTO rust_memory_agent.system_metrics (metric_key, metric_value, updated_at)
        VALUES ('login_total', 0, CURRENT_TIMESTAMP)
        ON CONFLICT (metric_key) DO NOTHING;
        """
        
        # 执行SQL
        if execute_query(create_schema_query):
            print("用户schema检查/创建成功")
        else:
            print("用户schema检查/创建失败")

        if execute_query(create_table_query):
            print("用户表创建成功")
        else:
            print("用户表创建失败")
            
        if execute_query(create_index_query):
            print("用户表索引创建成功")
        else:
            print("用户表索引创建失败")

        if execute_query(create_metrics_table_query):
            print("系统指标表创建成功")
        else:
            print("系统指标表创建失败")

        if execute_query(init_login_metric_query):
            print("登录人次指标初始化成功")
        else:
            print("登录人次指标初始化失败")
    
    def create_user(self, phone: str, password: str, name: str, role: str = 'student') -> Tuple[bool, str]:
        """创建新用户"""
        # 验证phone格式 - 放宽验证规则
        if not validate_phone_number(phone):
            return False, "用户名格式不正确"
        
        # 检查密码长度
        if len(password) < 6:
            return False, "密码长度不能少于6位"
        
        # 检查用户名是否已存在
        check_query = "SELECT phone FROM rust_memory_agent.users WHERE phone = %s"
        existing_user = execute_query(check_query, (phone,), fetch=True)
        
        if existing_user:
            return False, "用户名已被注册"
        
        # 创建用户
        insert_query = """
        INSERT INTO rust_memory_agent.users (phone, password_hash, nickname, created_at, is_active) 
        VALUES (%s, %s, %s, CURRENT_TIMESTAMP, TRUE)
        """
        
        hashed_password = hash_password(password)
        
        if execute_query(insert_query, (phone, hashed_password, name)):
            return True, "用户创建成功"
        else:
            return False, "用户创建失败"
    
    def authenticate_user(self, phone: str, password: str) -> Optional[Dict[str, Any]]:
        """验证用户身份"""
        # 验证phone格式 - 放宽验证规则
        if not validate_phone_number(phone):
            return None
        
        # 查询用户 - 通过phone字段查询
        query = "SELECT phone, password_hash, nickname, is_active FROM rust_memory_agent.users WHERE phone = %s"
        user_data = execute_query(query, (phone,), fetch=True)
        
        if user_data and len(user_data) > 0:
            user = user_data[0]
            stored_password = user[1]
            
            # 验证密码
            if stored_password == hash_password(password):
                return {
                    'phone': user[0],
                    'name': user[2],
                    'role': 'student',  # 默认角色
                    'is_active': user[3]
                }
        
        return None
    
    def get_user_by_phone(self, phone: str) -> Optional[Dict[str, Any]]:
        """根据phone获取用户信息"""
        query = "SELECT phone, nickname, created_at, last_login, is_active FROM rust_memory_agent.users WHERE phone = %s"
        user_data = execute_query(query, (phone,), fetch=True)
        
        if user_data and len(user_data) > 0:
            user = user_data[0]
            return {
                'phone': user[0],
                'name': user[1],
                'role': 'student',  # 默认角色
                'created_at': user[2],
                'last_login': user[3],
                'is_active': user[4]
            }
        
        return None
    
    def update_user(self, phone: str, name: str = None, role: str = None) -> Tuple[bool, str]:
        """更新用户信息"""
        # 检查用户是否存在
        if not self.get_user_by_phone(phone):
            return False, "用户不存在"
        
        # 构建更新语句
        update_fields = []
        params = []
        
        if name:
            update_fields.append("nickname = %s")
            params.append(name)
        
        if not update_fields:
            return False, "没有提供要更新的字段"
        
        params.append(phone)  # WHERE条件的参数
        
        update_query = f"""
        UPDATE rust_memory_agent.users 
        SET {', '.join(update_fields)}
        WHERE phone = %s
        """
        
        if execute_query(update_query, tuple(params)):
            return True, "用户信息更新成功"
        else:
            return False, "用户信息更新失败"
    
    def change_password(self, phone: str, old_password: str, new_password: str) -> Tuple[bool, str]:
        """修改用户密码"""
        # 验证旧密码
        user = self.authenticate_user(phone, old_password)
        if not user:
            return False, "原密码不正确"
        
        # 检查新密码长度
        if len(new_password) < 6:
            return False, "新密码长度不能少于6位"
        
        # 更新密码
        update_query = "UPDATE rust_memory_agent.users SET password_hash = %s WHERE phone = %s"
        hashed_new_password = hash_password(new_password)
        
        if execute_query(update_query, (hashed_new_password, phone)):
            return True, "密码修改成功"
        else:
            return False, "密码修改失败"
    
    def delete_user(self, phone: str) -> Tuple[bool, str]:
        """删除用户"""
        # 检查用户是否存在
        if not self.get_user_by_phone(phone):
            return False, "用户不存在"
        
        # 删除用户
        delete_query = "DELETE FROM rust_memory_agent.users WHERE phone = %s"
        
        if execute_query(delete_query, (phone,)):
            return True, "用户删除成功"
        else:
            return False, "用户删除失败"
    
    def get_all_users(self) -> list:
        """获取所有用户列表"""
        query = "SELECT phone, nickname, created_at, last_login FROM rust_memory_agent.users ORDER BY created_at DESC"
        users_data = execute_query(query, fetch=True)
        
        users = []
        if users_data:
            for user in users_data:
                users.append({
                    'phone': user[0],
                    'name': user[1],
                    'role': 'student',  # 默认角色
                    'created_at': user[2],
                    'last_login': user[3]
                })
        
        return users
    
    def get_users_by_role(self, role: str) -> list:
        """根据角色获取用户列表"""
        # 由于rust_memory_agent.users表没有role字段，这里返回所有用户
        query = "SELECT phone, nickname, created_at FROM rust_memory_agent.users ORDER BY created_at DESC"
        users_data = execute_query(query, fetch=True)
        
        users = []
        if users_data:
            for user in users_data:
                users.append({
                    'phone': user[0],
                    'name': user[1],
                    'created_at': user[2]
                })
        
        return users

    def increment_login_total(self) -> bool:
        """成功登录后累计登录人次，同一账号重复登录也计数。"""
        query = """
        INSERT INTO rust_memory_agent.system_metrics (metric_key, metric_value, updated_at)
        VALUES ('login_total', 1, CURRENT_TIMESTAMP)
        ON CONFLICT (metric_key) DO UPDATE
        SET metric_value = rust_memory_agent.system_metrics.metric_value + 1,
            updated_at = CURRENT_TIMESTAMP
        """
        return bool(execute_query(query))

    def get_login_total(self) -> int:
        """获取系统累计登录人次。"""
        query = """
        SELECT metric_value
        FROM rust_memory_agent.system_metrics
        WHERE metric_key = 'login_total'
        """
        result = execute_query(query, fetch=True)
        if result and result[0] and result[0][0] is not None:
            return int(result[0][0])
        return 0

# 全局用户数据库实例
user_db = None

def get_user_db():
    """获取用户数据库实例"""
    global user_db
    if user_db is None:
        user_db = UserDB()
        user_db.init_user_table()
    return user_db
