"""
错误处理与请求日志模块：统一管理Flask应用的请求生命周期、错误响应及全链路日志追踪
核心作用：
1. 请求链路追踪：为每个请求生成唯一ID，关联请求开始/结束/错误日志，便于问题定位
2. 标准化错误响应：统一400/404/405/500等错误的返回格式（JSON结构），降低前后端协作成本
3. 异常兜底保护：捕获所有未处理异常，记录详细堆栈信息，避免应用因未捕获异常崩溃
4. 请求日志规范化：统一记录请求方法、路径、状态码、请求ID，形成完整的请求链路日志
涉及Python/Flask特性：Flask请求钩子（before_request/after_request）、错误处理器装饰器、
                      请求上下文g对象（跨函数共享请求级数据）、日志上下文注入、异常堆栈捕获
适用场景：Flask Web应用的所有HTTP请求处理，尤其适合需要链路追踪和标准化响应的接口服务
"""

# 导入Flask核心工具：
# jsonify：快速构建JSON格式响应（自动设置Content-Type为application/json）
# request：获取当前请求的上下文信息（方法、路径、参数等）
# g：Flask请求级上下文存储对象（仅当前请求有效，跨函数共享数据，如请求ID）
from flask import jsonify, request, g
# 导入异常堆栈工具：格式化异常的堆栈信息（包含代码行号、调用链），便于后端定位根本问题
import traceback
# 导入UUID工具：生成UUID4格式的唯一标识符，用于标记单个请求，实现全链路日志追踪
import uuid


def register_error_handlers(app):
    """
    向Flask应用实例注册请求生命周期钩子和全局错误处理器
    核心逻辑：先绑定请求前后置钩子（管理请求日志链路），再注册各类错误的统一处理逻辑
    确保所有请求都有日志记录，所有错误都有标准化响应

    参数说明：
        app: Flask应用实例 - 由应用工厂函数（create_app）创建的实例，用于挂载钩子和处理器
    """

    # -------------------------- Flask请求生命周期钩子 --------------------------
    @app.before_request
    def before_request():
        """
        Flask请求前置钩子：在每个HTTP请求被视图函数处理前自动执行
        核心职责：初始化请求链路信息，开启请求日志记录
        关键逻辑：
        1. 生成唯一请求ID：通过UUID4算法生成32位随机字符串（全球唯一，无重复风险）
        2. 存储请求ID：将请求ID存入g对象（请求级上下文，仅当前请求可访问，请求结束后销毁）
        3. 记录请求开始日志：关联请求ID、请求方法、请求路径，为链路追踪打下基础
        """
        # 生成UUID4格式请求ID（示例：f47ac10b-58cc-4372-a567-0e02b2c3d479）
        # 转为字符串后存入g对象，供后续日志、错误响应使用
        g.request_id = str(uuid.uuid4())

        # 记录INFO级请求开始日志：
        # - 使用request_logger（请求专属日志器），确保日志分类存储
        # - extra参数注入request_id：将请求ID写入日志上下文，后续所有关联日志均可通过ID筛选
        # - 日志内容包含请求方法（GET/POST/PUT等）和请求路径（如/api/chat），快速定位请求
        app.request_logger.info(
            f"请求开始 - 方法: {request.method} | 路径: {request.path}",
            extra={'request_id': g.request_id}  # 绑定请求ID，实现日志与请求的一对一关联
        )

    @app.after_request
    def after_request(response):
        """
        Flask请求后置钩子：在每个HTTP请求处理完成后自动执行（无未捕获异常时触发）
        核心职责：记录请求结束日志，保持链路日志的完整性
        注意事项：必须返回response对象，否则客户端会接收不到响应

        参数说明：
            response: Flask响应对象 - 视图函数处理后生成的响应（包含状态码、响应体等）
        返回值：
            Flask响应对象 - 原样返回输入的response，确保客户端能正常接收响应
        """
        # 记录INFO级请求结束日志：补充响应状态码（如200成功、400参数错误），形成完整链路
        app.request_logger.info(
            f"请求结束 - 方法: {request.method} | 路径: {request.path} | 状态码: {response.status_code}",
            extra={'request_id': g.request_id}
        )
        return response  # 关键：必须返回response，否则响应会被截断，客户端无反馈

    # -------------------------- 全局错误处理器 --------------------------
    @app.errorhandler(400)
    def bad_request(error):
        """
        400错误处理器：专门处理"请求参数错误"（如参数缺失、格式非法、类型不匹配）
        核心逻辑：记录错误详情日志，返回标准化JSON响应（不暴露敏感信息）

        参数说明：
            error: Flask错误对象 - 包含错误的原始信息（如参数校验失败的原因）
        返回值：
            tuple: (JSON响应对象, HTTP状态码400) - 标准化错误响应格式
        """
        # 记录ERROR级错误日志：包含错误描述，便于排查参数问题（如"缺少必填参数'username'"）
        app.request_logger.error(
            f"400 请求参数错误 - 详情: {str(error)}",
            extra={'request_id': g.request_id}  # 关联请求ID，快速定位出错请求
        )

        # 返回标准化JSON响应：前端可统一解析code（错误码）、message（友好提示）、request_id（追踪ID）
        return jsonify({
            'code': 400,  # 错误码与HTTP状态码一致，便于前后端统一判断
            'message': '请求参数错误，请检查参数格式和必填项',  # 友好提示，避免技术术语
            'request_id': g.request_id  # 提供请求ID，方便用户反馈时后端快速查日志
        }), 400  # 第二个参数显式指定HTTP状态码，确保客户端正确识别错误类型

    @app.errorhandler(404)
    def not_found(error):
        """
        404错误处理器：专门处理"请求资源不存在"（如接口路径拼写错误、资源已删除）
        核心逻辑：记录错误路径，帮助用户排查URL问题，返回标准化响应
        """
        # 记录ERROR级错误日志：明确标注错误路径（如"/api/chat1"而非"/api/chat"）
        app.request_logger.error(
            f"404 资源不存在 - 请求路径: {request.path}",
            extra={'request_id': g.request_id}
        )

        return jsonify({
            'code': 404,
            'message': '请求的资源不存在，请检查接口路径是否正确',
            'request_id': g.request_id
        }), 404

    @app.errorhandler(405)
    def method_not_allowed(error):
        """
        405错误处理器：专门处理"不允许的请求方法"（如用GET访问仅支持POST的接口）
        核心逻辑：记录错误的请求方法和路径，帮助用户排查接口调用方式
        """
        # 记录ERROR级错误日志：包含错误方法和路径（如"用GET访问POST接口/api/login"）
        app.request_logger.error(
            f"405 不允许的请求方法 - 方法: {request.method} | 路径: {request.path}",
            extra={'request_id': g.request_id}
        )

        return jsonify({
            'code': 405,
            'message': '不允许的请求方法，请检查接口支持的请求方式',
            'request_id': g.request_id
        }), 405

    @app.errorhandler(500)
    def internal_server_error(error):
        """
        500错误处理器：专门处理"服务器内部错误"（如代码bug、数据库连接失败、第三方服务异常）
        核心逻辑：记录完整异常堆栈（便于后端定位根本问题），向前端返回友好提示（不暴露系统细节）
        """
        # 记录ERROR级错误日志：包含错误描述+完整堆栈信息（traceback.format_exc()）
        # 堆栈信息包含代码调用链、出错行号，是定位后端bug的关键
        app.request_logger.error(
            f"500 服务器内部错误 - 详情: {str(error)}\n完整堆栈: {traceback.format_exc()}",
            extra={'request_id': g.request_id}
        )

        return jsonify({
            'code': 500,
            'message': '服务器内部错误，请稍后重试（如需帮助，请提供request_id）',
            'request_id': g.request_id
        }), 500

    @app.errorhandler(Exception)
    def handle_exception(error):
        """
        通用异常处理器：兜底处理所有未被上述处理器覆盖的异常（如自定义异常、未预期的错误）
        核心作用：防止应用因未捕获异常崩溃，确保所有错误都有标准化响应和完整日志记录
        优先级：最低（仅当其他错误处理器不匹配时触发）
        """
        # 记录ERROR级日志：捕获所有未预期异常，包含错误详情和完整堆栈（便于排查非预期问题）
        app.request_logger.error(
            f"未捕获异常 - 类型: {type(error).__name__} | 详情: {str(error)}\n完整堆栈: {traceback.format_exc()}",
            extra={'request_id': g.request_id}
        )

        # 返回标准化响应：根据需求调整message（可选择是否暴露简化错误信息）
        return jsonify({
            'code': 500,  # 未预期异常统一返回500状态码
            'message': f'服务器错误: {str(error)}（如需帮助，请提供request_id）',
            'request_id': g.request_id
        }), 500