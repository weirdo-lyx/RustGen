"""
全局事件循环管理工具：确保全应用使用唯一的asyncio事件循环，避免多循环冲突
核心作用：
- 提供全局事件循环的初始化（set_global_loop）与获取（get_global_loop）统一接口，规范访问方式
- 实现循环锁定机制，防止重复设置/替换循环导致的异步任务调度混乱、资源泄露
- 封装异步任务执行方法（run_async_task），兼容循环运行/未运行两种场景，降低异步调用门槛
- 保障线程安全：适配多线程环境下的任务提交，避免循环操作冲突
涉及Python特性：asyncio事件循环生命周期管理、模块级变量单例模式、线程安全任务提交、异常链保留、协程对象处理
适用场景：Flask+异步SQLAlchemy、Hypercorn异步服务器、多模块异步协作等需要统一循环的项目
"""

# 导入异步编程核心库：提供事件循环基类、任务调度工具、协程相关支持
import asyncio

# 模块级私有变量：存储全局唯一事件循环及状态标记（通过函数接口访问，禁止直接操作）
# _global_loop：存储全应用共享的事件循环实例，所有异步操作（数据库、HTTP请求等）均依赖此循环
# _loop_locked：循环锁定标记（布尔值），确保循环仅初始化一次，防止意外替换导致的状态不一致
_global_loop = None
_loop_locked = False  # 锁定标记：初始为未锁定，初始化后永久锁定


def set_global_loop(loop):
    """
    初始化并锁定全局事件循环（仅允许调用一次，建议在应用启动入口处执行）
    核心设计思路：通过"初始化+锁定"机制，保证全应用异步任务运行在同一循环中，避免多循环冲突
    典型调用时机：Flask应用create_app函数中、Hypercorn服务器启动前

    参数说明：
        loop: asyncio.AbstractEventLoop实例 - 待设置为全局的事件循环，通常通过asyncio.new_event_loop()创建
              示例：asyncio.new_event_loop()、asyncio.get_event_loop()（旧版本兼容）

    异常说明：
        RuntimeError: 若循环已锁定（重复调用此函数），抛出此异常（防止循环被意外替换）
        TypeError: 若传入的loop不是asyncio.AbstractEventLoop的子类实例（如普通函数、字典等），抛出此异常

    设计细节：
        1. 先检查锁定状态，再校验类型，最后赋值：避免无效类型触发锁定后无法重试
        2. 锁定后永久不可修改：确保应用运行期间循环的稳定性，防止多模块误操作
    """
    # 声明操作模块级私有变量（_global_loop和_loop_locked）
    global _global_loop, _loop_locked

    # 校验锁定状态：已锁定则拒绝重复设置（如多个模块同时调用set_global_loop的场景）
    if _loop_locked:
        raise RuntimeError("全局事件循环已初始化并锁定，禁止重复调用set_global_loop()")

    # 类型校验：确保传入的是合法的asyncio事件循环实例，避免无效对象导致后续异步操作失败
    if not isinstance(loop, asyncio.AbstractEventLoop):
        raise TypeError(
            f"全局循环必须是asyncio事件循环实例，当前传入类型：{type(loop).__name__}，"
            f"请传入asyncio.AbstractEventLoop子类实例（如asyncio.new_event_loop()创建的实例）"
        )

    # 赋值并锁定：完成全局循环初始化，标记为已锁定（后续无法修改）
    _global_loop = loop
    _loop_locked = True
    # 打印初始化日志：输出循环ID（便于调试时通过ID确认全应用使用的是同一循环）
    print(f"✅ 全局事件循环初始化成功并锁定，循环ID：{id(_global_loop)}")


def get_global_loop():
    """
    获取全局事件循环（必须先通过set_global_loop()初始化，否则抛出异常）
    核心作用：提供统一的循环访问入口，避免直接操作模块私有变量，规范代码调用方式
    典型使用场景：异步数据库引擎绑定、aiohttp会话创建、异步任务提交等

    返回值：
        asyncio.AbstractEventLoop实例 - 已初始化并锁定的全局事件循环，可直接用于调度异步任务

    异常说明：
        RuntimeError: 未调用set_global_loop()初始化循环时触发，提示调用顺序错误

    设计细节：
        强制"先初始化后使用"的调用顺序，避免获取到None导致后续异步操作报错
    """
    # 检查全局循环是否已初始化：未初始化则抛出异常，明确告知调用顺序
    if _global_loop is None:
        raise RuntimeError(
            "全局事件循环尚未初始化，请先调用 set_global_loop(loop) 完成初始化，"
            "建议在应用启动入口处执行初始化操作"
        )
    # 返回已初始化的全局循环（确保调用方获取的是唯一实例）
    return _global_loop


def run_async_task(coro):
    """
    在全局事件循环中执行异步任务（同步阻塞等待结果返回），兼容循环运行/未运行两种场景
    核心价值：封装循环状态判断逻辑，调用方无需关注循环是否在运行，直接提交协程即可
    典型使用场景：同步函数中调用异步函数（如Flask同步路由调用异步数据库操作）、测试环境执行异步任务

    参数说明：
        coro: 异步协程对象（async def定义的函数调用后生成）- 需执行的异步任务
              示例：async def fetch_data(): ... → 传入 fetch_data()（而非函数本身）

    返回值：
        任意类型 - 异步协程（coro）的执行结果，与协程返回值完全一致

    异常说明：
        RuntimeError: 1. 全局循环未初始化；2. 任务执行过程中发生异常（包装原始异常，保留异常链）
        TypeError: 若传入的不是协程对象（如普通函数、字符串、字典等），抛出此异常

    核心逻辑拆解：
        1. 先获取全局循环（确保已初始化，否则get_global_loop会抛错）
        2. 判断循环状态：
           - 循环已运行（如Hypercorn服务器启动后，循环持续运行）：用线程安全方式提交任务
           - 循环未运行（如单元测试、应用初始化阶段）：手动运行循环直到任务完成
        3. 捕获所有异常，包装后重新抛出（保留原始异常上下文，便于排查问题）
    """
    # 第一步：获取全局循环（若未初始化，get_global_loop会直接抛出RuntimeError）
    loop = get_global_loop()

    # 校验传入参数是否为协程对象：避免传入非协程导致任务执行失败
    if not asyncio.iscoroutine(coro):
        raise TypeError(
            f"传入的参数必须是异步协程对象，当前类型：{type(coro).__name__}，"
            f"请传入async def函数调用后的协程（示例：fetch_data() 而非 fetch_data）"
        )

    try:
        if loop.is_running():
            # 场景1：全局循环已在运行（如Hypercorn作为异步服务器，启动后循环持续调度任务）
            # 关键：使用run_coroutine_threadsafe提交任务，确保线程安全（避免多线程操作循环冲突）
            # 该方法返回Future对象，通过result()阻塞等待结果（会传播协程中的异常）
            future = asyncio.run_coroutine_threadsafe(coro, loop)
            # future.result()：同步阻塞，直到任务完成并返回结果；若任务异常，会在此处重新抛出
            return future.result()
        else:
            # 场景2：全局循环未运行（如单元测试、手动执行异步任务的场景）
            # 关键：使用run_until_complete运行循环，直到当前协程完成（执行后循环仍保持未运行状态）
            # 避免使用asyncio.run()（会创建新循环，破坏全局唯一原则）
            return loop.run_until_complete(coro)

    # 捕获任务执行过程中的所有异常（包括协程内部抛出的异常、任务提交失败的异常）
    except Exception as e:
        # 包装异常为RuntimeError，保留原始异常链（通过from e），便于排查根因
        raise RuntimeError(f"异步任务执行失败：{str(e)}") from e