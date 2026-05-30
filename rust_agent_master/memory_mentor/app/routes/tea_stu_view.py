import secrets
from flask import Blueprint, request, jsonify, current_app, g
from pydantic import BaseModel, ValidationError, field_validator
from datetime import datetime
import pytz
from sqlalchemy.future import select
from sqlalchemy import and_, func, extract, cast, Integer

from rust_agent_master.memory_mentor.app.entities.entities import DictKnowledge, StudentKnowledgeCount, \
    StudentTimestamp, StudentCodeAnalysis, KnowledgePointsForPractice, Questions, StudentAskQuestions, \
    StudentPracticeAttempt
from rust_agent_master.memory_mentor.app.utils.global_loop_manager import run_async_task
from rust_agent_master.memory_mentor.app import get_db
from datetime import timedelta
from rust_agent_master.memory_mentor.app.models.key_models import(
    Teacher,User,TeacherCourseClassRelations,StudentCourseClassRelations,CourseClasses
)

# 路由蓝图
teacher_student_bp = Blueprint('teacher', __name__)




# -------------------------- 创建班级接口 --------------------------
class CreateClassParam(BaseModel):
    teacher_no: str
    class_name: str

    @field_validator('teacher_no')
    def validate_teacher_no(cls, v):
        clean_no = v.strip()
        if not clean_no:
            raise ValueError("教师唯一标识（teacher_no）不能为空或仅含空格")
        return clean_no

    @field_validator('class_name')
    def validate_class_name(cls, v):
        clean_name = v.strip()
        if not clean_name:
            raise ValueError("班级名称（class_name）不能为空或仅含空格")
        if len(clean_name) > 50:
            raise ValueError("班级名称长度不能超过50个字符")
        return clean_name


@teacher_student_bp.route('/create-class', methods=['POST', 'OPTIONS'])
def create_class():
    if request.method == "OPTIONS":
        response = jsonify({})
        response.headers.add("Access-Control-Allow-Origin", "*")
        response.headers.add("Access-Control-Allow-Headers", "*")
        response.headers.add("Access-Control-Allow-Methods", "*")
        response.headers.add("Access-Control-Max-Age", "3600")
        return response

    db_session_generator = None
    db_session = None

    try:
        input_data = CreateClassParam(**request.json)
        teacher_no = input_data.teacher_no
        class_name = input_data.class_name

        current_app.request_logger.info(
            f"📥 收到创建班级请求 - 教师：{teacher_no}，班级名称：{class_name}",
            extra={'request_id': g.request_id}
        )

        db_session_generator = get_db()
        db_session = run_async_task(db_session_generator.__anext__())

        # 校验班级名称唯一性（包含已删除的班级，避免重复创建同名班级）
        query_class = select(CourseClasses).filter(CourseClasses.class_name == class_name)
        class_result = run_async_task(db_session.execute(query_class))
        existing_class = class_result.scalars().first()
        if existing_class:
            if existing_class.is_active:
                raise Exception(f"班级名称「{class_name}」已存在，请更换其他名称")
            else:
                raise Exception(f"班级名称「{class_name}」已被删除，不可重复使用")

        # 生成邀请码和有效期
        invite_code = secrets.token_urlsafe(37)
        create_time = datetime.now(pytz.UTC)
        expired_at = create_time + timedelta(days=30)

        # 插入班级信息
        new_class = CourseClasses(
            class_name=class_name,
            invite_code=invite_code,
            expired_at=expired_at,
            is_active=True,
            created_at=create_time
        )
        db_session.add(new_class)
        run_async_task(db_session.flush())

        # 建立教师-班级关联
        teacher_class_relation = TeacherCourseClassRelations(
            teacher_no=teacher_no,
            class_id=new_class.class_id,
            created_at=create_time
        )
        db_session.add(teacher_class_relation)

        run_async_task(db_session.commit())
        current_app.request_logger.info(
            f"🎉 教师 {teacher_no} 班级创建成功 - 班级名称：{class_name}，邀请码：{invite_code}",
            extra={'request_id': g.request_id}
        )

        return jsonify({
            "status": "success",
            "message": "班级创建成功，邀请码30天有效，不可刷新",
            "data": {"invite_code": invite_code},
            "request_id": g.request_id
        })

    except ValidationError as e:
        current_app.request_logger.error(
            f"❌ 创建班级请求参数验证失败：{e.errors()}",
            extra={'request_id': g.request_id}
        )
        return jsonify({
            "status": "error",
            "message": "请求参数错误，请检查字段合法性",
            "errors": e.errors(),
            "request_id": g.request_id
        }), 400

    except Exception as e:
        current_app.request_logger.error(
            f"❌ 创建班级接口处理失败：{str(e)}",
            extra={'request_id': g.request_id},
            exc_info=True
        )
        return jsonify({
            "status": "error",
            "message": str(e),
            "request_id": g.request_id
        }), 500

    finally:
        if db_session:
            try:
                run_async_task(db_session.close())
                current_app.request_logger.info(
                    "✅ 创建班级数据库会话已关闭",
                    extra={'request_id': g.request_id}
                )
            except Exception as close_err:
                current_app.request_logger.warning(
                    f"⚠️  关闭创建班级数据库会话失败：{str(close_err)}",
                    extra={'request_id': g.request_id}
                )

        if db_session_generator:
            try:
                run_async_task(db_session_generator.aclose())
            except Exception as aclose_err:
                pass




# **************************************************************
# **************************************************************
# **************************************************************


def _get_active_class_by_name(db_session, class_name):
    query_class = select(CourseClasses).filter(
        and_(
            CourseClasses.class_name == class_name,
            CourseClasses.is_active == True
        )
    )
    class_result = run_async_task(db_session.execute(query_class))
    course_class = class_result.scalars().first()
    if not course_class:
        query_deleted_class = select(CourseClasses).filter(CourseClasses.class_name == class_name)
        deleted_class = run_async_task(db_session.execute(query_deleted_class)).scalars().first()
        if deleted_class:
            raise Exception(f"班级「{class_name}」已被删除，无法查询教师端分析")
        raise Exception(f"班级「{class_name}」不存在")
    return course_class


def _get_class_student_nos(db_session, class_id):
    query_student_relation = select(StudentCourseClassRelations.student_no).filter(
        StudentCourseClassRelations.class_id == class_id
    )
    student_relation_result = run_async_task(db_session.execute(query_student_relation))
    return student_relation_result.scalars().all()


def _get_student_name_map(db_session, student_nos):
    if not student_nos:
        return {}
    query_users = select(User.phone, User.nickname).filter(User.phone.in_(student_nos))
    user_result = run_async_task(db_session.execute(query_users))
    return {
        record.phone: (record.nickname.strip() if record.nickname else record.phone)
        for record in user_result.all()
    }


def _format_dt(dt):
    if not dt:
        return None
    return dt.astimezone(pytz.timezone('Asia/Shanghai')).strftime("%Y-%m-%d %H:%M:%S")


def _risk_level(score):
    if score >= 80:
        return "high"
    if score >= 50:
        return "medium"
    return "low"


def _difficulty_level(index):
    if index >= 80:
        return "高频疑难"
    if index >= 50:
        return "重点关注"
    if index >= 20:
        return "一般疑难"
    return "低频疑难"




# -------------------------- 查询学生基本信息接口 --------------------------
class StudentNoParam(BaseModel):  # 复用定义
    student_no: str

    @field_validator('student_no')
    def validate_student_no(cls, v):
        clean_no = v.strip()
        if not clean_no:
            raise ValueError("学生学号（student_no）不能为空或仅含空格")
        return clean_no


@teacher_student_bp.route('/student-info', methods=['GET'])
def get_student_info():
    """
    查询学生基本信息接口
    URL：/api/tea-stu/student-info
    请求方式：GET
    请求参数：
        student_no: 学生学号
    响应格式：
    {
        "status": "success",
        "message": "查询学生信息成功",
        "data": {
            "student_name": "张三",
            "class_name": "计算机一班",
            "join_time": "2024-01-15T10:30:00+08:00"
        },
        "request_id": "xxx-xxx-xxx"
    }
    """
    db_session_generator = None
    db_session = None

    try:
        param_data = {"student_no": request.args.get('student_no', '')}
        input_param = StudentNoParam(**param_data)
        student_no = input_param.student_no

        current_app.request_logger.info(
            f"📥 收到学生基本信息查询请求 - 学生学号：{student_no}",
            extra={'request_id': g.request_id}
        )

        db_session_generator = get_db()
        db_session = run_async_task(db_session_generator.__anext__())

        # 查询学生关联的班级记录
        query_student_relation = select(StudentCourseClassRelations).filter(
            StudentCourseClassRelations.student_no == student_no
        )
        student_relation_result = run_async_task(db_session.execute(query_student_relation))
        student_relation = student_relation_result.scalars().first()

        if not student_relation:
            current_app.request_logger.info(
                f"ℹ️ 学生 {student_no} 未加入任何班级",
                extra={'request_id': g.request_id}
            )
            return jsonify({
                "status": "success",
                "message": "该学生未加入任何班级",
                "data": {
                    "student_name": "",
                    "class_name": "",
                    "join_time": None
                },
                "request_id": g.request_id
            })

        # 查询学生姓名
        query_user = select(User.nickname).filter(
            User.phone == student_no
        )
        user_result = run_async_task(db_session.execute(query_user))
        user_info = user_result.first()
        student_name = user_info.nickname if (user_info and user_info.nickname) else "未知姓名"

        # 查询班级信息（仅查询未删除的班级）
        query_class = select(CourseClasses).filter(
            and_(
                CourseClasses.class_id == student_relation.class_id,
                CourseClasses.is_active == True  # 仅查询未删除的班级
            )
        )
        class_result = run_async_task(db_session.execute(query_class))
        course_class = class_result.scalars().first()

        if not course_class:
            current_app.request_logger.info(
                f"ℹ️ 学生 {student_no} 所在班级已被删除",
                extra={'request_id': g.request_id}
            )
            return jsonify({
                "status": "success",
                "message": "学生所在班级已被删除",
                "data": {
                    "student_name": student_name,
                    "class_name": "",
                    "join_time": None
                },
                "request_id": g.request_id
            })

        # 格式化时间（转换为上海时区）
        shanghai_tz = pytz.timezone("Asia/Shanghai")
        join_time_sh = student_relation.join_time.astimezone(shanghai_tz) if student_relation.join_time else None

        current_app.request_logger.info(
            f"✅ 学生 {student_no} 基本信息查询完成 - 姓名：{student_name}，班级：{course_class.class_name}",
            extra={'request_id': g.request_id}
        )

        return jsonify({
            "status": "success",
            "message": "查询学生信息成功",
            "data": {
                "student_name": student_name,
                "class_name": course_class.class_name,
                "join_time": join_time_sh.isoformat() if join_time_sh else None
            },
            "request_id": g.request_id
        })

    except ValidationError as e:
        current_app.request_logger.error(
            f"❌ 学生基本信息查询请求参数验证失败：{e.errors()}",
            extra={'request_id': g.request_id}
        )
        return jsonify({
            "status": "error",
            "message": "请求参数错误，请检查学生学号",
            "errors": e.errors(),
            "request_id": g.request_id
        }), 400

    except Exception as e:
        current_app.request_logger.error(
            f"❌ 学生基本信息查询接口处理失败：{str(e)}",
            extra={'request_id': g.request_id},
            exc_info=True
        )
        return jsonify({
            "status": "error",
            "message": str(e),
            "request_id": g.request_id
        }), 500

    finally:
        if db_session:
            try:
                run_async_task(db_session.close())
                current_app.request_logger.info(
                    f"✅ 学生 {student_no} 基本信息查询数据库会话已关闭",
                    extra={'request_id': g.request_id}
                )
            except Exception as close_err:
                current_app.request_logger.warning(
                    f"⚠️  关闭学生基本信息查询数据库会话失败：{str(close_err)}",
                    extra={'request_id': g.request_id}
                )

        if db_session_generator:
            try:
                run_async_task(db_session_generator.aclose())
            except Exception as aclose_err:
                pass




# **************************************************************
# **************************************************************
# **************************************************************




# -------------------------- 查询我的班级接口 --------------------------
class TeacherNoParam(BaseModel):  # 复用定义
    teacher_no: str

    @field_validator('teacher_no')
    def validate_teacher_no(cls, v):
        clean_no = v.strip()
        if not clean_no:
            raise ValueError("教师唯一标识（teacher_no）不能为空或仅含空格")
        return clean_no


@teacher_student_bp.route('/my-classes', methods=['GET'])
def get_my_classes():
    db_session_generator = None
    db_session = None

    try:
        param_data = {"teacher_no": request.args.get('teacher_no', '')}
        input_param = TeacherNoParam(**param_data)
        teacher_no = input_param.teacher_no

        current_app.request_logger.info(
            f"📥 收到我的班级列表查询请求 - 教师：{teacher_no}",
            extra={'request_id': g.request_id}
        )

        db_session_generator = get_db()
        db_session = run_async_task(db_session_generator.__anext__())

        # 查询教师关联的class_id（仅关联未删除的班级）
        query_relation = select(TeacherCourseClassRelations.class_id).filter(
            TeacherCourseClassRelations.teacher_no == teacher_no
        )
        relation_result = run_async_task(db_session.execute(query_relation))
        class_ids = relation_result.scalars().all()

        if not class_ids:
            current_app.request_logger.info(
                f"ℹ️ 教师 {teacher_no} 暂无创建班级",
                extra={'request_id': g.request_id}
            )
            return jsonify({
                "status": "success",
                "message": "暂无创建班级",
                "data": {"class_list": []},
                "request_id": g.request_id
            })

        # 查询班级详情（仅查询未删除的班级）
        query_classes = select(CourseClasses).filter(
            and_(
                CourseClasses.class_id.in_(class_ids),
                CourseClasses.is_active == True  # 增加逻辑状态过滤：仅未删除的班级
            )
        ).order_by(CourseClasses.created_at.desc())
        classes_result = run_async_task(db_session.execute(query_classes))
        class_records = classes_result.scalars().all()

        # 格式化数据
        class_list = []
        shanghai_tz = pytz.timezone("Asia/Shanghai")
        for record in class_records:
            expired_at_sh = record.expired_at.astimezone(shanghai_tz) if record.expired_at else None
            created_at_sh = record.created_at.astimezone(shanghai_tz) if record.created_at else None

            class_list.append({
                "class_name": record.class_name,
                "invite_code": record.invite_code,
                "expired_at": expired_at_sh.isoformat() if expired_at_sh else None,
                "created_at": created_at_sh.isoformat() if created_at_sh else None,
                "is_active": record.is_active
            })

        current_app.request_logger.info(
            f"✅ 教师 {teacher_no} 班级列表查询完成 - 共{len(class_list)}个有效班级",
            extra={'request_id': g.request_id}
        )

        return jsonify({
            "status": "success",
            "message": "班级列表查询成功（仅显示未删除的班级）",
            "data": {"class_list": class_list},
            "request_id": g.request_id
        })

    except ValidationError as e:
        current_app.request_logger.error(
            f"❌ 我的班级列表请求参数验证失败：{e.errors()}",
            extra={'request_id': g.request_id}
        )
        return jsonify({
            "status": "error",
            "message": "请求参数错误，请检查教师唯一标识",
            "errors": e.errors(),
            "request_id": g.request_id
        }), 400

    except Exception as e:
        current_app.request_logger.error(
            f"❌ 我的班级列表接口处理失败：{str(e)}",
            extra={'request_id': g.request_id},
            exc_info=True
        )
        return jsonify({
            "status": "error",
            "message": f"服务器错误：{str(e)}（如需帮助，请提供request_id）",
            "request_id": g.request_id
        }), 500

    finally:
        if db_session:
            try:
                run_async_task(db_session.close())
                current_app.request_logger.info(
                    f"✅ 教师 {teacher_no} 班级列表查询数据库会话已关闭",
                    extra={'request_id': g.request_id}
                )
            except Exception as close_err:
                current_app.request_logger.warning(
                    f"⚠️  关闭班级列表查询数据库会话失败：{str(close_err)}",
                    extra={'request_id': g.request_id}
                )

        if db_session_generator:
            try:
                run_async_task(db_session_generator.aclose())
            except Exception as aclose_err:
                pass





# **************************************************************
# **************************************************************
# **************************************************************




# -------------------------- 查询班级学生列表接口 --------------------------
class ClassNameParam(BaseModel):  # 复用定义
    class_name: str

    @field_validator('class_name')
    def validate_class_name(cls, v):
        clean_name = v.strip()
        if not clean_name:
            raise ValueError("班级名称（class_name）不能为空或仅含空格")
        return clean_name


@teacher_student_bp.route('/class-students', methods=['GET'])
def get_class_students():
    db_session_generator = None
    db_session = None

    try:
        param_data = {"class_name": request.args.get('class_name', '')}
        input_param = ClassNameParam(**param_data)
        class_name = input_param.class_name

        current_app.request_logger.info(
            f"📥 收到班级学生列表查询请求 - 班级名称：{class_name}",
            extra={'request_id': g.request_id}
        )

        db_session_generator = get_db()
        db_session = run_async_task(db_session_generator.__anext__())

        # 查询class_id（仅查询未删除的班级）
        query_class = select(CourseClasses).filter(
            and_(
                CourseClasses.class_name == class_name,
                CourseClasses.is_active == True  # 增加逻辑状态过滤：仅未删除的班级
            )
        )
        class_result = run_async_task(db_session.execute(query_class))
        course_class = class_result.scalars().first()
        if not course_class:
            # 检查是否是已删除的班级
            query_deleted_class = select(CourseClasses).filter(CourseClasses.class_name == class_name)
            deleted_class = run_async_task(db_session.execute(query_deleted_class)).scalars().first()
            if deleted_class:
                raise Exception(f"班级「{class_name}」已被删除，无法查询学生列表")
            else:
                raise Exception(f"班级「{class_name}」不存在")
        class_id = course_class.class_id

        # 查询学生关联记录
        query_student_relation = select(StudentCourseClassRelations).filter(
            StudentCourseClassRelations.class_id == class_id
        ).order_by(StudentCourseClassRelations.join_time.desc())
        student_relation_result = run_async_task(db_session.execute(query_student_relation))
        student_relations = student_relation_result.scalars().all()

        if not student_relations:
            current_app.request_logger.info(
                f"ℹ️ 班级 {class_name} 暂无学生",
                extra={'request_id': g.request_id}
            )
            return jsonify({
                "status": "success",
                "message": "该班级暂无学生",
                "data": {"student_list": []},
                "request_id": g.request_id
            })

        student_nos = [relation.student_no for relation in student_relations]

        query_question_counts = select(
            StudentKnowledgeCount.student_no,
            func.coalesce(func.sum(StudentKnowledgeCount.question_count), 0).label('question_count')
        ).filter(
            StudentKnowledgeCount.student_no.in_(student_nos)
        ).group_by(StudentKnowledgeCount.student_no)
        question_count_map = {
            record.student_no: int(record.question_count or 0)
            for record in run_async_task(db_session.execute(query_question_counts)).all()
        }

        query_login_counts = select(
            StudentTimestamp.student_no,
            func.count(StudentTimestamp.last_login_time).label('login_count')
        ).filter(
            StudentTimestamp.student_no.in_(student_nos)
        ).group_by(StudentTimestamp.student_no)
        login_count_map = {
            record.student_no: int(record.login_count or 0)
            for record in run_async_task(db_session.execute(query_login_counts)).all()
        }

        query_practice_counts = select(
            StudentCodeAnalysis.student_no,
            func.count(StudentCodeAnalysis.update_time).label('practice_count')
        ).filter(
            StudentCodeAnalysis.student_no.in_(student_nos)
        ).group_by(StudentCodeAnalysis.student_no)
        practice_count_map = {
            record.student_no: int(record.practice_count or 0)
            for record in run_async_task(db_session.execute(query_practice_counts)).all()
        }

        # 格式化学生列表
        student_list = []
        shanghai_tz = pytz.timezone("Asia/Shanghai")
        for relation in student_relations:
            query_user = select(User.phone, User.nickname).filter(
                User.phone == relation.student_no
            )
            user_result = run_async_task(db_session.execute(query_user))
            user_info = user_result.first()  # 返回 (phone, nickname) 元组

            join_time_sh = relation.join_time.astimezone(shanghai_tz) if relation.join_time else None

            # 安全处理：如果 user_info 存在，取第二个字段（nickname），否则显示未知姓名
            student_name = user_info.nickname if (user_info and user_info.nickname) else "未知姓名"

            student_list.append({
                "student_no": relation.student_no,
                "student_name": student_name,
                "join_time": join_time_sh.isoformat() if join_time_sh else None,
                "question_count": question_count_map.get(relation.student_no, 0),
                "login_count": login_count_map.get(relation.student_no, 0),
                "practice_count": practice_count_map.get(relation.student_no, 0)
            })

        current_app.request_logger.info(
            f"✅ 班级 {class_name} 学生列表查询完成 - 共{len(student_list)}名学生",
            extra={'request_id': g.request_id}
        )

        return jsonify({
            "status": "success",
            "message": "学生列表查询成功",
            "data": {"student_list": student_list},
            "request_id": g.request_id
        })

    except ValidationError as e:
        current_app.request_logger.error(
            f"❌ 班级学生列表请求参数验证失败：{e.errors()}",
            extra={'request_id': g.request_id}
        )
        return jsonify({
            "status": "error",
            "message": "请求参数错误，请检查班级名称",
            "errors": e.errors(),
            "request_id": g.request_id
        }), 400

    except Exception as e:
        current_app.request_logger.error(
            f"❌ 班级学生列表接口处理失败：{str(e)}",
            extra={'request_id': g.request_id},
            exc_info=True
        )
        return jsonify({
            "status": "error",
            "message": str(e),
            "request_id": g.request_id
        }), 500

    finally:
        if db_session:
            try:
                run_async_task(db_session.close())
                current_app.request_logger.info(
                    f"✅ 班级 {class_name} 学生列表查询数据库会话已关闭",
                    extra={'request_id': g.request_id}
                )
            except Exception as close_err:
                current_app.request_logger.warning(
                    f"⚠️  关闭班级学生列表查询数据库会话失败：{str(close_err)}",
                    extra={'request_id': g.request_id}
                )

        if db_session_generator:
            try:
                run_async_task(db_session_generator.aclose())
            except Exception as aclose_err:
                pass




# **************************************************************
# **************************************************************
# **************************************************************




# -------------------------- 移除班级学生接口 --------------------------
class RemoveStudentParam(BaseModel):
    class_name: str
    student_no: str
    teacher_no: str

    @field_validator('class_name')
    def validate_class_name(cls, v):
        clean_name = v.strip()
        if not clean_name:
            raise ValueError("班级名称（class_name）不能为空或仅含空格")
        return clean_name

    @field_validator('student_no')
    def validate_student_no(cls, v):
        clean_no = v.strip()
        if not clean_no:
            raise ValueError("学生唯一标识（student_no）不能为空或仅含空格")
        return clean_no

    @field_validator('teacher_no')
    def validate_teacher_no(cls, v):
        clean_no = v.strip()
        if not clean_no:
            raise ValueError("教师唯一标识（teacher_no）不能为空或仅含空格")
        return clean_no


@teacher_student_bp.route('/remove-student', methods=['POST', 'OPTIONS'])
def remove_class_student():
    """
    移除班级学生接口（URL：/api/teacher-student/remove-student）
    核心功能：教师将指定学生从班级中移除（删除学生班级关联关系）
    请求方式：POST
    请求体：{"class_name": "班级名称", "student_no": "学生学号", "teacher_no": "教师工号"}
    响应格式：JSON（包含状态、提示信息、请求ID）
    """
    if request.method == "OPTIONS":
        response = jsonify({})
        response.headers.add("Access-Control-Allow-Origin", "*")
        response.headers.add("Access-Control-Allow-Headers", "*")
        response.headers.add("Access-Control-Allow-Methods", "*")
        response.headers.add("Access-Control-Max-Age", "3600")
        return response

    db_session_generator = None
    db_session = None

    try:
        input_data = RemoveStudentParam(**request.json)
        class_name = input_data.class_name
        student_no = input_data.student_no
        teacher_no = input_data.teacher_no

        current_app.request_logger.info(
            f"📥 收到移除班级学生请求 - 教师：{teacher_no}，班级：{class_name}，学生：{student_no}",
            extra={'request_id': g.request_id}
        )

        db_session_generator = get_db()
        db_session = run_async_task(db_session_generator.__anext__())

        # 查询class_id（仅查询未删除的班级）
        query_class = select(CourseClasses).filter(
            and_(
                CourseClasses.class_name == class_name,
                CourseClasses.is_active == True  # 增加逻辑状态过滤：仅未删除的班级
            )
        )
        class_result = run_async_task(db_session.execute(query_class))
        course_class = class_result.scalars().first()
        if not course_class:
            # 检查是否是已删除的班级
            query_deleted_class = select(CourseClasses).filter(CourseClasses.class_name == class_name)
            deleted_class = run_async_task(db_session.execute(query_deleted_class)).scalars().first()
            if deleted_class:
                raise Exception(f"班级「{class_name}」已被删除，无法执行学生移除操作")
            else:
                raise Exception(f"班级「{class_name}」不存在")
        class_id = course_class.class_id

        # 校验教师归属权
        query_teacher_relation = select(TeacherCourseClassRelations).filter(
            and_(
                TeacherCourseClassRelations.teacher_no == teacher_no,
                TeacherCourseClassRelations.class_id == class_id
            )
        )
        teacher_relation_result = run_async_task(db_session.execute(query_teacher_relation))
        teacher_relation = teacher_relation_result.scalars().first()
        if not teacher_relation:
            raise Exception(f"教师「{teacher_no}」不是班级「{class_name}」的创建者，无权限操作")

        # 校验学生是否在班级
        query_student_relation = select(StudentCourseClassRelations).filter(
            and_(
                StudentCourseClassRelations.student_no == student_no,
                StudentCourseClassRelations.class_id == class_id
            )
        )
        student_relation_result = run_async_task(db_session.execute(query_student_relation))
        student_relation = student_relation_result.scalars().first()
        if not student_relation:
            raise Exception(f"学生「{student_no}」不在班级「{class_name}」中")

        # 移除关联记录
        run_async_task(db_session.delete(student_relation))
        run_async_task(db_session.commit())

        current_app.request_logger.info(
            f"🎉 移除学生成功 - 教师：{teacher_no}，班级：{class_name}，学生：{student_no}",
            extra={'request_id': g.request_id}
        )

        return jsonify({
            "status": "success",
            "message": "学生移除成功",
            "request_id": g.request_id
        })

    except ValidationError as e:
        current_app.request_logger.error(
            f"❌ 移除学生请求参数验证失败：{e.errors()}",
            extra={'request_id': g.request_id}
        )
        return jsonify({
            "status": "error",
            "message": "请求参数错误，请检查字段合法性",
            "errors": e.errors(),
            "request_id": g.request_id
        }), 400

    except Exception as e:
        current_app.request_logger.error(
            f"❌ 移除学生接口处理失败：{str(e)}",
            extra={'request_id': g.request_id},
            exc_info=True
        )
        return jsonify({
            "status": "error",
            "message": str(e),
            "request_id": g.request_id
        }), 500

    finally:
        if db_session:
            try:
                run_async_task(db_session.close())
                current_app.request_logger.info(
                    "✅ 移除学生数据库会话已关闭",
                    extra={'request_id': g.request_id}
                )
            except Exception as close_err:
                current_app.request_logger.warning(
                    f"⚠️  关闭移除学生数据库会话失败：{str(close_err)}",
                    extra={'request_id': g.request_id}
                )

        if db_session_generator:
            try:
                run_async_task(db_session_generator.aclose())
            except Exception as aclose_err:
                pass




# **************************************************************
# **************************************************************
# **************************************************************




# -------------------------- 删除班级接口 --------------------------
class DeleteClassParam(BaseModel):
    """删除班级接口POST请求参数验证模型"""
    class_name: str
    teacher_no: str

    @field_validator('class_name')
    def validate_class_name(cls, v):
        clean_name = v.strip()
        if not clean_name:
            raise ValueError("班级名称（class_name）不能为空或仅含空格")
        return clean_name

    @field_validator('teacher_no')
    def validate_teacher_no(cls, v):
        clean_no = v.strip()
        if not clean_no:
            raise ValueError("教师唯一标识（teacher_no）不能为空或仅含空格")
        return clean_no


@teacher_student_bp.route('/delete-class', methods=['POST', 'OPTIONS'])
def delete_class():
    """
    逻辑删除班级接口（URL：/api/stu-tea/delete-class）
    核心功能：教师逻辑删除自己创建的班级（设置is_active=False）
    请求方式：POST
    请求体：{"class_name": "班级名称", "teacher_no": "教师唯一标识"}
    响应格式：JSON（包含状态、提示信息、请求ID）
    """
    if request.method == "OPTIONS":
        response = jsonify({})
        response.headers.add("Access-Control-Allow-Origin", "*")
        response.headers.add("Access-Control-Allow-Headers", "*")
        response.headers.add("Access-Control-Allow-Methods", "*")
        response.headers.add("Access-Control-Max-Age", "3600")
        return response

    db_session_generator = None
    db_session = None

    try:
        # 1. 验证请求参数
        input_data = DeleteClassParam(**request.json)
        class_name = input_data.class_name
        teacher_no = input_data.teacher_no

        # 2. 记录请求日志
        current_app.request_logger.info(
            f"📥 收到逻辑删除班级请求 - 教师：{teacher_no}，班级：{class_name}",
            extra={'request_id': g.request_id}
        )

        # 3. 获取数据库异步会话
        db_session_generator = get_db()
        db_session = run_async_task(db_session_generator.__anext__())

        # 4. 按班级名称查询班级信息（仅查询未删除的班级）
        query_class = select(CourseClasses).filter(
            and_(
                CourseClasses.class_name == class_name,
                CourseClasses.is_active == True  # 增加逻辑状态过滤：仅未删除的班级
            )
        )
        class_result = run_async_task(db_session.execute(query_class))
        course_class = class_result.scalars().first()
        if not course_class:
            # 检查是否是已删除的班级
            query_deleted_class = select(CourseClasses).filter(CourseClasses.class_name == class_name)
            deleted_class = run_async_task(db_session.execute(query_deleted_class)).scalars().first()
            if deleted_class:
                raise Exception(f"班级「{class_name}」已被删除，无需重复操作")
            else:
                raise Exception(f"班级「{class_name}」不存在")

        # 5. 校验教师归属权（确认教师是班级创建者）
        query_teacher_relation = select(TeacherCourseClassRelations).filter(
            and_(
                TeacherCourseClassRelations.teacher_no == teacher_no,
                TeacherCourseClassRelations.class_id == course_class.class_id
            )
        )
        teacher_relation_result = run_async_task(db_session.execute(query_teacher_relation))
        teacher_relation = teacher_relation_result.scalars().first()
        if not teacher_relation:
            raise Exception(f"教师「{teacher_no}」不是班级「{class_name}」的创建者，无权限操作")

        # 6. 逻辑删除：设置is_active=False，更新修改时间
        course_class.is_active = False

        # 7. 提交事务
        run_async_task(db_session.commit())

        current_app.request_logger.info(
            f"🎉 逻辑删除班级成功 - 教师：{teacher_no}，班级：{class_name}",
            extra={'request_id': g.request_id}
        )

        # 8. 返回响应
        return jsonify({
            "status": "success",
            "message": "班级逻辑删除成功，已无法查询和操作该班级",
            "request_id": g.request_id
        })

    except ValidationError as e:
        current_app.request_logger.error(
            f"❌ 删除班级请求参数验证失败：{e.errors()}",
            extra={'request_id': g.request_id}
        )
        return jsonify({
            "status": "error",
            "message": "请求参数错误，请检查字段合法性",
            "errors": e.errors(),
            "request_id": g.request_id
        }), 400

    except Exception as e:
        current_app.request_logger.error(
            f"❌ 删除班级接口处理失败：{str(e)}",
            extra={'request_id': g.request_id},
            exc_info=True
        )
        return jsonify({
            "status": "error",
            "message": str(e),
            "request_id": g.request_id
        }), 500

    finally:
        # 资源清理
        if db_session:
            try:
                run_async_task(db_session.close())
                current_app.request_logger.info(
                    "✅ 删除班级数据库会话已关闭",
                    extra={'request_id': g.request_id}
                )
            except Exception as close_err:
                current_app.request_logger.warning(
                    f"⚠️  关闭删除班级数据库会话失败：{str(close_err)}",
                    extra={'request_id': g.request_id}
                )

        if db_session_generator:
            try:
                run_async_task(db_session_generator.aclose())
            except Exception as aclose_err:
                pass





# **************************************************************
# **************************************************************
# **************************************************************




# -------------------------- 学生加入班级接口 --------------------------
class InviteCodeJoinParam(BaseModel):
    """邀请码加入班级接口POST请求参数验证模型"""
    student_no: str  # 学生编号（对应users.phone）
    invite_code: str  # 班级邀请码

    @field_validator('student_no')
    def validate_student_no(cls, v):
        """学生编号校验：去除前后空白后不可为空"""
        if not v.strip():
            raise ValueError("学生编号（student_no）不能为空或仅含空格")
        return v

    @field_validator('invite_code')
    def validate_invite_code(cls, v):
        """邀请码校验：去除前后空白后不可为空"""
        if not v.strip():
            raise ValueError("班级邀请码（invite_code）不能为空或仅含空格")
        return v



@teacher_student_bp.route('/join-class', methods=['POST', 'OPTIONS'])
def join_class_by_invite_code():
    """
    输入邀请码加入班级接口（URL：/interaction/join-class）
    核心功能：学生凭邀请码加入班级（仅能加入一个），校验邀请码有效性和学生状态
    请求方式：POST
    请求体：{"student_no": "学生手机号", "invite_code": "班级邀请码"}
    响应格式：JSON（仅返回班级名称）
    """
    if request.method == "OPTIONS":
        response = jsonify({})
        response.headers.add("Access-Control-Allow-Origin", "*")
        response.headers.add("Access-Control-Allow-Headers", "*")
        response.headers.add("Access-Control-Allow-Methods", "*")
        response.headers.add("Access-Control-Max-Age", "3600")
        return response

    db_session_generator = None
    db_session = None

    try:
        # 1. 验证请求体参数（无修改）
        input_data = InviteCodeJoinParam(**request.json)
        student_no = input_data.student_no.strip()
        invite_code = input_data.invite_code.strip()

        # 2. 记录请求日志（无修改）
        current_app.request_logger.info(
            f"📥 收到加入班级请求 - 学生：{student_no}，邀请码：{invite_code}",
            extra={'request_id': g.request_id}
        )

        # 3. 获取数据库异步会话（无修改）
        db_session_generator = get_db()
        db_session = run_async_task(db_session_generator.__anext__())

        # 4. 校验邀请码有效性（已包含is_active=True过滤）
        current_utc_time = datetime.now(pytz.UTC)
        query_course = select(CourseClasses).filter(
            CourseClasses.invite_code == invite_code,
            CourseClasses.is_active == True  # 班级必须启用（未删除）
        )
        course_result = run_async_task(db_session.execute(query_course))
        course_class = course_result.scalars().first()

        # 4.1 邀请码对应班级不存在（无修改）
        if not course_class:
            # 检查是否是已删除的班级
            query_deleted_class = select(CourseClasses).filter(CourseClasses.invite_code == invite_code)
            deleted_class = run_async_task(db_session.execute(query_deleted_class)).scalars().first()
            if deleted_class:
                current_app.request_logger.warning(
                    f"⚠️  学生 {student_no} 加入班级失败：邀请码 {invite_code} 对应的班级已被删除",
                    extra={'request_id': g.request_id}
                )
                return jsonify({
                    "status": "error",
                    "message": "该邀请码对应的班级已被删除，无法加入",
                    "request_id": g.request_id
                }), 400
            else:
                current_app.request_logger.warning(
                    f"⚠️  学生 {student_no} 加入班级失败：邀请码 {invite_code} 无效",
                    extra={'request_id': g.request_id}
                )
                return jsonify({
                    "status": "error",
                    "message": "邀请码无效，请检查输入是否正确",
                    "request_id": g.request_id
                }), 400

        # 4.2 邀请码已过期（无修改）
        if course_class.expired_at and current_utc_time > course_class.expired_at:
            current_app.request_logger.warning(
                f"⚠️  学生 {student_no} 加入班级失败：邀请码 {invite_code} 已过期",
                extra={'request_id': g.request_id}
            )
            return jsonify({
                "status": "error",
                "message": "邀请码已过期，无法加入班级",
                "request_id": g.request_id
            }), 400

        # 5. 校验学生是否已加入其他班级（无修改）
        query_student_relation = select(StudentCourseClassRelations).filter(
            StudentCourseClassRelations.student_no == student_no
        )
        relation_result = run_async_task(db_session.execute(query_student_relation))
        existing_relation = relation_result.scalars().first()

        if existing_relation:
            # 检查已加入的班级是否已被删除
            query_existing_class = select(CourseClasses).filter(
                and_(
                    CourseClasses.class_id == existing_relation.class_id,
                    CourseClasses.is_active == True
                )
            )
            existing_valid_class = run_async_task(db_session.execute(query_existing_class)).scalars().first()
            if existing_valid_class:
                current_app.request_logger.warning(
                    f"⚠️  学生 {student_no} 加入班级失败：已加入其他班级（class_id：{existing_relation.class_id}）",
                    extra={'request_id': g.request_id}
                )
                return jsonify({
                    "status": "error",
                    "message": "您已加入其他班级，无法重复加入",
                    "request_id": g.request_id
                }), 400
            else:
                # 已加入的班级已被删除，允许重新加入
                current_app.request_logger.info(
                    f"ℹ️  学生 {student_no} 已加入的班级已被删除，允许重新加入",
                    extra={'request_id': g.request_id}
                )
                # 删除已失效的关联记录
                run_async_task(db_session.delete(existing_relation))
                run_async_task(db_session.flush())

        # 6. 建立学生与班级的关联（无修改）
        new_relation = StudentCourseClassRelations(
            student_no=student_no,
            class_id=course_class.class_id,
            join_time=current_utc_time  # 加入时间（UTC时区）
        )
        db_session.add(new_relation)
        run_async_task(db_session.commit())

        current_app.request_logger.info(
            f"✅ 学生 {student_no} 成功加入班级 - 班级名称：{course_class.class_name}",
            extra={'request_id': g.request_id}
        )

        # 核心修改：仅返回 class_name
        return jsonify({
            "status": "success",
            "message": "加入班级成功",
            "data": {"class_name": course_class.class_name},  # 仅保留班级名称
            "request_id": g.request_id
        })

    except ValidationError as e:
        # 异常处理（无修改）
        current_app.request_logger.error(
            f"❌ 加入班级请求参数验证失败：{e.errors()}",
            extra={'request_id': g.request_id}
        )
        return jsonify({
            "status": "error",
            "message": "请求参数错误，请检查学生编号和邀请码",
            "errors": e.errors(),
            "request_id": g.request_id
        }), 400

    except Exception as e:
        # 异常处理（无修改）
        current_app.request_logger.error(
            f"❌ 加入班级接口处理失败：{str(e)}",
            extra={'request_id': g.request_id},
            exc_info=True
        )
        return jsonify({
            "status": "error",
            "message": f"服务器错误：{str(e)}（如需帮助，请提供request_id）",
            "request_id": g.request_id
        }), 500

    finally:
        # 资源清理（无修改）
        if db_session:
            try:
                run_async_task(db_session.close())
                current_app.request_logger.info(
                    f"✅ 学生 {student_no} 加入班级数据库会话已关闭",
                    extra={'request_id': g.request_id}
                )
            except Exception as close_err:
                current_app.request_logger.warning(
                    f"⚠️  关闭加入班级数据库会话失败：{str(close_err)}",
                    extra={'request_id': g.request_id}
                )

        if db_session_generator:
            try:
                run_async_task(db_session_generator.aclose())
            except Exception as aclose_err:
                pass




# **************************************************************
# **************************************************************
# **************************************************************



# -------------------------- 学生查看我的班级接口 --------------------------
class StudentQueryClassParam(BaseModel):
    """查看我的班级接口GET请求参数验证模型"""
    student_no: str  # 学生编号（对应users.phone）

    @field_validator('student_no')
    def validate_student_no(cls, v):
        """学生编号校验：去除前后空白后不可为空"""
        if not v.strip():
            raise ValueError("学生编号（student_no）不能为空或仅含空格")
        return v


@teacher_student_bp.route('/my-class', methods=['GET'])
def get_my_class():
    """
    查看我的班级接口（URL：/interaction/my-class）
    核心功能：学生查询已加入的班级信息（仅一个），自动通过学生编号识别
    请求方式：GET
    请求参数：student_no（查询字符串参数，学生手机号）
    响应格式：JSON（返回班级名称、加入时间、老师名字）
    """
    db_session_generator = None
    db_session = None

    try:
        # 1. 验证请求参数（无修改）
        param_data = {"student_no": request.args.get('student_no', '')}
        input_param = StudentQueryClassParam(**param_data)
        student_no = input_param.student_no.strip()

        # 2. 记录请求日志（无修改）
        current_app.request_logger.info(
            f"📥 收到查看我的班级请求 - 学生：{student_no}",
            extra={'request_id': g.request_id}
        )

        # 3. 获取数据库异步会话（无修改）
        db_session_generator = get_db()
        db_session = run_async_task(db_session_generator.__anext__())

        # 4. 查询学生-班级关联记录（无修改）
        query_relation = select(StudentCourseClassRelations).filter(
            StudentCourseClassRelations.student_no == student_no
        )
        relation_result = run_async_task(db_session.execute(query_relation))
        student_relation = relation_result.scalars().first()

        # 4.1 未加入任何班级（无修改）
        if not student_relation:
            current_app.request_logger.info(
                f"ℹ️  学生 {student_no} 未加入任何班级",
                extra={'request_id': g.request_id}
            )
            return jsonify({
                "status": "success",
                "message": "未加入任何班级",
                "data": {},  # 无数据返回空对象
                "request_id": g.request_id
            })

        # 5. 查询班级详情（增加is_active=True过滤）
        query_course = select(CourseClasses).filter(
            and_(
                CourseClasses.class_id == student_relation.class_id,
                CourseClasses.is_active == True  # 仅查询未删除的班级
            )
        )
        course_result = run_async_task(db_session.execute(query_course))
        course_class = course_result.scalars().first()

        if not course_class:
            # 班级已被删除，提示学生并清理无效关联记录
            run_async_task(db_session.delete(student_relation))
            run_async_task(db_session.commit())
            current_app.request_logger.warning(
                f"⚠️  学生 {student_no} 所在班级已被删除，已清理关联记录",
                extra={'request_id': g.request_id}
            )
            return jsonify({
                "status": "success",
                "message": "您所在的班级已被删除，请重新加入其他班级",
                "data": {},
                "request_id": g.request_id
            })

        # 6. 查询班级对应的单个老师姓名（一个班级仅一个老师）
        teacher_name = "暂无老师"  # 默认值
        if course_class:
            # 6.1 查询班级关联的教师-班级记录（取第一条）
            query_teacher_relation = select(TeacherCourseClassRelations).filter(
                TeacherCourseClassRelations.class_id == course_class.class_id
            ).limit(1)
            teacher_relation_result = run_async_task(db_session.execute(query_teacher_relation))
            teacher_relation = teacher_relation_result.scalars().first()

            # 6.2 若存在关联记录，查询对应的老师姓名
            if teacher_relation:
                query_teacher = select(Teacher.teacher_name).filter(
                    Teacher.phone == teacher_relation.teacher_no  # 关联Teacher表主键phone
                )
                teacher_result = run_async_task(db_session.execute(query_teacher))
                teacher_name_raw = teacher_result.scalars().first()
                # 若老师姓名不为空，替换默认值
                if teacher_name_raw and teacher_name_raw.strip():
                    teacher_name = teacher_name_raw.strip()

        # 7. 格式化加入时间（无修改）
        shanghai_tz = pytz.timezone("Asia/Shanghai")
        join_time_sh = student_relation.join_time.astimezone(shanghai_tz)

        current_app.request_logger.info(
            f"✅ 学生 {student_no} 班级信息查询完成 - 班级名称：{course_class.class_name}，老师：{teacher_name}",
            extra={'request_id': g.request_id}
        )

        # 8. 响应字段：班级名称、加入时间、老师姓名
        return jsonify({
            "status": "success",
            "message": "班级信息查询成功",
            "data": {
                "class_name": course_class.class_name,
                "join_time": join_time_sh.isoformat(),  # 上海时区ISO格式
                "teacher_name": teacher_name  # 单个老师姓名
            },
            "request_id": g.request_id
        })

    except ValidationError as e:
        # 异常处理（无修改）
        current_app.request_logger.error(
            f"❌ 查看我的班级请求参数验证失败：{e.errors()}",
            extra={'request_id': g.request_id}
        )
        return jsonify({
            "status": "error",
            "message": "请求参数错误，请检查学生编号",
            "errors": e.errors(),
            "request_id": g.request_id
        }), 400

    except Exception as e:
        # 异常处理（无修改）
        current_app.request_logger.error(
            f"❌ 查看我的班级接口处理失败：{str(e)}",
            extra={'request_id': g.request_id},
            exc_info=True
        )
        return jsonify({
            "status": "error",
            "message": f"服务器错误：{str(e)}（如需帮助，请提供request_id）",
            "request_id": g.request_id
        }), 500

    finally:
        # 资源清理（无修改）
        if db_session:
            try:
                run_async_task(db_session.close())
                current_app.request_logger.info(
                    f"✅ 学生 {student_no} 查看班级数据库会话已关闭",
                    extra={'request_id': g.request_id}
                )
            except Exception as close_err:
                current_app.request_logger.warning(
                    f"⚠️  关闭查看班级数据库会话失败：{str(close_err)}",
                    extra={'request_id': g.request_id}
                )

        if db_session_generator:
            try:
                run_async_task(db_session_generator.aclose())
            except Exception as aclose_err:
                pass




# **************************************************************
# **************************************************************
# **************************************************************





# -------------------------- 班级知识点统计接口 --------------------------
# 复用 ClassNameParam 参数模型（已在前面定义）


@teacher_student_bp.route('/class-knowledge-summary', methods=['GET'])
def get_class_knowledge_summary():
    """
    班级知识点提问次数统计接口（URL：/api/tea-stu/class-knowledge-summary）
    核心功能：根据班级名称查询该班级所有学生对各知识点的提问总次数（按知识点分组求和）
    请求方式：GET
    请求参数：class_name（查询字符串参数，班级名称）
    响应格式：JSON（包含状态、提示信息、知识点统计列表、请求ID）
    统计列表结构：[{"knowledge_name": "知识点名称", "total_question_count": 总提问次数}, ...]
    """
    db_session_generator = None
    db_session = None

    try:
        # 1. 验证请求参数：复用已有ClassNameParam模型
        param_data = {"class_name": request.args.get('class_name', '')}
        input_param = ClassNameParam(**param_data)
        class_name = input_param.class_name

        # 2. 记录请求接收日志
        current_app.request_logger.info(
            f"📥 收到班级知识点提问统计请求 - 班级名称：{class_name}",
            extra={'request_id': g.request_id}
        )

        # 3. 获取数据库异步会话
        db_session_generator = get_db()
        db_session = run_async_task(db_session_generator.__anext__())

        # 4. 查询班级信息（仅查询未删除的班级）
        query_class = select(CourseClasses).filter(
            and_(
                CourseClasses.class_name == class_name,
                CourseClasses.is_active == True
            )
        )
        class_result = run_async_task(db_session.execute(query_class))
        course_class = class_result.scalars().first()
        if not course_class:
            # 检查是否是已删除的班级
            query_deleted_class = select(CourseClasses).filter(CourseClasses.class_name == class_name)
            deleted_class = run_async_task(db_session.execute(query_deleted_class)).scalars().first()
            if deleted_class:
                raise Exception(f"班级「{class_name}」已被删除，无法查询知识点统计")
            else:
                raise Exception(f"班级「{class_name}」不存在")
        class_id = course_class.class_id

        # 5. 查询该班级下所有学生编号
        query_student_relation = select(StudentCourseClassRelations.student_no).filter(
            StudentCourseClassRelations.class_id == class_id
        )
        student_relation_result = run_async_task(db_session.execute(query_student_relation))
        student_nos = student_relation_result.scalars().all()

        if not student_nos:
            current_app.request_logger.info(
                f"ℹ️ 班级 {class_name} 暂无学生，知识点统计为空",
                extra={'request_id': g.request_id}
            )
            return jsonify({
                "status": "success",
                "message": "该班级暂无学生，知识点提问统计为空",
                "data": {"knowledge_summary": []},
                "request_id": g.request_id
            })

        # 6. 查询班级所有学生的知识点提问统计（关联多表+分组求和）
        query_knowledge = select(
            DictKnowledge.knowledge_name,
            func.sum(StudentKnowledgeCount.question_count).label('total_question_count')
        ).join(
            DictKnowledge,
            StudentKnowledgeCount.knowledge_id == DictKnowledge.knowledge_id
        ).filter(
            StudentKnowledgeCount.student_no.in_(student_nos)
        ).group_by(
            DictKnowledge.knowledge_name
        ).order_by(
            func.sum(StudentKnowledgeCount.question_count).desc()
        )

        knowledge_result = run_async_task(db_session.execute(query_knowledge))
        knowledge_records = knowledge_result.all()

        # 7. 格式化统计数据
        knowledge_summary = []
        for record in knowledge_records:
            knowledge_summary.append({
                "knowledge_name": record.knowledge_name,
                "total_question_count": record.total_question_count
            })

        current_app.request_logger.info(
            f"✅ 班级 {class_name} 知识点提问统计完成 - 共统计 {len(knowledge_summary)} 个知识点",
            extra={'request_id': g.request_id}
        )

        # 8. 返回成功响应
        return jsonify({
            "status": "success",
            "message": "班级知识点提问统计查询成功",
            "data": {"knowledge_summary": knowledge_summary},
            "request_id": g.request_id
        })

    except ValidationError as e:
        current_app.request_logger.error(
            f"❌ 班级知识点统计请求参数验证失败：{e.errors()}",
            extra={'request_id': g.request_id}
        )
        return jsonify({
            "status": "error",
            "message": "请求参数错误，请检查班级名称",
            "errors": e.errors(),
            "request_id": g.request_id
        }), 400

    except Exception as e:
        current_app.request_logger.error(
            f"❌ 班级知识点统计接口处理失败：{str(e)}",
            extra={'request_id': g.request_id},
            exc_info=True
        )
        return jsonify({
            "status": "error",
            "message": str(e),
            "request_id": g.request_id
        }), 500

    finally:
        # 资源清理
        if db_session:
            try:
                # 兼容class_name可能未定义的情况（参数验证失败时）
                class_name_val = locals().get('class_name', '未知班级')
                run_async_task(db_session.close())
                current_app.request_logger.info(
                    f"✅ 班级 {class_name_val} 知识点统计数据库会话已关闭",
                    extra={'request_id': g.request_id}
                )
            except Exception as close_err:
                current_app.request_logger.warning(
                    f"⚠️  关闭班级知识点统计数据库会话失败：{str(close_err)}",
                    extra={'request_id': g.request_id}
                )

        if db_session_generator:
            try:
                run_async_task(db_session_generator.aclose())
            except Exception as aclose_err:
                pass





# **************************************************************
# **************************************************************
# **************************************************************





# -------------------------- 班级登录统计接口 --------------------------
class ClassLoginStatsParam(BaseModel):
    """班级登录统计接口GET请求参数验证模型"""
    class_name: str
    start_time: str
    end_time: str

    @field_validator('class_name')
    def validate_class_name(cls, v):
        clean_name = v.strip()
        if not clean_name:
            raise ValueError("班级名称（class_name）不能为空或仅含空格")
        return clean_name

    @field_validator('start_time', 'end_time')
    def validate_time_format(cls, v):
        """仅验证时间格式，不做跨字段比较"""
        try:
            # 支持基础时间格式：YYYY-MM-DD HH:MM:SS（东八区）
            datetime.strptime(v, "%Y-%m-%d %H:%M:%S")
            return v
        except ValueError:
            raise ValueError(f"时间格式错误（{v}），请使用YYYY-MM-DD HH:MM:SS格式（如2025-12-01 00:00:00）")


@teacher_student_bp.route('/class-login-stats', methods=['GET'])
def get_class_login_stats():
    """
    班级学生登录统计接口（URL：/api/tea-stu/class-login-stats）
    核心功能：
    1. 按周一至周日维度统计指定时间段内班级每日登录人数（去重，不统计次数）
    请求方式：GET
    请求参数：
        - class_name：班级名称（必填）
        - start_time：开始时间（格式：YYYY-MM-DD HH:MM:SS，如2025-12-01 00:00:00）
        - end_time：结束时间（格式同上）
    响应格式：
    {
        "status": "success",
        "message": "班级登录统计查询成功",
        "data": {
            "daily_login_stats": [      # 按周一至周日统计（无登录为0）
                {"weekday": "周一", "login_count": 5},
                {"weekday": "周二", "login_count": 3},
                ...
                {"weekday": "周日", "login_count": 2}
            ]
        },
        "request_id": "xxx-xxx-xxx"
    }

    依旧时间戳：
        时间处理逻辑：
        前端传参：东八区(北京时间)字符串，格式YYYY-MM-DD HH:MM:SS（无时区）
        内部转换：绑定东八区时区→转UTC，适配数据库UTC存储的时间字段
        统计维度：按东八区周几统计（保证是用户感知的北京时间周几）
    """
    db_session_generator = None
    db_session = None

    try:
        # 1. 解析并验证基础参数（仅格式验证）
        param_data = {
            "class_name": request.args.get('class_name', ''),
            "start_time": request.args.get('start_time', ''),
            "end_time": request.args.get('end_time', '')
        }
        # 基础格式验证（单字段）
        input_param = ClassLoginStatsParam(**param_data)
        class_name = input_param.class_name
        start_time = input_param.start_time
        end_time = input_param.end_time

        # 2. 手动验证跨字段逻辑：结束时间 > 开始时间（避开ValidationInfo）
        tz_sh = pytz.timezone('Asia/Shanghai')
        try:
            # 解析为东八区时间并转换为UTC（适配数据库存储）
            start_dt = tz_sh.localize(datetime.strptime(start_time, "%Y-%m-%d %H:%M:%S")).astimezone(pytz.UTC)
            end_dt = tz_sh.localize(datetime.strptime(end_time, "%Y-%m-%d %H:%M:%S")).astimezone(pytz.UTC)
        except Exception as e:
            raise ValueError(f"时间解析失败：{str(e)}，请检查时间格式是否为YYYY-MM-DD HH:MM:SS")

        if end_dt <= start_dt:
            raise ValueError(f"结束时间（{end_time}）必须晚于开始时间（{start_time}）")

        # 3. 记录请求日志
        current_app.request_logger.info(
            f"📥 收到班级登录统计请求 - 班级：{class_name}，时间段：{start_time} 至 {end_time}",
            extra={'request_id': g.request_id}
        )

        # 4. 获取数据库异步会话
        db_session_generator = get_db()
        db_session = run_async_task(db_session_generator.__anext__())

        # 5. 查询班级信息（仅未删除的班级）
        query_class = select(CourseClasses).filter(
            and_(
                CourseClasses.class_name == class_name,
                CourseClasses.is_active == True
            )
        )
        class_result = run_async_task(db_session.execute(query_class))
        course_class = class_result.scalars().first()
        if not course_class:
            # 检查是否是已删除的班级
            query_deleted_class = select(CourseClasses).filter(CourseClasses.class_name == class_name)
            deleted_class = run_async_task(db_session.execute(query_deleted_class)).scalars().first()
            if deleted_class:
                raise Exception(f"班级「{class_name}」已被删除，无法查询登录统计")
            else:
                raise Exception(f"班级「{class_name}」不存在")
        class_id = course_class.class_id

        # 6. 查询该班级下所有学生编号
        query_student_relation = select(StudentCourseClassRelations.student_no).filter(
            StudentCourseClassRelations.class_id == class_id
        )
        student_relation_result = run_async_task(db_session.execute(query_student_relation))
        class_student_nos = student_relation_result.scalars().all()

        if not class_student_nos:
            current_app.request_logger.info(
                f"ℹ️ 班级 {class_name} 暂无学生，登录统计为空",
                extra={'request_id': g.request_id}
            )
            # 构造空的每日统计（仅保留daily_login_stats）
            empty_daily_stats = [
                {"weekday": "周一", "login_count": 0},
                {"weekday": "周二", "login_count": 0},
                {"weekday": "周三", "login_count": 0},
                {"weekday": "周四", "login_count": 0},
                {"weekday": "周五", "login_count": 0},
                {"weekday": "周六", "login_count": 0},
                {"weekday": "周日", "login_count": 0}
            ]
            return jsonify({
                "status": "success",
                "message": "该班级暂无学生，登录统计为空",
                "data": {"daily_login_stats": empty_daily_stats},  # 移除total_login_students
                "request_id": g.request_id
            })

        # 7. 按周一至周日统计每日登录人数（PostgreSQL：dow 0=周日，1=周一...6=周六）
        query_daily_login = select(
            extract('dow', StudentTimestamp.last_login_time).label('weekday_num'),
            func.count(func.distinct(StudentTimestamp.student_no)).label('login_count')
        ).filter(
            and_(
                StudentTimestamp.student_no.in_(class_student_nos),
                StudentTimestamp.last_login_time >= start_dt,
                StudentTimestamp.last_login_time <= end_dt
            )
        ).group_by('weekday_num')

        daily_login_result = run_async_task(db_session.execute(query_daily_login))
        daily_login_records = daily_login_result.all()

        # 构造周一至周日的统计结构（补全0）
        weekday_map = {1: "周一", 2: "周二", 3: "周三", 4: "周四", 5: "周五", 6: "周六", 0: "周日"}
        daily_stats_dict = {v: 0 for v in weekday_map.values()}  # 初始化所有周几为0

        # 填充有登录的周几数据
        for record in daily_login_records:
            weekday_num = int(record.weekday_num)
            weekday_name = weekday_map[weekday_num]
            daily_stats_dict[weekday_name] = record.login_count

        # 转换为有序列表（周一至周日）
        daily_login_stats = [
            {"weekday": "周一", "login_count": daily_stats_dict["周一"]},
            {"weekday": "周二", "login_count": daily_stats_dict["周二"]},
            {"weekday": "周三", "login_count": daily_stats_dict["周三"]},
            {"weekday": "周四", "login_count": daily_stats_dict["周四"]},
            {"weekday": "周五", "login_count": daily_stats_dict["周五"]},
            {"weekday": "周六", "login_count": daily_stats_dict["周六"]},
            {"weekday": "周日", "login_count": daily_stats_dict["周日"]}
        ]

        # 8. 日志记录成功（移除总人数相关描述）
        current_app.request_logger.info(
            f"✅ 班级 {class_name} 登录统计完成 - 时间段：{start_time} 至 {end_time}",
            extra={'request_id': g.request_id}
        )

        # 9. 返回成功响应（仅保留daily_login_stats）
        return jsonify({
            "status": "success",
            "message": "班级登录统计查询成功",
            "data": {"daily_login_stats": daily_login_stats},  # 移除total_login_students
            "request_id": g.request_id
        })

    except ValidationError as e:
        # 处理基础参数格式错误
        current_app.request_logger.error(
            f"❌ 班级登录统计请求参数验证失败：{e.errors()}",
            extra={'request_id': g.request_id}
        )
        return jsonify({
            "status": "error",
            "message": "请求参数错误，请检查字段合法性",
            "errors": e.errors(),
            "request_id": g.request_id
        }), 400

    except ValueError as e:
        # 处理手动验证的逻辑错误（如时间范围、解析失败）
        current_app.request_logger.error(
            f"❌ 班级登录统计参数逻辑错误：{str(e)}",
            extra={'request_id': g.request_id}
        )
        return jsonify({
            "status": "error",
            "message": str(e),
            "request_id": g.request_id
        }), 400

    except Exception as e:
        # 处理其他异常（数据库、业务逻辑）
        current_app.request_logger.error(
            f"❌ 班级登录统计接口处理失败：{str(e)}",
            extra={'request_id': g.request_id},
            exc_info=True
        )
        return jsonify({
            "status": "error",
            "message": str(e),
            "request_id": g.request_id
        }), 500

    finally:
        # 资源清理（兼容参数验证失败的边界情况）
        if db_session:
            try:
                class_name_val = locals().get('class_name', '未知班级')
                run_async_task(db_session.close())
                current_app.request_logger.info(
                    f"✅ 班级 {class_name_val} 登录统计数据库会话已关闭",
                    extra={'request_id': g.request_id}
                )
            except Exception as close_err:
                current_app.request_logger.warning(
                    f"⚠️  关闭班级登录统计数据库会话失败：{str(close_err)}",
                    extra={'request_id': g.request_id}
                )

        if db_session_generator:
            try:
                run_async_task(db_session_generator.aclose())
            except Exception as aclose_err:
                pass





# **************************************************************
# **************************************************************
# **************************************************************





# -------------------------- 查询学生代码分析报告接口 --------------------------
class StudentCodeAnalysisParam(BaseModel):
    """查询学生代码分析报告参数验证模型"""
    class_name: str
    student_no: str

    @field_validator('class_name')
    def validate_class_name(cls, v):
        clean_name = v.strip()
        if not clean_name:
            raise ValueError("班级名称（class_name）不能为空或仅含空格")
        return clean_name

    @field_validator('student_no')
    def validate_student_no(cls, v):
        clean_no = v.strip()
        if not clean_no:
            raise ValueError("学生编号（student_no）不能为空或仅含空格")
        return clean_no


@teacher_student_bp.route('/student-code-analysis', methods=['GET'])
def get_student_code_analysis():
    """
    查询指定班级下学生的所有代码分析报告
    URL：/api/tea-stu/student-code-analysis
    请求方式：GET
    请求参数：
        - class_name：班级名称（必填）
        - student_no：学生编号（必填，对应users表的phone字段）
    响应格式：
    {
        "status": "success",
        "message": "查询学生代码分析报告成功",
        "data": {
            "student_code_analysis": [
                {
                    "grade": 85,
                    "knowledge_mastery": "测试阶段：基础语法掌握",
                    "code_error": "测试阶段：无语法错误",
                    "evaluate_report": "测试阶段：代码逻辑完整",
                    "advice": "测试阶段：建议加强优化",
                    "update_time": "2025-12-01 10:30:00+08"
                },
                ...
            ]
        },
        "request_id": "xxx-xxx-xxx"
    }
    """
    db_session_generator = None
    db_session = None

    try:
        # 1. 解析并验证参数
        param_data = {
            "class_name": request.args.get('class_name', ''),
            "student_no": request.args.get('student_no', '')
        }
        input_param = StudentCodeAnalysisParam(**param_data)
        class_name = input_param.class_name
        student_no = input_param.student_no

        # 2. 记录请求日志
        current_app.request_logger.info(
            f"📥 收到学生代码分析报告查询请求 - 班级：{class_name}，学生编号：{student_no}",
            extra={'request_id': g.request_id}
        )

        # 3. 获取数据库异步会话
        db_session_generator = get_db()
        db_session = run_async_task(db_session_generator.__anext__())

        # 4. 查询班级信息（仅未删除的班级）
        query_class = select(CourseClasses).filter(
            and_(
                CourseClasses.class_name == class_name,
                CourseClasses.is_active == True
            )
        )
        class_result = run_async_task(db_session.execute(query_class))
        course_class = class_result.scalars().first()
        if not course_class:
            query_deleted_class = select(CourseClasses).filter(CourseClasses.class_name == class_name)
            deleted_class = run_async_task(db_session.execute(query_deleted_class)).scalars().first()
            if deleted_class:
                raise Exception(f"班级「{class_name}」已被删除，无法查询报告")
            else:
                raise Exception(f"班级「{class_name}」不存在")
        class_id = course_class.class_id

        # 5. 验证学生是否属于该班级
        query_student_relation = select(StudentCourseClassRelations).filter(
            and_(
                StudentCourseClassRelations.class_id == class_id,
                StudentCourseClassRelations.student_no == student_no
            )
        )
        student_relation_result = run_async_task(db_session.execute(query_student_relation))
        student_relation = student_relation_result.scalars().first()
        if not student_relation:
            raise Exception(f"学生「{student_no}」不属于班级「{class_name}」，无法查询报告")

        # 6. 查询该学生的所有代码分析报告（按更新时间降序）
        query_analysis = select(StudentCodeAnalysis).filter(
            StudentCodeAnalysis.student_no == student_no
        ).order_by(StudentCodeAnalysis.update_time.desc())  # 最新的报告排在前面
        analysis_result = run_async_task(db_session.execute(query_analysis))
        analysis_records = analysis_result.scalars().all()

        # 7. 格式化报告数据（转换为字典，时间转东八区字符串）
        tz_sh = pytz.timezone('Asia/Shanghai')
        formatted_analysis = []
        for record in analysis_records:
            # 将UTC时间转换为东八区字符串
            update_time_utc = record.update_time
            update_time_sh = update_time_utc.astimezone(tz_sh)
            formatted_analysis.append({
                "grade": record.grade,
                "knowledge_mastery": record.knowledge_mastery,
                "code_error": record.code_error,
                "evaluate_report": record.evaluate_report,
                "advice": record.advice,
                "update_time": update_time_sh.strftime("%Y-%m-%d %H:%M:%S%z")  # 带时区标识
            })

        # 8. 处理无报告的情况
        if not formatted_analysis:
            current_app.request_logger.info(
                f"ℹ️ 学生「{student_no}」暂无代码分析报告 - 班级：{class_name}",
                extra={'request_id': g.request_id}
            )
            return jsonify({
                "status": "success",
                "message": f"学生「{student_no}」暂无代码分析报告",
                "data": {
                    "student_code_analysis": []  # 移除student_no字段
                },
                "request_id": g.request_id
            })

        # 9. 日志记录成功
        current_app.request_logger.info(
            f"✅ 学生代码分析报告查询成功 - 班级：{class_name}，学生编号：{student_no}，报告数量：{len(formatted_analysis)}",
            extra={'request_id': g.request_id}
        )

        # 10. 返回成功响应（移除student_no字段）
        return jsonify({
            "status": "success",
            "message": "查询学生代码分析报告成功",
            "data": {
                "student_code_analysis": formatted_analysis  # 仅保留报告列表
            },
            "request_id": g.request_id
        })

    except ValidationError as e:
        # 处理参数格式错误
        current_app.request_logger.error(
            f"❌ 学生代码分析报告查询参数验证失败：{e.errors()}",
            extra={'request_id': g.request_id}
        )
        return jsonify({
            "status": "error",
            "message": "请求参数错误，请检查字段合法性",
            "errors": e.errors(),
            "request_id": g.request_id
        }), 400

    except ValueError as e:
        # 处理参数逻辑错误
        current_app.request_logger.error(
            f"❌ 学生代码分析报告查询参数逻辑错误：{str(e)}",
            extra={'request_id': g.request_id}
        )
        return jsonify({
            "status": "error",
            "message": str(e),
            "request_id": g.request_id
        }), 400

    except Exception as e:
        # 处理其他异常（数据库、业务逻辑）
        current_app.request_logger.error(
            f"❌ 学生代码分析报告查询失败：{str(e)}",
            extra={'request_id': g.request_id},
            exc_info=True
        )
        return jsonify({
            "status": "error",
            "message": str(e),
            "request_id": g.request_id
        }), 500

    finally:
        # 资源清理
        if db_session:
            try:
                class_name_val = locals().get('class_name', '未知班级')
                student_no_val = locals().get('student_no', '未知学生')
                run_async_task(db_session.close())
                current_app.request_logger.info(
                    f"✅ 学生代码分析报告查询数据库会话已关闭 - 班级：{class_name_val}，学生：{student_no_val}",
                    extra={'request_id': g.request_id}
                )
            except Exception as close_err:
                current_app.request_logger.warning(
                    f"⚠️  关闭学生代码分析报告查询数据库会话失败：{str(close_err)}",
                    extra={'request_id': g.request_id}
                )

        if db_session_generator:
            try:
                run_async_task(db_session_generator.aclose())
            except Exception as aclose_err:
                pass






# **************************************************************
# **************************************************************
# **************************************************************


# 复用已有ClassNameParam模型作为请求参数


# -------------------------- 班级全部学生代码分析报告接口 --------------------------
@teacher_student_bp.route('/class-code-analysis', methods=['GET'])
def get_class_all_code_analysis():
    """
    班级全部学生代码分析报告查询接口（URL：/api/tea-stu/class-all-code-analysis）
    核心功能：根据班级名称查询该班级所有学生的全部代码分析报告
    请求方式：GET
    请求参数：class_name（查询字符串参数，班级名称）
    响应格式：JSON（包含状态、提示信息、班级学生代码报告列表、请求ID）
    报告列表结构：[{"student_name": "学生姓名", "grade": 分数, "knowledge_mastery": "知识点掌握情况", "code_error": "代码错误信息", "evaluate_report": "评估报告", "advice": "建议"}, ...]
    """
    db_session_generator = None
    db_session = None

    try:
        # 1. 验证请求参数：复用已有ClassNameParam模型
        param_data = {"class_name": request.args.get('class_name', '')}
        input_param = ClassNameParam(**param_data)
        class_name = input_param.class_name

        # 2. 记录请求接收日志
        current_app.request_logger.info(
            f"📥 收到班级全部学生代码分析报告查询请求 - 班级名称：{class_name}",
            extra={'request_id': g.request_id}
        )

        # 3. 获取数据库异步会话
        db_session_generator = get_db()
        db_session = run_async_task(db_session_generator.__anext__())

        # 4. 查询班级信息（仅查询未删除的班级）
        query_class = select(CourseClasses).filter(
            and_(
                CourseClasses.class_name == class_name,
                CourseClasses.is_active == True
            )
        )
        class_result = run_async_task(db_session.execute(query_class))
        course_class = class_result.scalars().first()
        if not course_class:
            # 检查是否是已删除的班级
            query_deleted_class = select(CourseClasses).filter(CourseClasses.class_name == class_name)
            deleted_class = run_async_task(db_session.execute(query_deleted_class)).scalars().first()
            if deleted_class:
                raise Exception(f"班级「{class_name}」已被删除，无法查询代码分析报告")
            else:
                raise Exception(f"班级「{class_name}」不存在")
        class_id = course_class.class_id

        # 5. 查询该班级下所有学生编号
        query_student_relation = select(StudentCourseClassRelations.student_no).filter(
            StudentCourseClassRelations.class_id == class_id
        )
        student_relation_result = run_async_task(db_session.execute(query_student_relation))
        student_nos = student_relation_result.scalars().all()

        if not student_nos:
            current_app.request_logger.info(
                f"ℹ️ 班级 {class_name} 暂无学生，代码分析报告为空",
                extra={'request_id': g.request_id}
            )
            return jsonify({
                "status": "success",
                "message": "该班级暂无学生，代码分析报告为空",
                "data": {"class_code_analysis": []},
                "request_id": g.request_id
            })

        # 6. 查询班级所有学生的代码分析报告（按学生编号、更新时间降序）
        query_code_analysis = select(StudentCodeAnalysis).filter(
            StudentCodeAnalysis.student_no.in_(student_nos)
        ).order_by(
            StudentCodeAnalysis.student_no,
            StudentCodeAnalysis.update_time.desc()
        )
        code_analysis_result = run_async_task(db_session.execute(query_code_analysis))
        code_analysis_records = code_analysis_result.scalars().all()

        # 7. 格式化报告数据（仅保留学生名字，去掉学生编号和更新时间）
        tz_sh = pytz.timezone('Asia/Shanghai')
        class_code_analysis = []
        for record in code_analysis_records:
            # 查询学生姓名
            query_user = select(User.nickname).filter(User.phone == record.student_no)
            user_result = run_async_task(db_session.execute(query_user))
            student_name = user_result.scalars().first() or "未知姓名"

            class_code_analysis.append({
                "student_name": student_name.strip() if student_name else "未知姓名",
                "grade": record.grade,
                "knowledge_mastery": record.knowledge_mastery,
                "code_error": record.code_error,
                "evaluate_report": record.evaluate_report,
                "advice": record.advice
            })

        current_app.request_logger.info(
            f"✅ 班级 {class_name} 全部学生代码分析报告查询完成 - 共查询到 {len(class_code_analysis)} 份报告",
            extra={'request_id': g.request_id}
        )

        # 8. 返回成功响应
        return jsonify({
            "status": "success",
            "message": "班级全部学生代码分析报告查询成功",
            "data": {"class_code_analysis": class_code_analysis},
            "request_id": g.request_id
        })

    except ValidationError as e:
        current_app.request_logger.error(
            f"❌ 班级全部学生代码分析报告查询参数验证失败：{e.errors()}",
            extra={'request_id': g.request_id}
        )
        return jsonify({
            "status": "error",
            "message": "请求参数错误，请检查班级名称",
            "errors": e.errors(),
            "request_id": g.request_id
        }), 400

    except Exception as e:
        current_app.request_logger.error(
            f"❌ 班级全部学生代码分析报告查询接口处理失败：{str(e)}",
            extra={'request_id': g.request_id},
            exc_info=True
        )
        return jsonify({
            "status": "error",
            "message": str(e),
            "request_id": g.request_id
        }), 500

    finally:
        # 资源清理
        if db_session:
            try:
                # 兼容class_name可能未定义的情况（参数验证失败时）
                class_name_val = locals().get('class_name', '未知班级')
                run_async_task(db_session.close())
                current_app.request_logger.info(
                    f"✅ 班级 {class_name_val} 全部学生代码分析报告查询数据库会话已关闭",
                    extra={'request_id': g.request_id}
                )
            except Exception as close_err:
                current_app.request_logger.warning(
                    f"⚠️  关闭班级全部学生代码分析报告查询数据库会话失败：{str(close_err)}",
                    extra={'request_id': g.request_id}
                )

        if db_session_generator:
            try:
                run_async_task(db_session_generator.aclose())
            except Exception as aclose_err:
                pass















# **************************************************************
# **************************************************************
# **************************************************************

# -------------------------- 教师端总览统计接口 --------------------------
class TeacherDashboardSummaryParam(BaseModel):
    teacher_no: str

    @field_validator('teacher_no')
    def validate_teacher_no(cls, v):
        clean_no = v.strip()
        if not clean_no:
            raise ValueError("教师唯一标识（teacher_no）不能为空或仅含空格")
        return clean_no


@teacher_student_bp.route('/teacher-dashboard-summary', methods=['GET'])
def get_teacher_dashboard_summary():
    """教师端总览：聚合班级数、学生数、提问数、活跃学生和风险学生。"""
    db_session_generator = None
    db_session = None

    try:
        input_param = TeacherDashboardSummaryParam(teacher_no=request.args.get('teacher_no', ''))
        teacher_no = input_param.teacher_no
        now_utc = datetime.now(pytz.UTC)
        active_threshold = now_utc - timedelta(days=7)

        db_session_generator = get_db()
        db_session = run_async_task(db_session_generator.__anext__())

        query_classes = select(CourseClasses).join(
            TeacherCourseClassRelations,
            CourseClasses.class_id == TeacherCourseClassRelations.class_id
        ).filter(
            and_(
                TeacherCourseClassRelations.teacher_no == teacher_no,
                CourseClasses.is_active == True
            )
        ).order_by(CourseClasses.created_at.desc())
        class_records = run_async_task(db_session.execute(query_classes)).scalars().all()

        all_student_nos = []
        class_summaries = []
        for course_class in class_records:
            student_nos = _get_class_student_nos(db_session, course_class.class_id)
            all_student_nos.extend(student_nos)

            question_count = 0
            if student_nos:
                query_questions_count = select(
                    func.coalesce(func.sum(StudentKnowledgeCount.question_count), 0)
                ).filter(StudentKnowledgeCount.student_no.in_(student_nos))
                question_count = run_async_task(db_session.execute(query_questions_count)).scalar() or 0

            class_summaries.append({
                "class_name": course_class.class_name,
                "student_count": len(student_nos),
                "question_count": int(question_count)
            })

        total_questions = sum(item["question_count"] for item in class_summaries)
        active_students = 0
        if all_student_nos:
            query_active = select(func.count(func.distinct(StudentTimestamp.student_no))).filter(
                and_(
                    StudentTimestamp.student_no.in_(all_student_nos),
                    StudentTimestamp.last_login_time >= active_threshold
                )
            )
            active_students = run_async_task(db_session.execute(query_active)).scalar() or 0

        high_risk_count = 0
        if all_student_nos:
            query_risk_grades = select(
                StudentCodeAnalysis.student_no,
                func.avg(StudentCodeAnalysis.grade).label('avg_grade')
            ).filter(
                StudentCodeAnalysis.student_no.in_(all_student_nos)
            ).group_by(StudentCodeAnalysis.student_no)
            grade_map = {
                record.student_no: float(record.avg_grade)
                for record in run_async_task(db_session.execute(query_risk_grades)).all()
            }

            query_latest_login = select(
                StudentTimestamp.student_no,
                func.max(StudentTimestamp.last_login_time).label('latest_login')
            ).filter(
                StudentTimestamp.student_no.in_(all_student_nos)
            ).group_by(StudentTimestamp.student_no)
            login_map = {
                record.student_no: record.latest_login
                for record in run_async_task(db_session.execute(query_latest_login)).all()
            }

            for student_no in set(all_student_nos):
                latest_login = login_map.get(student_no)
                avg_grade = grade_map.get(student_no)
                if (latest_login is None or latest_login < now_utc - timedelta(days=14)) or (
                    avg_grade is not None and avg_grade < 60
                ):
                    high_risk_count += 1

        return jsonify({
            "status": "success",
            "message": "教师端总览统计成功",
            "data": {
                "total_classes": len(class_records),
                "total_students": len(set(all_student_nos)),
                "total_questions": int(total_questions),
                "active_students": int(active_students),
                "high_risk_students": int(high_risk_count),
                "class_summaries": class_summaries
            },
            "request_id": g.request_id
        })

    except ValidationError as e:
        return jsonify({
            "status": "error",
            "message": "请求参数错误，请检查教师编号",
            "errors": e.errors(),
            "request_id": g.request_id
        }), 400
    except Exception as e:
        current_app.request_logger.error(
            f"❌ 教师端总览统计失败：{str(e)}",
            extra={'request_id': g.request_id},
            exc_info=True
        )
        return jsonify({"status": "error", "message": str(e), "request_id": g.request_id}), 500
    finally:
        if db_session:
            run_async_task(db_session.close())
        if db_session_generator:
            try:
                run_async_task(db_session_generator.aclose())
            except Exception:
                pass


# -------------------------- 班级知识点疑难分析接口 --------------------------
@teacher_student_bp.route('/class-knowledge-difficulty', methods=['GET'])
@teacher_student_bp.route('/class-learning-report', methods=['GET'])
def get_class_learning_report():
    """班级/小组知识点疑难分析：按知识点维度展示可观测的学习困难度。"""
    db_session_generator = None
    db_session = None

    try:
        input_param = ClassNameParam(class_name=request.args.get('class_name', ''))
        class_name = input_param.class_name

        db_session_generator = get_db()
        db_session = run_async_task(db_session_generator.__anext__())
        course_class = _get_active_class_by_name(db_session, class_name)
        student_nos = _get_class_student_nos(db_session, course_class.class_id)

        if not student_nos:
            return jsonify({
                "status": "success",
                "message": "该班级暂无学生，知识点疑难分析为空",
                "data": {
                    "class_name": class_name,
                    "student_count": 0,
                    "knowledge_difficulty": [],
                    "knowledge_mastery": []
                },
                "request_id": g.request_id
            })

        query_practice = select(
            StudentPracticeAttempt.knowledge_name,
            func.count(StudentPracticeAttempt.id).label('attempt_count'),
            func.sum(cast(StudentPracticeAttempt.is_correct, Integer)).label('correct_count'),
            func.avg(StudentPracticeAttempt.score).label('avg_score'),
            (
                func.count(StudentPracticeAttempt.id) -
                func.sum(cast(StudentPracticeAttempt.is_correct, Integer))
            ).label('mistake_count')
        ).filter(
            StudentPracticeAttempt.student_no.in_(student_nos)
        ).group_by(StudentPracticeAttempt.knowledge_name)
        practice_records = run_async_task(db_session.execute(query_practice)).all()

        query_questions = select(
            DictKnowledge.knowledge_name,
            func.sum(StudentKnowledgeCount.question_count).label('question_count')
        ).join(
            DictKnowledge,
            StudentKnowledgeCount.knowledge_id == DictKnowledge.knowledge_id
        ).filter(
            StudentKnowledgeCount.student_no.in_(student_nos)
        ).group_by(DictKnowledge.knowledge_name)
        question_records = run_async_task(db_session.execute(query_questions)).all()

        query_code_avg = select(func.avg(StudentCodeAnalysis.grade)).filter(
            StudentCodeAnalysis.student_no.in_(student_nos)
        )
        class_avg_grade = run_async_task(db_session.execute(query_code_avg)).scalar()
        class_avg_grade = float(class_avg_grade) if class_avg_grade is not None else None

        question_map = {record.knowledge_name: int(record.question_count or 0) for record in question_records}
        practice_map = {
            record.knowledge_name: {
                "attempt_count": int(record.attempt_count or 0),
                "correct_count": int(record.correct_count or 0),
                "avg_score": float(record.avg_score) if record.avg_score is not None else None,
                "mistake_count": int(record.mistake_count or 0)
            }
            for record in practice_records
        }

        knowledge_difficulty = []
        for knowledge_name in sorted(set(question_map.keys()) | set(practice_map.keys())):
            question_count = question_map.get(knowledge_name, 0)
            practice = practice_map.get(
                knowledge_name,
                {"attempt_count": 0, "correct_count": 0, "avg_score": None, "mistake_count": 0}
            )
            attempt_count = practice["attempt_count"]
            mistake_count = practice["mistake_count"]
            correct_rate = None
            incorrect_rate = None
            if attempt_count > 0:
                correct_rate = round(practice["correct_count"] / attempt_count * 100, 2)
                incorrect_rate = round(mistake_count / attempt_count * 100, 2)

            difficulty_index = min(100, question_count * 6 + mistake_count * 18)
            knowledge_difficulty.append({
                "knowledge_name": knowledge_name,
                "difficulty_index": round(float(difficulty_index), 2),
                "difficulty_level": _difficulty_level(difficulty_index),
                "question_count": question_count,
                "attempt_count": attempt_count,
                "mistake_count": mistake_count,
                "incorrect_rate": incorrect_rate,
                "correct_rate": correct_rate,
                "avg_practice_score": round(practice["avg_score"], 2) if practice["avg_score"] is not None else None,
                "indicator_formula": "question_count * 6 + mistake_count * 18",
                # 保留旧字段，避免已有前端或外部脚本短期内失效。
                "mastery_score": round(float(100 - difficulty_index), 2),
                "mastery_level": _difficulty_level(difficulty_index),
                "data_source": "practice_attempts" if attempt_count > 0 else "question_and_code_inference"
            })

        knowledge_difficulty.sort(key=lambda item: item["difficulty_index"], reverse=True)

        return jsonify({
            "status": "success",
            "message": "班级知识点疑难分析生成成功",
            "data": {
                "class_name": class_name,
                "student_count": len(student_nos),
                "avg_code_grade": round(class_avg_grade, 2) if class_avg_grade is not None else None,
                "knowledge_difficulty": knowledge_difficulty,
                "knowledge_mastery": knowledge_difficulty
            },
            "request_id": g.request_id
        })

    except ValidationError as e:
        return jsonify({
            "status": "error",
            "message": "请求参数错误，请检查班级名称",
            "errors": e.errors(),
            "request_id": g.request_id
        }), 400
    except Exception as e:
        current_app.request_logger.error(
            f"❌ 班级知识点疑难分析生成失败：{str(e)}",
            extra={'request_id': g.request_id},
            exc_info=True
        )
        return jsonify({"status": "error", "message": str(e), "request_id": g.request_id}), 500
    finally:
        if db_session:
            run_async_task(db_session.close())
        if db_session_generator:
            try:
                run_async_task(db_session_generator.aclose())
            except Exception:
                pass


# -------------------------- 高风险学生预警接口 --------------------------
@teacher_student_bp.route('/high-risk-students', methods=['GET'])
def get_high_risk_students():
    """高风险学生预警：结合登录、代码分数、练习正确率和提问频次识别风险。"""
    db_session_generator = None
    db_session = None

    try:
        input_param = ClassNameParam(class_name=request.args.get('class_name', ''))
        class_name = input_param.class_name
        now_utc = datetime.now(pytz.UTC)

        db_session_generator = get_db()
        db_session = run_async_task(db_session_generator.__anext__())
        course_class = _get_active_class_by_name(db_session, class_name)
        student_nos = _get_class_student_nos(db_session, course_class.class_id)
        name_map = _get_student_name_map(db_session, student_nos)

        if not student_nos:
            return jsonify({
                "status": "success",
                "message": "该班级暂无学生，高风险预警为空",
                "data": {"risk_students": []},
                "request_id": g.request_id
            })

        query_questions = select(
            StudentKnowledgeCount.student_no,
            func.coalesce(func.sum(StudentKnowledgeCount.question_count), 0).label('total_questions')
        ).filter(StudentKnowledgeCount.student_no.in_(student_nos)).group_by(StudentKnowledgeCount.student_no)
        question_map = {
            record.student_no: int(record.total_questions or 0)
            for record in run_async_task(db_session.execute(query_questions)).all()
        }
        avg_questions = sum(question_map.values()) / len(student_nos) if student_nos else 0

        query_grades = select(
            StudentCodeAnalysis.student_no,
            func.avg(StudentCodeAnalysis.grade).label('avg_grade')
        ).filter(StudentCodeAnalysis.student_no.in_(student_nos)).group_by(StudentCodeAnalysis.student_no)
        grade_map = {
            record.student_no: float(record.avg_grade)
            for record in run_async_task(db_session.execute(query_grades)).all()
        }

        query_login = select(
            StudentTimestamp.student_no,
            func.max(StudentTimestamp.last_login_time).label('latest_login')
        ).filter(StudentTimestamp.student_no.in_(student_nos)).group_by(StudentTimestamp.student_no)
        login_map = {
            record.student_no: record.latest_login
            for record in run_async_task(db_session.execute(query_login)).all()
        }

        query_practice = select(
            StudentPracticeAttempt.student_no,
            func.count(StudentPracticeAttempt.id).label('attempt_count'),
            func.sum(cast(StudentPracticeAttempt.is_correct, Integer)).label('correct_count')
        ).filter(StudentPracticeAttempt.student_no.in_(student_nos)).group_by(StudentPracticeAttempt.student_no)
        practice_map = {
            record.student_no: {
                "attempt_count": int(record.attempt_count or 0),
                "correct_count": int(record.correct_count or 0)
            }
            for record in run_async_task(db_session.execute(query_practice)).all()
        }

        risk_students = []
        for student_no in student_nos:
            risk_score = 0
            reasons = []
            latest_login = login_map.get(student_no)
            avg_grade = grade_map.get(student_no)
            question_count = question_map.get(student_no, 0)
            practice = practice_map.get(student_no, {"attempt_count": 0, "correct_count": 0})
            correct_rate = None

            if latest_login is None:
                risk_score += 35
                reasons.append("暂无登录记录")
            else:
                inactive_days = (now_utc - latest_login).days
                if inactive_days >= 14:
                    risk_score += 35
                    reasons.append(f"已{inactive_days}天未登录")
                elif inactive_days >= 7:
                    risk_score += 20
                    reasons.append(f"近{inactive_days}天活跃度偏低")

            if avg_grade is not None and avg_grade < 60:
                risk_score += 35
                reasons.append(f"代码练习平均分较低（{avg_grade:.1f}）")
            elif avg_grade is None:
                risk_score += 10
                reasons.append("暂无代码练习分析记录")

            if practice["attempt_count"] > 0:
                correct_rate = round(practice["correct_count"] / practice["attempt_count"] * 100, 2)
                if correct_rate < 60:
                    risk_score += 30
                    reasons.append(f"练习正确率偏低（{correct_rate}%）")
            else:
                risk_score += 10
                reasons.append("暂无练习作答记录")

            if avg_questions > 0 and question_count > avg_questions * 1.5:
                risk_score += 20
                reasons.append("提问次数显著高于班级平均，可能存在知识点卡点")

            if risk_score >= 30:
                risk_students.append({
                    "student_no": student_no,
                    "student_name": name_map.get(student_no, student_no),
                    "risk_score": min(100, risk_score),
                    "risk_level": _risk_level(risk_score),
                    "last_login_time": _format_dt(latest_login),
                    "avg_code_grade": round(avg_grade, 2) if avg_grade is not None else None,
                    "practice_correct_rate": correct_rate,
                    "question_count": question_count,
                    "reasons": reasons
                })

        risk_students.sort(key=lambda item: item["risk_score"], reverse=True)

        return jsonify({
            "status": "success",
            "message": "高风险学生预警生成成功",
            "data": {"risk_students": risk_students},
            "request_id": g.request_id
        })

    except ValidationError as e:
        return jsonify({
            "status": "error",
            "message": "请求参数错误，请检查班级名称",
            "errors": e.errors(),
            "request_id": g.request_id
        }), 400
    except Exception as e:
        current_app.request_logger.error(
            f"❌ 高风险学生预警生成失败：{str(e)}",
            extra={'request_id': g.request_id},
            exc_info=True
        )
        return jsonify({"status": "error", "message": str(e), "request_id": g.request_id}), 500
    finally:
        if db_session:
            run_async_task(db_session.close())
        if db_session_generator:
            try:
                run_async_task(db_session_generator.aclose())
            except Exception:
                pass


# -------------------------- 共性问题汇总接口 --------------------------
@teacher_student_bp.route('/common-issues', methods=['GET'])
def get_common_issues():
    """共性问题汇总：统计全班高频知识点提问、练习错误和代码错误。"""
    db_session_generator = None
    db_session = None

    try:
        input_param = ClassNameParam(class_name=request.args.get('class_name', ''))
        class_name = input_param.class_name
        limit = max(1, min(int(request.args.get('limit', 10)), 50))

        db_session_generator = get_db()
        db_session = run_async_task(db_session_generator.__anext__())
        course_class = _get_active_class_by_name(db_session, class_name)
        student_nos = _get_class_student_nos(db_session, course_class.class_id)

        if not student_nos:
            return jsonify({
                "status": "success",
                "message": "该班级暂无学生，共性问题为空",
                "data": {
                    "frequent_knowledge_questions": [],
                    "frequent_practice_mistakes": [],
                    "frequent_code_errors": [],
                    "recent_questions": []
                },
                "request_id": g.request_id
            })

        query_knowledge = select(
            DictKnowledge.knowledge_name,
            func.sum(StudentKnowledgeCount.question_count).label('question_count')
        ).join(
            DictKnowledge,
            StudentKnowledgeCount.knowledge_id == DictKnowledge.knowledge_id
        ).filter(
            StudentKnowledgeCount.student_no.in_(student_nos)
        ).group_by(DictKnowledge.knowledge_name).order_by(
            func.sum(StudentKnowledgeCount.question_count).desc()
        ).limit(limit)
        knowledge_items = [
            {"knowledge_name": record.knowledge_name, "question_count": int(record.question_count or 0)}
            for record in run_async_task(db_session.execute(query_knowledge)).all()
        ]

        query_mistakes = select(
            StudentPracticeAttempt.knowledge_name,
            StudentPracticeAttempt.mistake_detail,
            func.count(StudentPracticeAttempt.id).label('mistake_count')
        ).filter(
            and_(StudentPracticeAttempt.student_no.in_(student_nos), StudentPracticeAttempt.is_correct == False)
        ).group_by(
            StudentPracticeAttempt.knowledge_name,
            StudentPracticeAttempt.mistake_detail
        ).order_by(func.count(StudentPracticeAttempt.id).desc()).limit(limit)
        mistake_items = [
            {
                "knowledge_name": record.knowledge_name,
                "mistake_detail": record.mistake_detail or "未填写错误原因",
                "mistake_count": int(record.mistake_count or 0)
            }
            for record in run_async_task(db_session.execute(query_mistakes)).all()
        ]

        query_code_errors = select(
            StudentCodeAnalysis.code_error,
            func.count().label('error_count')
        ).filter(
            and_(
                StudentCodeAnalysis.student_no.in_(student_nos),
                StudentCodeAnalysis.code_error.isnot(None),
                StudentCodeAnalysis.code_error != ''
            )
        ).group_by(StudentCodeAnalysis.code_error).order_by(func.count().desc()).limit(limit)
        code_error_items = [
            {"code_error": record.code_error, "error_count": int(record.error_count or 0)}
            for record in run_async_task(db_session.execute(query_code_errors)).all()
        ]

        name_map = _get_student_name_map(db_session, student_nos)
        query_recent_questions = select(
            StudentAskQuestions.student_no,
            StudentAskQuestions.question,
            StudentAskQuestions.update_time
        ).filter(StudentAskQuestions.student_no.in_(student_nos)).order_by(
            StudentAskQuestions.update_time.desc()
        ).limit(limit)
        recent_questions = [
            {
                "student_no": record.student_no,
                "student_name": name_map.get(record.student_no, record.student_no),
                "question": record.question,
                "update_time": _format_dt(record.update_time)
            }
            for record in run_async_task(db_session.execute(query_recent_questions)).all()
        ]

        return jsonify({
            "status": "success",
            "message": "共性问题汇总生成成功",
            "data": {
                "frequent_knowledge_questions": knowledge_items,
                "frequent_practice_mistakes": mistake_items,
                "frequent_code_errors": code_error_items,
                "recent_questions": recent_questions
            },
            "request_id": g.request_id
        })

    except ValidationError as e:
        return jsonify({
            "status": "error",
            "message": "请求参数错误，请检查班级名称",
            "errors": e.errors(),
            "request_id": g.request_id
        }), 400
    except Exception as e:
        current_app.request_logger.error(
            f"❌ 共性问题汇总生成失败：{str(e)}",
            extra={'request_id': g.request_id},
            exc_info=True
        )
        return jsonify({"status": "error", "message": str(e), "request_id": g.request_id}), 500
    finally:
        if db_session:
            run_async_task(db_session.close())
        if db_session_generator:
            try:
                run_async_task(db_session_generator.aclose())
            except Exception:
                pass


# -------------------------- 获取所有知识点接口 --------------------------
@teacher_student_bp.route('/all-knowledge-points', methods=['GET'])
def get_all_knowledge_points():
    """
    获取所有练习用知识点列表
    URL：/api/tea-stu/all-knowledge-points
    请求方式：GET
    请求参数：无
    响应格式：
    {
        "status": "success",
        "message": "获取知识点列表成功",
        "data": {
            "knowledge_points": [
                {
                    "id": 1,
                    "name": "变量声明"
                },
                ...
            ]
        },
        "request_id": "xxx-xxx-xxx"
    }
    """
    db_session_generator = None
    db_session = None

    try:
        # 记录请求日志
        current_app.request_logger.info(
            "📥 收到获取所有知识点列表请求",
            extra={'request_id': g.request_id}
        )

        # 获取数据库异步会话
        db_session_generator = get_db()
        db_session = run_async_task(db_session_generator.__anext__())

        # 查询所有知识点
        query_knowledge = select(KnowledgePointsForPractice)
        knowledge_result = run_async_task(db_session.execute(query_knowledge))
        knowledge_records = knowledge_result.scalars().all()

        # 格式化知识点数据
        formatted_knowledge = []
        for record in knowledge_records:
            formatted_knowledge.append({
                "id": record.id,
                "name": record.name
            })

        # 日志记录成功
        current_app.request_logger.info(
            f"✅ 获取知识点列表成功，共找到 {len(formatted_knowledge)} 个知识点",
            extra={'request_id': g.request_id}
        )

        # 返回成功响应
        return jsonify({
            "status": "success",
            "message": "获取知识点列表成功",
            "data": {
                "knowledge_points": formatted_knowledge
            },
            "request_id": g.request_id
        })

    except Exception as e:
        # 处理异常
        current_app.request_logger.error(
            f"❌ 获取知识点列表失败：{str(e)}",
            extra={'request_id': g.request_id},
            exc_info=True
        )
        return jsonify({
            "status": "error",
            "message": str(e),
            "request_id": g.request_id
        }), 500

    finally:
        # 资源清理
        if db_session:
            try:
                run_async_task(db_session.close())
                current_app.request_logger.info(
                    "✅ 获取知识点列表数据库会话已关闭",
                    extra={'request_id': g.request_id}
                )
            except Exception as close_err:
                current_app.request_logger.warning(
                    f"⚠️  关闭获取知识点列表数据库会话失败：{str(close_err)}",
                    extra={'request_id': g.request_id}
                )

        if db_session_generator:
            try:
                run_async_task(db_session_generator.aclose())
            except Exception as aclose_err:
                pass

# -------------------------- 获取所有题目接口 --------------------------
@teacher_student_bp.route('/all-questions', methods=['GET'])
def get_all_questions():
    """
    获取所有练习题目列表（支持分页）
    URL：/api/tea-stu/all-questions
    请求方式：GET
    请求参数：
        page: 页码，默认为1
        per_page: 每页数量，默认为10，最大不超过100
    响应格式：
    {
        "status": "success",
        "message": "获取题目列表成功",
        "data": {
            "questions": [...],
            "pagination": {
                "page": 1,
                "per_page": 10,
                "total": 500,
                "pages": 50
            }
        },
        "request_id": "xxx-xxx-xxx"
    }
    """
    db_session_generator = None
    db_session = None

    try:
        # 记录请求日志
        current_app.request_logger.info(
            "📥 收到获取所有题目列表请求",
            extra={'request_id': g.request_id}
        )

        # 获取分页参数
        try:
            page = int(request.args.get('page', 1))
            per_page = int(request.args.get('per_page', 10))
            # 限制每页最大数量
            per_page = min(per_page, 100)
            # 确保页码和每页数量为正数
            page = max(1, page)
            per_page = max(1, per_page)
        except (ValueError, TypeError):
            page = 1
            per_page = 10

        # 获取数据库异步会话
        db_session_generator = get_db()
        db_session = run_async_task(db_session_generator.__anext__())

        # 查询所有题目，关联知识点表获取知识点名称，按题目id升序排列
        query_questions = select(Questions, KnowledgePointsForPractice.name.label('knowledge_point_name')).join(
            KnowledgePointsForPractice,
            Questions.knowledge_id == KnowledgePointsForPractice.id
        ).order_by(Questions.id.asc())

        # 获取总数
        count_query = select(func.count()).select_from(
            select(Questions).join(
                KnowledgePointsForPractice,
                Questions.knowledge_id == KnowledgePointsForPractice.id
            ).subquery()
        )
        total_result = run_async_task(db_session.execute(count_query))
        total = total_result.scalar()

        # 应用分页
        query_questions = query_questions.offset((page - 1) * per_page).limit(per_page)

        questions_result = run_async_task(db_session.execute(query_questions))
        questions_records = questions_result.all()

        # 格式化题目数据
        formatted_questions = []
        for record in questions_records:
            # record[0] 是 Questions 对象，record[1] 是 knowledge_point_name
            formatted_questions.append({
                "id": record[0].id,
                "knowledge_point_id": record[0].knowledge_id,
                "knowledge_point_name": record[1],  # 知识点名称
                "question_type": record[0].question_type,
                "question": record[0].question_content,
                "answer": record[0].answer,
                "explanation": record[0].explanation
            })

        # 计算分页信息
        pages = (total + per_page - 1) // per_page  # 向上取整

        # 日志记录成功
        current_app.request_logger.info(
            f"✅ 获取题目列表成功，共找到 {total} 个题目，当前第 {page} 页，每页 {per_page} 条",
            extra={'request_id': g.request_id}
        )

        # 返回成功响应
        return jsonify({
            "status": "success",
            "message": "获取题目列表成功",
            "data": {
                "questions": formatted_questions,
                "pagination": {
                    "page": page,
                    "per_page": per_page,
                    "total": total,
                    "pages": pages
                }
            },
            "request_id": g.request_id
        })

    except Exception as e:
        # 处理异常
        current_app.request_logger.error(
            f"❌ 获取题目列表失败：{str(e)}",
            extra={'request_id': g.request_id},
            exc_info=True
        )
        return jsonify({
            "status": "error",
            "message": str(e),
            "request_id": g.request_id
        }), 500

    finally:
        # 资源清理
        if db_session:
            try:
                run_async_task(db_session.close())
                current_app.request_logger.info(
                    "✅ 获取题目列表数据库会话已关闭",
                    extra={'request_id': g.request_id}
                )
            except Exception as close_err:
                current_app.request_logger.warning(
                    f"⚠️  关闭获取题目列表数据库会话失败：{str(close_err)}",
                    extra={'request_id': g.request_id}
                )

        if db_session_generator:
            try:
                run_async_task(db_session_generator.aclose())
            except Exception as aclose_err:
                pass
