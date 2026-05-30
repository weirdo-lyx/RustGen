# 视频数据库管理模块
# 用于创建和初始化视频数据库，提供数据访问接口

import psycopg2
import psycopg2.extras
from typing import List, Dict, Optional
import os
import sys
import json

from env_loader import load_project_env

# 添加当前目录到Python路径，确保能找到项目模块
sys.path.append(os.path.dirname(os.path.abspath(__file__)))

loaded_env = load_project_env()
if loaded_env:
    print(f"已加载环境变量文件: {loaded_env}")

class VideoDatabase:
    def __init__(self, db_config: Optional[Dict] = None):
        """
        初始化PostgreSQL视频数据库连接
        :param db_config: 数据库连接配置字典
        """
        # 从环境变量获取数据库配置，与db_config.py保持一致
        if db_config is None:
            self.db_config = {
                'host': os.getenv('DB_HOST', '127.0.0.1'),
                'port': os.getenv('DB_PORT', '5432'),
                'database': os.getenv('DB_NAME', 'postgres'),
                'user': os.getenv('DB_USER', 'postgres'),
                'password': os.getenv('DB_PASSWORD', 'postgres')
            }
        else:
            self.db_config = db_config

        self.conn = None
        self.cursor = None
        self.connect()
        self.create_table_if_not_exists()

    def connect(self):
        """
        连接到PostgreSQL数据库（添加编码容错）
        """
        try:
            config = self.db_config.copy()
            # 连接参数本身已经是 Python 字符串，避免再次转码导致配置被破坏。
            for key in ['host', 'port', 'user', 'password', 'database']:
                if key in config and config[key] is not None:
                    config[key] = str(config[key])

            config['options'] = '-c client_encoding=utf8'

            self.conn = psycopg2.connect(**config)
            self.conn.autocommit = True
            self.cursor = self.conn.cursor(cursor_factory=psycopg2.extras.DictCursor)
            print(f"成功连接到PostgreSQL数据库: {self.db_config['database']}")
        except UnicodeDecodeError as e:
            # 终极兜底：使用纯ASCII配置再次尝试连接。
            print(f"⚠️ 配置编码错误: {e}，使用应急配置连接...")
            emergency_config = {
                'host': '127.0.0.1',
                'port': '5432',
                'database': 'postgres',
                'user': 'postgres',
                'password': os.getenv('DB_PASSWORD', '12345678'),
                'options': '-c client_encoding=utf8'
            }
            self.conn = psycopg2.connect(**emergency_config)
            self.conn.autocommit = True
            self.cursor = self.conn.cursor(cursor_factory=psycopg2.extras.DictCursor)
            print(f"✅ 应急配置连接成功: postgres")
        except Exception as e:
            print(f"数据库连接失败: {str(e)}")
            raise

    def disconnect(self):
        """
        断开数据库连接
        """
        if self.cursor:
            self.cursor.close()
        if self.conn:
            self.conn.close()
        print("数据库连接已断开")

    def create_table_if_not_exists(self):
        """
        创建视频表（如果不存在）
        """
        try:
            # 创建新的架构video_archive
            create_schema_query = """
            CREATE SCHEMA IF NOT EXISTS video_archive;
            """
            self.cursor.execute(create_schema_query)
            print("创建架构 video_archive 完成")

            # 在新架构下创建视频表
            create_table_query = """
            CREATE TABLE IF NOT EXISTS video_archive.videos (
                id VARCHAR(50) PRIMARY KEY,
                name VARCHAR(255) NOT NULL,
                keywords TEXT[],
                url VARCHAR(255) NOT NULL
            );
            """
            self.cursor.execute(create_table_query)
            print("视频表检查/创建完成")

            # 检查是否需要初始化数据
            self.cursor.execute("SELECT COUNT(*) FROM video_archive.videos")
            count = self.cursor.fetchone()[0]
            if count == 0:
                self.initialize_database()
        except Exception as e:
            print(f"创建表失败: {str(e)}")
            raise

    def initialize_database(self):
        """
        初始化数据库，从converted_rust_videos.json文件加载Rust相关视频数据
        """
        print("开始初始化 video_archive 架构下的视频数据...")
        # 从converted_rust_videos.json文件加载视频数据
        json_file_path = os.path.join(os.path.dirname(os.path.abspath(__file__)), 'converted_rust_videos.json')
        try:
            with open(json_file_path, 'r', encoding='utf-8') as f:
                sample_videos = json.load(f)
            print(f"成功从 {json_file_path} 加载了 {len(sample_videos)} 个视频数据")
        except FileNotFoundError:
            print(f"错误：找不到文件 {json_file_path}")
            raise
        except json.JSONDecodeError as e:
            print(f"错误：解析JSON文件失败 - {str(e)}")
            raise
        except Exception as e:
            print(f"错误：加载视频数据失败 - {str(e)}")
            raise

        try:
            # 插入示例数据
            for video in sample_videos:
                insert_query = """
                INSERT INTO video_archive.videos (id, name, keywords, url)
                VALUES (%s, %s, %s, %s)
                ON CONFLICT (id) DO NOTHING
                """
                self.cursor.execute(insert_query, (
                    video["id"],
                    video["name"],
                    video["keywords"],
                    video["url"]
                ))
            print(f"数据库初始化完成，添加了 {len(sample_videos)} 个示例视频")
        except Exception as e:
            print(f"初始化数据库失败: {str(e)}")
            raise

    # PostgreSQL不需要save_database方法，数据库操作是实时的
    # 保留此方法以保持API兼容性，但它将直接返回
    def save_database(self):
        """
        保持API兼容性，PostgreSQL不需要显式保存
        """
        print("PostgreSQL数据库操作是实时的，无需显式保存")
        return True

    def add_video(self, name: str, keywords: List[str], url: str) -> str:
        """
        添加新视频到数据库
        :param name: 视频名称
        :param keywords: 视频关键词列表
        :param url: 视频链接
        :return: 新视频的ID
        """
        try:
            # 生成新的视频ID
            self.cursor.execute("SELECT COALESCE(MAX(CAST(id AS INTEGER)), 1000) FROM video_archive.videos")
            max_id = self.cursor.fetchone()[0]
            new_id = str(max_id + 1)

            # 插入新视频
            insert_query = """
            INSERT INTO video_archive.videos (id, name, keywords, url)
            VALUES (%s, %s, %s, %s)
            RETURNING *
            """
            self.cursor.execute(insert_query, (new_id, name, keywords, url))
            new_video = dict(self.cursor.fetchone())

            print(f"成功添加视频: {name} (ID: {new_id})")
            return new_id
        except Exception as e:
            print(f"添加视频失败: {str(e)}")
            raise

    def get_all_videos(self) -> List[Dict]:
        """
        获取所有视频记录
        :return: 视频记录列表
        """
        try:
            self.cursor.execute("SELECT * FROM video_archive.videos")
            videos = [dict(row) for row in self.cursor.fetchall()]
            return videos
        except Exception as e:
            print(f"获取视频列表失败: {str(e)}")
            raise

    def get_video_by_id(self, video_id: str) -> Optional[Dict]:
        """
        根据ID获取视频记录
        :param video_id: 视频ID
        :return: 视频记录，如果不存在返回None
        """
        try:
            self.cursor.execute("SELECT * FROM video_archive.videos WHERE id = %s", (video_id,))
            result = self.cursor.fetchone()
            return dict(result) if result else None
        except Exception as e:
            print(f"获取视频失败: {str(e)}")
            raise

    def update_video(self, video_id: str, name: Optional[str] = None,
                    keywords: Optional[List[str]] = None,
                    url: Optional[str] = None) -> bool:
        """
        更新视频信息
        :param video_id: 视频ID
        :param name: 新的视频名称（可选）
        :param keywords: 新的关键词列表（可选）
        :param url: 新的视频链接（可选）
        :return: 是否更新成功
        """
        try:
            # 检查视频是否存在
            if not self.get_video_by_id(video_id):
                print(f"未找到视频ID: {video_id}")
                return None

            # 构建更新查询
            update_fields = []
            update_values = []

            if name is not None:
                update_fields.append("name = %s")
                update_values.append(name)
            if keywords is not None:
                update_fields.append("keywords = %s")
                update_values.append(keywords)
            if url is not None:
                update_fields.append("url = %s")
                update_values.append(url)

            if update_fields:
                update_query = f"""
                UPDATE video_archive.videos
                SET {', '.join(update_fields)}
                WHERE id = %s
                RETURNING *
                """
                update_values.append(video_id)

                self.cursor.execute(update_query, update_values)
                updated_video = dict(self.cursor.fetchone())
                print(f"成功更新视频: {video_id}")
                return True
            else:
                print("未提供更新字段")
                return False

        except Exception as e:
            print(f"更新视频失败: {str(e)}")
            raise

    def delete_video(self, video_id: str) -> bool:
        """
        删除视频记录
        :param video_id: 视频ID
        :return: 是否删除成功
        """
        try:
            # 检查视频是否存在
            if not self.get_video_by_id(video_id):
                print(f"未找到视频ID: {video_id}")
                return False

            # 执行删除
            self.cursor.execute("DELETE FROM video_archive.videos WHERE id = %s", (video_id,))
            print(f"成功删除视频: {video_id}")
            return True
        except Exception as e:
            print(f"删除视频失败: {str(e)}")
            raise

# 测试代码
if __name__ == "__main__":
    print("===== 测试PostgreSQL视频数据库功能 =====")

    # 询问用户是否需要重置数据库
    reset_db = input("是否重置数据库并重新初始化数据？(y/n): ").lower() == 'y'

    # 初始化数据库
    try:
        db = VideoDatabase()
        print("✅ 数据库连接成功")

        # 如果用户选择重置数据库
        if reset_db:
            try:
                # 删除video_archive架构下的所有数据
                db.cursor.execute("DELETE FROM video_archive.videos")
                print("✅ 已清除现有数据")
                # 重新初始化数据
                db.initialize_database()
                print("✅ 数据库已重置并重新初始化")
            except Exception as e:
                print(f"❌ 重置数据库失败: {str(e)}")
    except Exception as e:
        print(f"❌ 数据库初始化失败: {str(e)}")
        db = None

    # 测试获取所有视频
    print("\n📋 测试获取所有视频:")
    if db:
        try:
            all_videos = db.get_all_videos()
            print(f"✅ 数据库中共有 {len(all_videos)} 个视频")

            for i, video in enumerate(all_videos):
                print(f"  {i+1}. {video['name']} (ID: {video['id']})")
                print(f"     关键词: {', '.join(video['keywords'])}")
                print(f"     URL: {video['url']}")
        except Exception as e:
            print(f"❌ 获取视频列表时出错: {str(e)}")

    # # 测试添加新视频
    # print("\n➕ 测试添加新视频:")
    # try:
    #     new_video_id = db.add_video(
    #         name="PostgreSQL测试视频",
    #         keywords=["数据库", "PostgreSQL", "测试"],
    #         url="https://example.com/postgresql-test"
    #     )
    #     print(f"✅ 成功添加新视频，ID: {new_video_id}")
    # except Exception as e:
    #     print(f"❌ 添加视频时出错: {str(e)}")
    #     new_video_id = None
    #
    # # 测试获取指定视频
    # print("\n🔍 测试获取指定视频:")
    # if new_video_id:
    #     try:
    #         video = db.get_video_by_id(new_video_id)
    #         if video:
    #             print(f"✅ 成功获取视频: {video['name']}")
    #         else:
    #             print(f"❌ 未找到视频ID: {new_video_id}")
    #     except Exception as e:
    #         print(f"❌ 获取视频时出错: {str(e)}")
    #
    # # 测试更新视频
    # print("\n🔄 测试更新视频:")
    # if new_video_id:
    #     try:
    #         success = db.update_video(
    #             video_id=new_video_id,
    #             name="PostgreSQL测试视频-已更新",
    #             keywords=["数据库", "PostgreSQL", "测试", "已更新"],
    #             url="https://example.com/postgresql-test-updated"
    #         )
    #         print(f"✅ 视频更新 {'成功' if success else '失败'}")
    #     except Exception as e:
    #         print(f"❌ 更新视频时出错: {str(e)}")
    #         success = False
    #
    # # 再次获取更新后的视频
    # if new_video_id:
    #     try:
    #         updated_video = db.get_video_by_id(new_video_id)
    #         if updated_video:
    #             print(f"   更新后的视频名称: {updated_video['name']}")
    #         else:
    #             print("   无法获取更新后的视频")
    #     except Exception as e:
    #         print(f"❌ 获取更新后视频时出错: {str(e)}")
    #
    # # 测试删除视频
    # print("\n🗑️  测试删除视频:")
    # if new_video_id:
    #     try:
    #         delete_success = db.delete_video(new_video_id)
    #         print(f"✅ 视频删除 {'成功' if delete_success else '失败'}")
    #     except Exception as e:
    #         print(f"❌ 删除视频时出错: {str(e)}")
    #         delete_success = False
    #
    # # 验证删除结果
    # if new_video_id:
    #     try:
    #         deleted_video = db.get_video_by_id(new_video_id)
    #         print(f"   验证删除结果: {'已删除' if not deleted_video else '删除失败'}")
    #     except Exception as e:
    #         print(f"❌ 验证删除结果时出错: {str(e)}")

    # 断开数据库连接
    if db:
        try:
            db.disconnect()
            print("\n✅ 数据库连接已关闭")
        except Exception as e:
            print(f"\n❌ 关闭数据库连接时出错: {str(e)}")

    print("\n===== PostgreSQL视频数据库功能测试完成 =====")
