import os
import logging
# RotatingFileHandler：日志滚动处理器，支持按文件大小/时间拆分日志，避免单个日志文件过大
from logging.handlers import RotatingFileHandler
# Flask：Web框架核心，current_app：获取当前应用实例（上下文环境中）
from flask import Flask, current_app
# SQLAlchemy异步相关：AsyncSession（异步数据库会话）、create_async_engine（创建异步数据库引擎）
from sqlalchemy.ext.asyncio import AsyncSession, create_async_engine
# sessionmaker（创建会话工厂）、declarative_base（创建模型基类）
from sqlalchemy.orm import sessionmaker, declarative_base
# MetaData：数据库元数据，用于统一管理表结构、约束命名等
from sqlalchemy import MetaData
# aiohttp：异步HTTP客户端，用于发送异步网络请求（如调用AI接口）
import aiohttp


# 数据库约束命名规范：统一表的索引、唯一约束、外键等命名格式，提升可读性和维护性
# ix：索引（index），命名格式：ix_列名
# uq：唯一约束（unique），命名格式：uq_表名_列名
# ck：检查约束（check），命名格式：ck_表名_约束名
# fk：外键（foreign key），命名格式：fk_当前表名_当前列名_关联表名
# pk：主键（primary key），命名格式：pk_表名
convention = {
    "ix": "ix_%(column_0_label)s",
    "uq": "uq_%(table_name)s_%(column_0_name)s",
    "ck": "ck_%(table_name)s_%(constraint_name)s",
    "fk": "fk_%(table_name)s_%(column_0_name)s_%(referred_table_name)s",
    "pk": "pk_%(table_name)s"
}
# 初始化元数据，绑定命名规范（后续所有模型表的约束都会遵循该规范）
metadata = MetaData(naming_convention=convention)
# 创建数据库模型基类：所有业务模型（如用户表、记忆表）都需继承该类
Base = declarative_base(metadata=metadata)

# 全局请求日志器：专门用于记录请求相关日志（含Request ID，便于追踪单次请求链路）
request_logger = logging.getLogger('request_logger')


def create_app():
    """Flask应用工厂函数：集中初始化应用配置、日志、数据库、路由等核心组件，返回可运行的应用实例"""
    # 初始化Flask应用实例，__name__表示当前模块为应用入口
    app = Flask(__name__)

    # 全局关闭严格斜杠匹配：例如访问/api/xxx和/api/xxx/会被视为同一接口，避免因斜杠问题导致404
    app.url_map.strict_slashes = False

    try:
        # 加载应用配置：从 app.utils.config 模块的Config类中读取配置（如数据库地址、日志级别、端口等）
        # 这个是 Flask 框架定义的 config ，那看来真的挺方便的
        from rust_agent_master.memory_mentor.app.utils.config import Config
        app.config.from_object(Config)

        # 日志配置：初始化文件日志（按大小滚动）和控制台日志，确保日志可追溯、易调试
        # 检查logs目录是否存在，不存在则创建（避免日志写入时因目录不存在报错）
        if not os.path.exists('logs'):
            os.makedirs('logs')

        # 应用核心日志处理器：记录应用整体运行日志（如启动成功、数据库连接失败、业务逻辑异常等）
        app_file_handler = RotatingFileHandler(
            # 日志文件路径：优先从配置中读取APP_LOG_FILE，默认写入logs/app.log
            app.config.get('APP_LOG_FILE', 'logs/app.log'),
            # 单个日志文件最大大小：默认10MB（1024*1024*10），达到阈值后自动创建新文件滚动存储
            maxBytes=app.config.get('LOG_MAX_BYTES', 1024*1024*10),
            # 日志备份文件数量：默认保留5个历史日志文件，超过后自动删除最旧的文件
            backupCount=app.config.get('LOG_BACKUP_COUNT', 5),
            # 日志文件编码：使用utf-8避免中文日志乱码
            encoding='utf-8'
        )
        # 设置应用日志格式：包含时间、日志级别、日志内容、代码文件路径+行号（便于定位问题）
        app_file_handler.setFormatter(logging.Formatter(
            '%(asctime)s [%(levelname)s] %(message)s - %(pathname)s:%(lineno)d'
        ))
        # 设置日志级别：优先从配置读取LOG_LEVEL，默认INFO级别（记录INFO及以上级别日志：INFO/WARNING/ERROR/CRITICAL）
        app_file_handler.setLevel(app.config.get('LOG_LEVEL', logging.INFO))

        # 请求专属日志处理器：专门记录HTTP请求相关日志（如接口调用、请求参数、响应状态等）
        request_file_handler = RotatingFileHandler(
            # 日志文件路径：优先从配置中读取REQUEST_LOG_FILE，默认写入logs/app.log（可配置为单独文件如logs/request.log）
            app.config.get('REQUEST_LOG_FILE', 'logs/app.log'),
            # 单个日志文件最大大小：与应用日志保持一致，默认10MB
            maxBytes=app.config.get('LOG_MAX_BYTES', 1024*1024*10),
            # 日志备份文件数量：与应用日志保持一致，默认保留5个
            backupCount=app.config.get('LOG_BACKUP_COUNT', 5),
            # 日志编码：utf-8避免中文乱码
            encoding='utf-8'
        )
        # 设置请求日志格式：在应用日志基础上增加Request ID（便于关联单次请求的所有日志，追踪请求链路）
        request_file_handler.setFormatter(logging.Formatter(
            '%(asctime)s [%(levelname)s] [Request ID: %(request_id)s] %(message)s - %(pathname)s:%(lineno)d'
        ))
        # 设置请求日志级别：默认INFO级别，与应用日志保持一致
        request_file_handler.setLevel(app.config.get('LOG_LEVEL', logging.INFO))

        # 控制台日志处理器：将日志同时输出到控制台（开发环境调试用，实时查看日志）
        console_handler = logging.StreamHandler()
        # 设置控制台日志格式：简化格式（仅保留时间、级别、内容），避免输出过于冗长
        console_handler.setFormatter(logging.Formatter(
            '%(asctime)s [%(levelname)s] %(message)s'
        ))
        # 控制台日志级别：默认INFO级别
        console_handler.setLevel(app.config.get('LOG_LEVEL', logging.INFO))

        # 绑定日志处理器到应用日志器：应用日志会同时写入文件和控制台
        app.logger.addHandler(app_file_handler)
        app.logger.addHandler(console_handler)
        # 设置应用日志器的全局级别（需低于各处理器级别才会生效，此处统一用配置中的级别）
        app.logger.setLevel(app.config.get('LOG_LEVEL', logging.INFO))

        # 绑定处理器到请求日志器：请求日志同时写入文件和控制台
        global request_logger  # 声明使用全局的request_logger变量
        request_logger.addHandler(request_file_handler)
        request_logger.addHandler(console_handler)
        request_logger.setLevel(app.config.get('LOG_LEVEL', logging.INFO))
        # 将请求日志器挂载到app实例：便于在路由、工具函数中通过current_app.request_logger调用
        app.request_logger = request_logger

        # 数据库初始化：创建异步数据库引擎和会话工厂，绑定全局事件循环（避免多循环冲突）
        try:
            # 导入全局事件循环工具函数：获取应用统一的事件循环（确保异步操作线程安全）
            from rust_agent_master.memory_mentor.app.utils.global_loop_manager import get_global_loop
            current_loop = get_global_loop()  # 获取全局唯一的事件循环实例
            # 创建异步数据库引擎：负责与数据库建立连接池、执行SQL语句
            app.async_engine = create_async_engine(
                app.config['SQLALCHEMY_DATABASE_URI'],  # 数据库连接地址（从配置中读取）
                pool_size=3,  # 核心连接池大小：默认3个长期保持的数据库连接（减少连接创建开销）
                max_overflow=3,  # 最大溢出连接数：核心连接不够时，临时创建的最大连接数（用完后回收）
                pool_recycle=600,  # 连接回收时间：10分钟（600秒），避免长期闲置的连接被数据库断开
                pool_pre_ping=False,  # 禁用连接预检查：避免因循环冲突导致的ping操作失败
                pool_reset_on_return='rollback',  # 连接归还池时的操作：自动回滚未提交的事务（避免影响后续请求）
                echo=False,  # 关闭SQL语句打印：生产环境禁用（减少日志冗余，提高性能）
                connect_args={
                    "server_settings": {"search_path": "rust_memory_agent"},  # 数据库搜索路径：指定默认Schema（避免表名冲突）
                    "timeout": 30,  # 连接超时时间：30秒（避免因网络问题导致无限等待）
                    "statement_cache_size": 0,  # 禁用SQL语句缓存：避免缓存导致的参数绑定问题
                    "loop": current_loop  # 绑定全局事件循环：确保数据库异步操作与应用其他异步操作共用一个循环
                }
            )

            # 创建异步会话工厂：用于生成数据库会话（每个请求对应一个会话，隔离事务）
            app.async_session_factory = sessionmaker(
                bind=app.async_engine,  # 绑定数据库引擎（会话通过引擎执行SQL）
                class_=AsyncSession,  # 会话类型：异步会话（支持await语法）
                expire_on_commit=False,  # 提交后不失效模型实例：避免后续访问实例属性时报错
                autoflush=False,  # 禁用自动刷新：只有显式调用flush()才会同步数据到数据库（避免意外提交）
                autocommit=False  # 禁用自动提交：事务需手动调用commit()提交（确保数据一致性）
            )
            # 记录数据库初始化成功日志：输出循环ID（便于调试循环相关问题）
            app.logger.info(f'✅ 数据库引擎绑定全局循环成功（循环ID：{id(current_loop)}）')
        except Exception as e:
            # 捕获数据库初始化异常：记录错误详情（含堆栈信息），并向上抛出异常（终止应用启动）
            app.logger.error(f"❌ 数据库引擎初始化失败：{str(e)}", exc_info=True)
            raise

        # aiohttp客户端配置：采用请求级会话创建策略（不创建全局会话）
        # 原因：全局会话长期存在可能导致连接泄露，请求级创建会话可确保每个请求独立，用完即关
        app.logger.info('✅ AI接口客户端初始化完成（请求级创建会话）')

        # 注册路由蓝图：将不同业务模块的路由分类注册（解耦业务逻辑，便于维护）
        try:
            # 导入交互相关路由蓝图：处理与AI交互、记忆管理等核心业务接口
            from rust_agent_master.memory_mentor.app.routes.interaction import interaction_bp
            # 导入新的认证路由蓝图：处理用户注册、登录等接口
            from rust_agent_master.memory_mentor.app.routes.auth import auth
            # 导入为了教师端服务的路由蓝图
            from rust_agent_master.memory_mentor.app.routes.tea_stu_view import teacher_student_bp
            # 注册对应蓝图，接口前缀为 /api/stu-tea
            app.register_blueprint(teacher_student_bp, url_prefix='/api/tea-stu')
            # 注册交互蓝图：接口前缀为/api/interaction
            app.register_blueprint(interaction_bp, url_prefix='/api/interaction')
            # 注册认证蓝图：接口前缀为/api/auth
            app.register_blueprint(auth, url_prefix='/api/auth')
            app.logger.info('✅ 路由蓝图注册完成')
        except Exception as e:
            # 捕获路由注册异常：记录错误详情，终止应用启动
            app.logger.error(f"❌ 路由蓝图注册失败：{str(e)}", exc_info=True)
            raise


        # Flask after_request钩子：响应拦截器（所有HTTP请求返回响应前自动执行）
        # 作用：统一注入CORS跨域头，解决前端跨域请求限制问题
        ''' 这个解决跨域请求的方式还是带有一定的局限性 '''
        @app.after_request
        def inject_cors_headers(response):
            # Access-Control-Allow-Origin：允许跨域的域名（*表示允许所有域名，生产环境建议指定具体域名如https://xxx.com）
            response.headers['Access-Control-Allow-Origin'] = '*'
            # Access-Control-Allow-Methods：允许的HTTP请求方法（*表示所有方法，含GET/POST/OPTIONS等）
            response.headers['Access-Control-Allow-Methods'] = '*'
            # Access-Control-Allow-Headers：允许的请求头（显式指定Content-Type，支持JSON格式请求）
            response.headers['Access-Control-Allow-Headers'] = '*'
            return response  # 返回修改后的响应（带跨域头）

        # 注册全局错误处理器：统一捕获和处理应用中的异常（如404、500、自定义异常）
        try:
            # 导入错误处理器注册函数：集中管理各类异常的响应格式（如统一返回JSON格式错误信息）
            from rust_agent_master.memory_mentor.app.utils.request_log_and_error_handler import register_error_handlers
            register_error_handlers(app)  # 向应用注册错误处理逻辑
            app.logger.info('✅ 错误处理器注册完成')
        except Exception as e:
            # 捕获错误处理器注册异常：记录错误，终止应用启动
            app.logger.error(f"❌ 错误处理器注册失败：{str(e)}", exc_info=True)
            raise

        # Flask teardown_appcontext钩子：请求上下文销毁时执行（每个请求结束后自动调用）
        # 作用：清理当前请求的临时资源（如临时文件、局部变量、未关闭的轻量连接）
        @app.teardown_appcontext
        def teardown_request_resources(exception=None):
            app.logger.info('🔧 清理当前请求临时资源...')
            # 此处可添加具体清理逻辑：如删除请求临时文件、释放局部锁等
            app.logger.info('✅ 请求资源清理完成')

        # 全局资源清理函数：应用退出时执行（如关闭数据库引擎、释放全局连接）
        async def shutdown_global_resources():
            app.logger.info('🔧 开始清理全局资源...')
            # 关闭数据库引擎：释放连接池中的所有连接（避免数据库连接泄露）
            if hasattr(app, 'async_engine'):  # 检查应用实例是否已绑定数据库引擎
                try:
                    await app.async_engine.dispose()  # 异步关闭引擎（需await等待关闭完成）
                    app.logger.info('✅ 数据库引擎已关闭')
                except Exception as e:
                    # 捕获引擎关闭异常：记录错误但不中断退出流程
                    app.logger.error(f'❌ 关闭数据库引擎失败：{str(e)}', exc_info=True)
            app.logger.info('✅ 全局资源清理完成')

        # 将全局清理函数挂载到app实例：便于应用退出时（如Ctrl+C、服务停止）调用
        app.shutdown_global_resources = shutdown_global_resources

        # 应用初始化完成：记录启动成功日志
        app.logger.info('🎉 应用启动成功（全局循环绑定完成）')
        return app  # 返回初始化完成的应用实例

    except Exception as e:
        # 捕获create_app函数中的所有异常：记录错误详情（含堆栈），返回None表示启动失败
        app.logger.error(f"❌ create_app 初始化失败：{str(e)}", exc_info=True)
        return None

# 数据库会话依赖生成器：供异步路由函数调用，自动管理会话的创建、提交、回滚、关闭
async def get_db():
    # 从应用的会话工厂创建异步会话（每个请求对应一个独立会话）
    async with current_app.async_session_factory() as session:
        try:
            yield session  # 生成会话实例（路由函数通过await next(get_db())获取）
            await session.commit()  # 路由函数执行成功后，自动提交事务
        except Exception as e:
            await session.rollback()  # 路由函数执行异常时，自动回滚事务（避免数据不一致）
            raise e  # 重新抛出异常（让错误处理器捕获并返回友好响应）
        finally:
            await session.close()  # 无论成功与否，最终关闭会话（释放数据库连接）

# 获取aiohttp异步HTTP会话：用于发送异步网络请求（如调用AI接口、第三方服务）
def get_ai_session():
    # 导入全局事件循环工具：确保aiohttp会话绑定全局循环（线程安全）
    from rust_agent_master.memory_mentor.app.utils.global_loop_manager import get_global_loop
    current_loop = get_global_loop()
    # 创建aiohttp客户端会话：绑定全局循环，确保异步请求与应用其他异步操作协调运行
    return aiohttp.ClientSession(loop=current_loop)
