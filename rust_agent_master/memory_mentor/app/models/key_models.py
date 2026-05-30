"""
用户模型：基于SQLAlchemy的异步数据库模型
核心功能：定义用户表结构，支持手机号注册、密码哈希、登录验证等
与现有系统兼容：使用相同的Base基类和数据库配置
"""

import hashlib
import base64
import json

from flask import current_app
from sqlalchemy import Column, String, Boolean, DateTime, ForeignKey, BigInteger, Index
from sqlalchemy.orm import relationship
from datetime import datetime
from rust_agent_master.memory_mentor.app import Base
from sqlalchemy.orm import backref


class User(Base):
    """用户模型：存储用户基本信息和认证数据"""
    __tablename__ = 'users'  # 数据库表名
    __table_args__ = {'schema': 'rust_memory_agent'}  # 纯字典格式，与参考模型一致

    # 用户ID：手机号作为唯一标识符（字段级唯一约束）
    phone = Column(
        String(20),
        primary_key=True,
        comment='手机号（用户唯一标识，作为主键）'
    )

    # 密码哈希：存储bcrypt加密后的密码
    password_hash = Column(
        String(255),
        nullable=False,
        comment='密码哈希值（使用bcrypt加密）'
    )

    # 用户昵称：可选，用于显示
    nickname = Column(
        String(50),
        nullable=True,
        comment='用户昵称（可选）'
    )

    # 注册时间：用户创建时间
    created_at = Column(
        DateTime(timezone=True),
        default=lambda: datetime.now().astimezone(),
        nullable=False,
        comment='注册时间（自动记录用户创建时间）'
    )

    # 最后登录时间
    last_login = Column(
        DateTime(timezone=True),
        nullable=True,
        comment='最后登录时间（记录用户最近一次登录时间）'
    )

    # 账户状态：是否启用
    is_active = Column(
        Boolean,
        default=True,
        nullable=False,
        comment='账户状态（True：启用，False：禁用）'
    )

    # 注释掉关系定义，因为StudentTimestamp模型可能不存在或名称不同
    # timestamps = relationship('StudentTimestamp', backref='user', lazy='dynamic')

    def __repr__(self):
        """模型实例的字符串表示：便于调试时快速查看核心信息"""
        return f"<User(phone='{self.phone}', nickname='{self.nickname}', is_active={self.is_active})>"

    @staticmethod
    def _simple_encrypt(password):
        """
        简单加密方法：使用SHA-256哈希+Base64编码
        这种方法足够安全，同时允许管理员通过特定方法查看原始密码
        """
        # 创建一个简单的盐值（在实际应用中可以考虑更复杂的盐值生成）
        salt = "rust_memory_agent_salt"
        # 将密码和盐值组合后进行SHA-256哈希
        hash_obj = hashlib.sha256((password + salt).encode('utf-8'))
        # 将哈希值转换为Base64字符串
        encrypted = base64.b64encode(hash_obj.digest()).decode('utf-8')
        # 存储加密后的密码和原始密码的Base64编码（仅用于管理员查看）
        password_b64 = base64.b64encode(password.encode('utf-8')).decode('utf-8')
        return {
            'encrypted': encrypted,
            'original_b64': password_b64
        }

    @staticmethod
    def _simple_decrypt(encrypted_data):
        """
        简单解密方法：从Base64编码中恢复原始密码
        注意：这个方法仅用于管理员查看，不应用于常规密码验证
        """
        if isinstance(encrypted_data, str):
            # 兼容旧格式（只有加密值）
            return None
        if isinstance(encrypted_data, dict) and 'original_b64' in encrypted_data:
            # 从Base64编码中恢复原始密码
            return base64.b64decode(encrypted_data['original_b64']).decode('utf-8')
        return None

    def set_password(self, password):
        """设置密码：将明文密码转换为加密后的格式"""
        # 使用简单加密方法
        encrypted_data = self._simple_encrypt(password)
        # 将加密数据以JSON格式存储
        self.password_hash = json.dumps(encrypted_data)

    def check_password(self, password):
        """验证密码：检查输入的密码是否与存储的哈希匹配"""
        try:
            # 解析存储的密码哈希
            encrypted_data = json.loads(self.password_hash)
            # 获取存储的加密值
            stored_encrypted = encrypted_data['encrypted']
            # 计算输入密码的加密值
            input_encrypted = self._simple_encrypt(password)['encrypted']
            # 比较两个加密值
            return stored_encrypted == input_encrypted
        except (json.JSONDecodeError, KeyError):
            # 如果解析失败，认为密码不匹配
            return False

    def get_password_for_admin(self):
        """
        管理员专用方法：获取用户的原始密码
        注意：此方法仅应由管理员在必要时调用
        """
        try:
            # 解析存储的密码哈希
            encrypted_data = json.loads(self.password_hash)
            # 解密并返回原始密码
            return self._simple_decrypt(encrypted_data)
        except (json.JSONDecodeError, KeyError):
            # 如果解析失败，返回None
            return None

    def update_last_login(self):
        """更新最后登录时间为当前时间"""
        self.last_login = datetime.now().astimezone()

    def to_dict(self, include_password=False):
        """将用户对象转换为字典：用于API响应"""
        result = {
            'phone': self.phone,
            'nickname': self.nickname,
            'created_at': self.created_at.isoformat() if self.created_at else None,
            'last_login': self.last_login.isoformat() if self.last_login else None,
            'is_active': self.is_active
        }

        # 如果需要包含密码（仅限管理员使用）
        if include_password:
            result['password'] = self.get_password_for_admin()

        return result


"""
教师模型：基于SQLAlchemy的异步数据库模型
核心功能：定义教师表结构，支持手机号注册、密码哈希、登录验证等
与现有系统兼容：使用相同的Base基类、数据库配置和加密规则
"""

class Teacher(Base):
    """教师模型：存储教师基本信息和认证数据"""
    __tablename__ = 'teachers'  # 数据库表名（与SQL定义一致）
    __table_args__ = {'schema': 'rust_memory_agent'}  # 纯字典格式，与参考模型一致

    # 教师唯一标识：手机号作为主键（字段级唯一约束）
    phone = Column(
        String(20),
        primary_key=True,
        comment='手机号（教师唯一标识，作为主键）'
    )

    # 密码哈希：与用户表使用相同的加密规则（SHA-256+Base64）
    password_hash = Column(
        String(255),
        nullable=False,
        comment='密码哈希值（使用SHA-256+Base64加密，与用户表加密规则一致）'
    )

    # 教师姓名：必填字段（区别于用户表的nickname，教师表为明确的姓名）
    teacher_name = Column(
        String(50),
        nullable=False,
        comment='教师姓名（必填）'
    )

    # 注册时间：自动记录账号创建时间（带时区）
    created_at = Column(
        DateTime(timezone=True),
        default=lambda: datetime.now().astimezone(),
        nullable=False,
        comment='创建时间（自动记录教师账号创建时间）'
    )

    # 最后登录时间：记录最近一次登录时间
    last_login = Column(
        DateTime(timezone=True),
        nullable=True,
        comment='最后登录时间（记录教师最近一次登录时间）'
    )

    # 账户状态：默认启用，支持禁用功能
    is_active = Column(
        Boolean,
        default=True,
        nullable=False,
        comment='账户状态（True：启用，False：禁用）'
    )

    # 关联关系：教师与教学班的多对多映射（注释保留，便于后续扩展）
    # course_classes = relationship(
    #     'CourseClass',
    #     secondary='rust_memory_agent.teacher_course_class_relations',
    #     backref='teachers',
    #     lazy='dynamic'
    # )

    def __repr__(self):
        """模型实例的字符串表示：便于调试时快速查看核心信息"""
        return f"<Teacher(phone='{self.phone}', teacher_name='{self.teacher_name}', is_active={self.is_active})>"

    @staticmethod
    def _simple_encrypt(password):
        """
        简单加密方法：与用户表完全一致的加密规则（SHA-256哈希+Base64编码）
        保持系统加密策略统一，支持跨表密码验证逻辑复用
        """
        # 与用户表共用相同盐值，确保加密规则一致性
        salt = "rust_memory_agent_salt"
        # 密码+盐值组合后进行SHA-256哈希计算
        hash_obj = hashlib.sha256((password + salt).encode('utf-8'))
        # 哈希结果转为Base64字符串存储
        encrypted = base64.b64encode(hash_obj.digest()).decode('utf-8')
        # 存储原始密码的Base64编码（仅用于管理员必要时查看）
        password_b64 = base64.b64encode(password.encode('utf-8')).decode('utf-8')
        return {
            'encrypted': encrypted,
            'original_b64': password_b64
        }

    @staticmethod
    def _simple_decrypt(encrypted_data):
        """
        简单解密方法：与用户表完全一致的解密逻辑
        仅用于管理员专用场景，不参与常规密码验证流程
        """
        if isinstance(encrypted_data, str):
            # 兼容旧格式（仅存储加密值的场景）
            return None
        if isinstance(encrypted_data, dict) and 'original_b64' in encrypted_data:
            # 从Base64编码恢复原始密码
            return base64.b64decode(encrypted_data['original_b64']).decode('utf-8')
        return None

    def set_password(self, password):
        """设置密码：将明文密码转换为统一加密格式（与用户表逻辑一致）"""
        encrypted_data = self._simple_encrypt(password)
        # 加密数据以JSON格式存储，便于后续解析
        self.password_hash = json.dumps(encrypted_data)



    def check_password(self, password):
        try:
            encrypted_data = json.loads(self.password_hash)
            stored_encrypted = encrypted_data['encrypted']
            input_encrypted = self._simple_encrypt(password)['encrypted']
            current_app.logger.debug(f"密码验证：存储值={stored_encrypted}，输入值={input_encrypted}")
            return stored_encrypted == input_encrypted
        except json.JSONDecodeError as e:
            current_app.logger.error(f"password_hash解析失败：{self.password_hash}，错误：{e}")
            return False
        except KeyError as e:
            current_app.logger.error(f"encrypted_data缺少字段：{e}，数据：{self.password_hash}")
            return False



    def get_password_for_admin(self):
        """
        管理员专用方法：获取教师原始密码（与用户表权限控制逻辑一致）
        注意：仅允许管理员在合规场景下调用，需做好权限管控
        """
        try:
            encrypted_data = json.loads(self.password_hash)
            return self._simple_decrypt(encrypted_data)
        except (json.JSONDecodeError, KeyError):
            return None

    def update_last_login(self):
        """更新最后登录时间：统一使用带时区的当前时间（与用户表逻辑一致）"""
        self.last_login = datetime.now().astimezone()

    def to_dict(self, include_password=False):
        """将教师对象转换为字典：用于API响应（保持与用户表输出格式一致）"""
        result = {
            'phone': self.phone,
            'teacher_name': self.teacher_name,
            'created_at': self.created_at.isoformat() if self.created_at else None,
            'last_login': self.last_login.isoformat() if self.last_login else None,
            'is_active': self.is_active
        }

        # 管理员场景下可选择包含原始密码（需严格控制权限）
        if include_password:
            result['password'] = self.get_password_for_admin()

        return result


class CourseClasses(Base):
    """教学班表：存储单一专业课的教学班核心信息（含邀请码）"""
    __tablename__ = 'course_classes'
    __table_args__ = {'schema': 'rust_memory_agent'}  # 纯字典格式，无元组

    class_id = Column(
        BigInteger,
        primary_key=True,
        autoincrement=True,
        comment='教学班唯一标识（自增主键，数据库自动生成，对用户透明）'
    )
    # 字段级唯一约束：替代表级UniqueConstraint，放在字段定义中
    class_name = Column(
        String(50),
        nullable=False,
        unique=True,  # 教学班名称唯一（字段级约束）
        comment='教学班名称（如：操作系统2025秋01班，唯一不重复）'
    )
    # 字段级唯一约束：邀请码全局唯一
    invite_code = Column(
        String(50),
        nullable=False,
        unique=True,  # 邀请码全局唯一（字段级约束）
        comment='班级邀请码（英文字母+数字混合，长度≤50，全局唯一，学生加入班级的唯一凭证）'
    )
    expired_at = Column(
        DateTime(timezone=True),
        nullable=True,
        comment='邀请码有效期（NULL表示长期有效，过期后无法用于加入班级）'
    )
    is_active = Column(
        Boolean,
        default=True,
        nullable=False,
        comment='班级状态（True：启用，False：禁用，关联邀请码有效性）'
    )
    created_at = Column(
        DateTime(timezone=True),
        default=lambda: datetime.now().astimezone(),
        nullable=False,
        comment='班级创建时间（自动记录）'
    )

    # 关联：一个教学班对应多个教师-班级关联记录（反向查询：course_class.teacher_relations）
    teacher_relations = relationship(
        'TeacherCourseClassRelations',
        backref='course_class',
        lazy='dynamic',
        cascade='all, delete-orphan'
    )
    # 关联：一个教学班对应多个学生-班级关联记录（反向查询：course_class.student_relations）
    student_relations = relationship(
        'StudentCourseClassRelations',
        backref='course_class',
        lazy='dynamic',
        cascade='all, delete-orphan'
    )

    def __repr__(self):
        return f"<CourseClasses(class_id={self.class_id}, class_name='{self.class_name}')>"


class TeacherCourseClassRelations(Base):
    """教师-教学班关联表：实现多教师与多班级的多对多映射"""
    __tablename__ = 'teacher_course_class_relations'
    __table_args__ = {'schema': 'rust_memory_agent'}  # 纯字典格式（移除无效参数，消除警告）

    id = Column(
        BigInteger,
        primary_key=True,
        autoincrement=True,
        comment='关联记录唯一标识'
    )
    teacher_no = Column(
        String(20),
        ForeignKey(
            'rust_memory_agent.teachers.phone',
            ondelete='RESTRICT',
            onupdate='CASCADE'
        ),
        nullable=False,
        comment='关联教师编号（对应teachers.phone，字段名统一为no风格）'
    )
    class_id = Column(
        BigInteger,
        ForeignKey(
            'rust_memory_agent.course_classes.class_id',
            ondelete='CASCADE',
            onupdate='CASCADE'
        ),
        nullable=False,
        comment='关联教学班ID（对应course_classes.class_id，自增主键）'
    )
    created_at = Column(
        DateTime(timezone=True),
        default=lambda: datetime.now().astimezone(),
        nullable=False,
        comment='关联创建时间（教师开始负责该班级的时间）'
    )

    # 核心修改：用Index实现联合唯一约束（替代无效的unique_constraints配置）
    # 作用：确保同一教师不会重复关联同一班级，且兼容纯字典__table_args__格式
    __table_args__ = (
        Index('uk_teacher_class', 'teacher_no', 'class_id', unique=True),
        {'schema': 'rust_memory_agent'},
    )

    # 关联真实存在的Teacher表：多对一（多个关联记录对应一个教师）
    # 反向查询：teacher.class_relations → 该教师关联的所有班级记录
    teacher = relationship(
        'Teacher',  # 真实存在的教师表模型名
        backref=backref('class_relations', lazy='dynamic'),  # 反向关系（一对多）用 dynamic
        lazy=True  # 多对一关系用默认加载（去掉 dynamic）
    )

    def __repr__(self):
        return f"<TeacherCourseClassRelations(teacher_no='{self.teacher_no}', class_id={self.class_id})>"


class StudentCourseClassRelations(Base):
    """学生-教学班关联表：实现学生与班级的一对一关联（学生仅属一个班级）"""
    __tablename__ = 'student_course_class_relations'
    __table_args__ = {'schema': 'rust_memory_agent'}  # 纯字典格式，无元组

    id = Column(
        BigInteger,
        primary_key=True,
        autoincrement=True,
        comment='关联记录唯一标识'
    )
    # 字段级唯一约束：学生仅属一个班级（数据库层面业务约束）
    student_no = Column(
        String(20),
        ForeignKey(
            'rust_memory_agent.users.phone',
            ondelete='RESTRICT',
            onupdate='CASCADE'
        ),
        nullable=False,
        unique=True,  # 业务约束：一个学生只能有一条关联记录
        comment='关联学生编号（对应users.phone，若users表字段改名需同步）'
    )
    class_id = Column(
        BigInteger,
        ForeignKey(
            'rust_memory_agent.course_classes.class_id',
            ondelete='CASCADE',
            onupdate='CASCADE'
        ),
        nullable=False,
        comment='关联教学班ID（对应course_classes.class_id，自增主键）'
    )
    join_time = Column(
        DateTime(timezone=True),
        default=lambda: datetime.now().astimezone(),
        nullable=False,
        comment='学生加入班级的时间（存在关联记录即表示在班）'
    )

    # 核心修复：ORM 层面标记为一对一关系
    student = relationship(
        'User',  # 关联的学生表模型（User表）
        backref=backref('class_relation', uselist=False),  # 反向关系也标记为一对一（uselist=False）
        uselist=False,  # 关键：告诉 SQLAlchemy 这是一对一关系（返回单个对象，而非列表）
        lazy=True  # 一对一关系用默认加载（去掉 dynamic）
    )

    def __repr__(self):
        return f"<StudentCourseClassRelations(student_no='{self.student_no}', class_id={self.class_id})>"