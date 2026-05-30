"""
学生时间戳操作服务：实现学生各类操作时间戳的异步Upsert（更新或插入）逻辑
核心职责：
- 对学生时间戳记录执行"存在则更新、不存在则插入"的原子操作
- 严格对齐业务逻辑（时间处理、字段映射、业务规则完全一致）
- 集成日志追踪与事务管理，确保数据一致性与可追溯性
涉及技术点：SQLAlchemy异步ORM、PostgreSQL Upsert模式、UTC时区时间处理、日志上下文绑定、枚举类型映射
"""

from datetime import datetime, timezone  # 新增：导入timezone
# 导入SQLAlchemy异步查询工具：用于执行异步数据库查询
# 导入Flask上下文工具：获取当前应用实例与请求上下文
from flask import current_app, g
# 导入学生时间戳模型：映射数据库中的student_timestamp表
from rust_agent_master.memory_mentor.app.entities.entities import StudentTimestamp



async def insert_student_timestamp(
    db_session,
    student_no: str,
) -> None:
    """
    异步插入学生时间戳记录（Insert操作）
    业务逻辑：
    - 若学生编号（student_no）已存在，加入对应操作类型的时间戳字段
    - 若学生编号不存在，插入新记录（last_login_time设为当前UTC时间，其余时间字段设为None）
    技术特性：
    - 时间处理使用UTC时区带时区时间戳，确保一致性
    - 事务控制：仅同步变更到数据库（不提交），由上层调用者统一管理事务
    - 字段映射：严格对应StudentTimestamp表的四个时间字段，不冗余更新

    参数：
        db_session: SQLAlchemy异步会话对象 - 用于执行数据库操作
        student_no: str - 学生唯一标识（主键）

    """
    # 记录操作开始日志：携带请求ID（来自Flask上下文g对象），实现全链路追踪
    current_app.request_logger.info(
        f"更新时间戳函数，开始查询学生 {student_no} 的信息",
        extra={'request_id': g.request_id}
    )

    # 1. 修复：生成带UTC时区信息的当前时间（关键修正！）
    # 替换 datetime.utcnow().astimezone() → datetime.now(timezone.utc)
    current_utc_time = datetime.now(timezone.utc)
    #插入新记录

    timestamp_fields = {
        "student_no": student_no,
        "last_login_time": current_utc_time

    }
    new_student_timestamp = StudentTimestamp(**timestamp_fields)
    db_session.add(new_student_timestamp)

    # 记录插入日志
    current_app.request_logger.info(
        f"学生 {student_no} 新纪录插入成功",
        extra={'request_id': g.request_id}
    )

    # 5. 刷新会话：将内存中的变更同步到数据库（但不提交事务）
    await db_session.flush()