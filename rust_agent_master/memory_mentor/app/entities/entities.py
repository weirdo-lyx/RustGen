# 导入datetime模块：用于处理日期时间数据，支持带时区的时间戳生成与解析
from datetime import datetime
# 导入SQLAlchemy核心组件：用于定义数据库表字段类型、主键、外键、约束等
from sqlalchemy import Column, String, Integer, Boolean, DateTime, ForeignKey
# 导入SQLAlchemy关系工具：用于定义表与表之间的关联关系（一对多、多对一等）
from sqlalchemy.orm import relationship
# 导入Base基类：所有数据库模型类的父类，提供ORM映射核心能力（将类与数据库表关联）
from rust_agent_master.memory_mentor.app import Base


class StudentTimestamp(Base):
    """学生操作时间记录模型：存储学生各类关键操作的最后执行时间，用于追踪学习行为轨迹"""
    __tablename__ = 'student_timestamp'  # 数据库表名
    __table_args__ = {'schema': 'rust_memory_agent'}  # 数据库schema，用于隔离业务模块表结构

    student_no = Column(
        String(50),
        primary_key=True,
        autoincrement=False,  # 主键不自增，直接使用业务系统中的学生编号作为唯一标识
        comment='学生编号（业务主键，唯一标识学生身份）'
    )
    last_login_time = Column(
        DateTime(timezone=True),
        nullable=False,  # 该字段为必填项，学生登录后必须记录
        comment='最后登录时间（带时区信息，确保跨时区场景下时间准确性）'
    )


    def __repr__(self):
        """模型实例的字符串表示：便于调试时快速查看核心信息"""
        return f"<StudentTimestamp(student_no='{self.student_no}', last_login_time='{self.last_login_time}')>"


class DictKnowledge(Base):
    """知识点字典模型：存储系统支持的所有知识点基础信息，作为统一的知识点数据源"""
    __tablename__ = 'dict_knowledge'  # 数据库表名

    knowledge_id = Column(Integer, primary_key=True, comment='知识点唯一ID（自增主键）')
    knowledge_name = Column(String(100), unique=True, nullable=False, comment='知识点名称（唯一，不可重复）')
    knowledge_description = Column(String(500), comment='知识点详细描述（说明知识点的核心内容和应用场景）')
    # 关联学生知识点统计：一对多关系（一个知识点对应多个学生的统计记录）
    # backref='knowledge'：允许从StudentKnowledgeCount实例通过.knowledge访问当前知识点
    # lazy='dynamic'：关联数据延迟加载，访问时才查询数据库，提升性能
    student_counts = relationship('StudentKnowledgeCount', backref='knowledge', lazy='dynamic')

    def __repr__(self):
        """模型实例的字符串表示：便于调试时快速查看知识点名称"""
        return f'<DictKnowledge {self.knowledge_name}>'


class StudentKnowledgeCount(Base):
    """学生知识点统计模型：记录每个学生对各个知识点的提问行为数据，用于分析知识点掌握情况"""
    __tablename__ = 'student_knowledge_count'  # 数据库表名

    student_no = Column(String(50), primary_key=True, comment='学生编号（联合主键之一，关联学生身份）')
    knowledge_id = Column(
        Integer,
        ForeignKey('dict_knowledge.knowledge_id', ondelete='CASCADE'),  # 外键关联知识点字典表
        primary_key=True,  # 联合主键之一，与student_no共同唯一标识一条记录
        comment='知识点ID（关联dict_knowledge表的主键，标识当前统计的知识点）'
    )
    question_count = Column(Integer, default=0, comment='提问次数（默认0，每次提问自动累加）')
    last_question_ts = Column(
        DateTime(timezone=True),
        default=lambda: datetime.now().astimezone(),  # 默认值为当前系统时间（带本地时区）
        comment='最后提问时间（自动记录最近一次提问的时间，带时区信息）'
    )


    def __repr__(self):
        """模型实例的字符串表示：便于调试时快速查看学生编号和知识点ID"""
        return f"<StudentKnowledgeCount(student_no='{self.student_no}', knowledge_id={self.knowledge_id})>"


class StudentCodeAnalysis(Base):
    """学生代码分析模型：存储学生提交代码的分析结果、评估报告及改进建议"""
    __tablename__ = 'student_code_analysis'  # 数据库表名

    student_no = Column(String(50), primary_key=True, comment='学生编号（联合主键之一，关联学生身份）')
    grade = Column(Integer, comment='代码评估等级（用于量化代码质量，如1-5级）')
    knowledge_mastery = Column(String, comment='知识点掌握情况描述（分析代码中体现的知识点掌握程度）')
    code_error = Column(String, comment='代码错误详情（记录代码中存在的语法/逻辑错误及位置）')
    evaluate_report = Column(String, comment='代码综合评估报告（对代码质量、效率、规范性的整体评价）')
    advice = Column(String, comment='代码改进建议（针对错误和不足给出的优化方向）')
    update_time = Column(
        DateTime(timezone=True),
        primary_key=True,  # 联合主键之一，与student_no共同唯一标识一条记录
        default=lambda: datetime.now().astimezone(),  # 默认值为当前系统时间（带本地时区）
        comment='记录更新时间（自动记录代码分析结果的生成/更新时间）'
    )

    def __repr__(self):
        """模型实例的字符串表示：便于调试时快速查看学生编号和更新时间"""
        return f"<StudentCodeAnalysis(student_no='{self.student_no}', update_time='{self.update_time}')>"


class StudentComprehensiveGuidanceReport(Base):
    """学生综合指导报告模型：存储基于学生学习行为生成的个性化综合学习指导报告"""
    __tablename__ = 'student_comprehensive_guidance_report'  # 数据库表名

    student_no = Column(String(50), primary_key=True, comment='学生编号（联合主键之一，关联学生身份）')
    guidance_report = Column(String, comment='综合指导报告内容（包含学习情况总结、薄弱点分析、学习建议）')
    update_time = Column(
        DateTime(timezone=True),
        primary_key=True,  # 联合主键之一，与student_no共同唯一标识一条记录
        default=lambda: datetime.now().astimezone(),  # 默认值为当前系统时间（带本地时区）
        comment='报告更新时间（自动记录报告的生成/更新时间）'
    )
    is_enabled = Column(Boolean, default=True, comment='报告是否有效（True：有效，False：已过期/废弃）')

    def __repr__(self):
        """模型实例的字符串表示：便于调试时快速查看学生编号和更新时间"""
        return f"<StudentComprehensiveGuidanceReport(student_no='{self.student_no}', update_time='{self.update_time}')>"


class KnowledgePointsForPractice(Base):
    """练习用知识点模型：存储专门用于生成练习题目对应的知识点信息"""
    __tablename__ = 'knowledge_points_for_practice'  # 数据库表名
    __table_args__ = {'schema': 'rust_memory_agent'}  # 数据库schema，用于隔离业务模块表结构

    id = Column(Integer, primary_key=True, comment='练习用知识点唯一ID（自增主键）')
    name = Column(String(100), unique=True, nullable=False, comment='练习用知识点名称（唯一，与练习题目强关联）')

    # 关联练习题目：一对多关系（一个练习知识点对应多个练习题目）
    # backref='knowledge_point'：允许从Questions实例通过.knowledge_point访问当前知识点
    # lazy='dynamic'：关联数据延迟加载，访问时才查询数据库，提升性能
    questions = relationship('Questions', backref='knowledge_point', lazy='dynamic')

    def __repr__(self):
        """模型实例的字符串表示：便于调试时快速查看练习用知识点名称"""
        return f'<KnowledgePointsForPractice {self.name}>'


class Questions(Base):
    """练习题目模型：存储各类练习题目、答案及解析，用于学生知识点巩固练习"""
    __tablename__ = 'questions'  # 数据库表名
    __table_args__ = {'schema': 'rust_memory_agent'}  # 数据库schema，用于隔离业务模块表结构

    id = Column(Integer, primary_key=True, comment='练习题目唯一ID（自增主键）')
    knowledge_id = Column(
        Integer,
        ForeignKey(
            'rust_memory_agent.knowledge_points_for_practice.id',  # 外键关联练习用知识点表
            onupdate='NO ACTION',  # 关联的知识点ID更新时，当前字段不做变动
            ondelete='RESTRICT'  # 禁止删除已关联练习题目的知识点（避免数据关联失效）
        ),
        nullable=False,  # 该字段为必填项，每个题目必须关联一个练习知识点
        comment='练习用知识点ID（关联练习知识点表，标识题目对应的知识点）'
    )
    question_type = Column(String(50), comment='题目类型（如选择题、填空题、编程题等）')
    question_content = Column(String(1000), comment='题目内容（完整的题目描述，包含题干和要求）')
    answer = Column(String(1000), comment='题目答案（客观题直接给出答案，主观题给出标准参考）')
    explanation = Column(String(2000), comment='题目解析（详细的解题思路、步骤及知识点延伸）')

    def __repr__(self):
        """模型实例的字符串表示：便于调试时快速查看题目ID和关联的知识点ID"""
        return f"<Questions(id={self.id}, knowledge_id={self.knowledge_id})>"





class StudentAskQuestions(Base):
    """学生提问记录模型：存储学生和练习生成智能体交互过程当中的编程问题、相关代码及对应的答案和详细解析"""
    __tablename__ = 'student_ask_questions'  # 数据库表名
    __table_args__ = {'schema': 'rust_memory_agent'}  # 数据库schema，用于隔离业务模块表结构

    student_no = Column(
        String(50),
        primary_key=True,
        autoincrement=False,  # 主键不自增，使用业务系统中的学生编号作为标识
        comment='学生编号（业务主键，唯一标识提问学生身份）'
    )
    question = Column(
        String(1000),
        nullable=False,  # 提问内容为必填项，不可为空
        comment='学生提问内容（详细描述遇到的编程问题、需求或疑问点）'
    )
    code = Column(
        String(2000),
        nullable=False,  # 关联代码为必填项，不可为空
        comment='学生提交的关联代码（完整的代码片段或文件内容，用于辅助问题分析）'
    )
    answer = Column(
        String(1000),
        nullable=False,  # 问题答案为必填项，不可为空
        comment='问题解答答案（针对学生提问给出的直接解决方案或答案）'
    )
    explanation = Column(
        String(2000),
        nullable=False,  # 解析说明为必填项，不可为空
        comment='问题详细解析（包含解题思路、代码逻辑分析、知识点延伸说明）'
    )
    update_time = Column(
        DateTime(timezone=True),
        primary_key=True,  # 联合主键之一，与student_no共同唯一标识一条提问记录
        autoincrement=False,
        default=lambda: datetime.now().astimezone(),  # 默认值为当前系统时间（带本地时区）
        comment='记录更新时间（自动记录提问的提交/更新时间，带时区信息）'
    )

    def __repr__(self):
        """模型实例的字符串表示：便于调试时快速查看核心信息"""
        return f"<StudentAskQuestions(student_no='{self.student_no}', update_time='{self.update_time}')>"


class StudentPracticeAttempt(Base):
    """学生练习作答记录：支撑教师端按知识点统计正确率、错误率和风险预警。"""
    __tablename__ = 'student_practice_attempts'
    __table_args__ = {'schema': 'rust_memory_agent'}

    id = Column(Integer, primary_key=True, autoincrement=True, comment='练习作答记录ID')
    student_no = Column(String(50), nullable=False, comment='学生编号')
    knowledge_name = Column(String(100), nullable=False, comment='练习对应知识点名称')
    question_type = Column(String(50), nullable=True, comment='题目类型')
    is_correct = Column(Boolean, nullable=False, comment='是否答对')
    score = Column(Integer, nullable=True, comment='本次作答分数（0-100）')
    mistake_detail = Column(String(1000), nullable=True, comment='错误原因或诊断信息')
    created_at = Column(
        DateTime(timezone=True),
        default=lambda: datetime.now().astimezone(),
        nullable=False,
        comment='作答记录创建时间'
    )

    def __repr__(self):
        return (
            f"<StudentPracticeAttempt(student_no='{self.student_no}', "
            f"knowledge_name='{self.knowledge_name}', is_correct={self.is_correct})>"
        )
