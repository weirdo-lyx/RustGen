#!/usr/bin/env python3
"""
数据库初始化脚本：创建所有数据表
"""

import asyncio
import sys
import os

# 获取当前文件所在目录的父目录，即 rust_agent_master\memory_mentor
memory_mentor_path = os.path.dirname(os.path.abspath(__file__))

# 获取 rust_agent_master 目录路径
rust_agent_master_path = os.path.dirname(memory_mentor_path)

# 将 rust_agent_master 目录添加到 Python 路径
sys.path.append(rust_agent_master_path)

# 将 memory_mentor 目录添加到 Python 路径，确保能正确导入app模块
sys.path.insert(0, memory_mentor_path)

# 直接导入app模块（此时Python路径已包含memory_mentor目录）
import app
from app import create_app, Base
from sqlalchemy.ext.asyncio import create_async_engine
from app.utils.global_loop_manager import set_global_loop, get_global_loop

async def init_database():
    """初始化数据库：创建所有表"""
    # 初始化全局事件循环
    loop = asyncio.new_event_loop()
    asyncio.set_event_loop(loop)
    set_global_loop(loop)
    
    flask_app = create_app()
    if not flask_app:
        print("❌ 应用创建失败")
        return False
    
    try:
        # 获取数据库连接URI
        db_uri = flask_app.config['SQLALCHEMY_DATABASE_URI']
        print(f"🔗 连接数据库: {db_uri}")
        
        # 创建异步引擎
        engine = create_async_engine(db_uri)
        
        # 直接导入模型
        from app.models.key_models import User
        
        # 创建所有表
        print("📋 创建数据表...")
        async with engine.begin() as conn:
            await conn.run_sync(Base.metadata.create_all)
        
        print("✅ 数据库表创建成功")
        return True
        
    except Exception as e:
        print(f"❌ 数据库初始化失败: {str(e)}")
        return False
    
    finally:
        # 关闭引擎
        if 'engine' in locals():
            await engine.dispose()

if __name__ == "__main__":
    print("开始初始化数据库...")
    success = asyncio.run(init_database())
    if success:
        print("🎉 数据库初始化完成")
    else:
        print("❌ 数据库初始化失败")
        sys.exit(1)