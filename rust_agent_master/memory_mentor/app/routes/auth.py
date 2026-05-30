"""
用户认证路由：处理用户（学生）和教师的注册、登录请求
使用SQLAlchemy异步数据库操作，与项目现有架构保持一致
"""

from flask import Blueprint, request, jsonify, current_app, g
from pydantic import BaseModel, ValidationError, field_validator
from sqlalchemy.exc import IntegrityError
from sqlalchemy import text, select
from datetime import datetime
import json
import base64

# 导入项目核心组件
from rust_agent_master.memory_mentor.app.utils.global_loop_manager import run_async_task
from rust_agent_master.memory_mentor.app import get_db
from rust_agent_master.memory_mentor.app.models.key_models import User
# 导入教师模型
from rust_agent_master.memory_mentor.app.models.key_models   import Teacher

# 创建认证路由蓝图（统一前缀 /api/auth）
auth = Blueprint('new_auth', __name__, url_prefix='/api/auth')


# ------------------------------ 学生端请求参数验证模型 ------------------------------
class RegisterRequest(BaseModel):
    """学生注册请求参数验证模型"""
    phone: str
    password: str
    nickname: str = None

    @field_validator('phone')
    def validate_phone(cls, v):
        """验证手机号格式"""
        if not v.strip():
            raise ValueError("手机号不能为空")
        if not v.isdigit() or len(v) < 11:
            raise ValueError("手机号格式不正确")
        return v.strip()

    @field_validator('password')
    def validate_password(cls, v):
        """验证密码"""
        if not v.strip():
            raise ValueError("密码不能为空")
        if len(v) < 6:
            raise ValueError("密码长度不能少于6位")
        return v


class LoginRequest(BaseModel):
    """学生登录请求参数验证模型"""
    phone: str
    password: str

    @field_validator('phone')
    def validate_phone(cls, v):
        """验证手机号格式"""
        if not v.strip():
            raise ValueError("手机号不能为空")
        return v.strip()

    @field_validator('password')
    def validate_password(cls, v):
        """验证密码"""
        if not v.strip():
            raise ValueError("密码不能为空")
        return v


# ------------------------------ 教师端请求参数验证模型 ------------------------------
class TeacherRegisterRequest(BaseModel):
    """教师注册请求参数验证模型"""
    phone: str
    password: str
    teacher_name: str  # 教师姓名（必填，区别于学生昵称）

    @field_validator('phone')
    def validate_phone(cls, v):
        """验证手机号格式（与学生端一致）"""
        if not v.strip():
            raise ValueError("手机号不能为空")
        if not v.isdigit() or len(v) < 11:
            raise ValueError("手机号格式不正确")
        return v.strip()

    @field_validator('password')
    def validate_password(cls, v):
        """验证密码（与学生端一致）"""
        if not v.strip():
            raise ValueError("密码不能为空")
        if len(v) < 6:
            raise ValueError("密码长度不能少于6位")
        return v

    @field_validator('teacher_name')
    def validate_teacher_name(cls, v):
        """教师姓名必填验证（专属逻辑）"""
        if not v.strip():
            raise ValueError("教师姓名不能为空")
        if len(v) > 50:
            raise ValueError("教师姓名长度不能超过50位")
        return v.strip()


class TeacherLoginRequest(BaseModel):
    """教师登录请求参数验证模型"""
    phone: str
    password: str

    @field_validator('phone')
    def validate_phone(cls, v):
        """验证手机号格式（与学生端一致）"""
        if not v.strip():
            raise ValueError("手机号不能为空")
        return v.strip()

    @field_validator('password')
    def validate_password(cls, v):
        """验证密码（与学生端一致）"""
        if not v.strip():
            raise ValueError("密码不能为空")
        return v


# ------------------------------ 学生端接口 ------------------------------
@auth.route('/register', methods=['POST','OPTIONS'])
def register():

    # 暴力解决跨域
    if request.method == "OPTIONS":
        # 使用 jsonify 创建空响应，然后添加头部
        response = jsonify({})
        response.headers.add("Access-Control-Allow-Origin", "*")
        response.headers.add("Access-Control-Allow-Headers", "*")
        response.headers.add("Access-Control-Allow-Methods", "*")
        response.headers.add("Access-Control-Max-Age", "3600")
        return response


    """学生注册接口"""
    db_session_generator = None
    db_session = None

    try:
        input_data = request.get_json()
        if not input_data:
            return jsonify({
                "status": "error",
                "message": "请求体不能为空"
            }), 400

        register_data = RegisterRequest(**input_data)

        current_app.request_logger.info(
            f"📥 接收学生注册请求 - 手机号：{register_data.phone}",
            extra={'request_id': g.request_id}
        )

        db_session_generator = get_db()
        db_session = run_async_task(db_session_generator.__anext__())

        existing_user = run_async_task(
            db_session.get(User, register_data.phone)
        )

        if existing_user:
            return jsonify({
                "status": "error",
                "message": "该手机号已注册"
            }), 400

        new_user = User(
            phone=register_data.phone,
            nickname=register_data.nickname
        )
        new_user.set_password(register_data.password)

        db_session.add(new_user)
        run_async_task(db_session.commit())

        current_app.request_logger.info(
            f"🎉 学生 {register_data.phone} 注册成功",
            extra={'request_id': g.request_id}
        )

        return jsonify({
            "status": "success",
            "message": "注册成功",
            "data": new_user.to_dict()
        })

    except ValidationError as e:
        current_app.request_logger.error(
            f"❌ 学生注册参数校验失败：{e.errors()}",
            extra={'request_id': g.request_id}
        )
        return jsonify({
            "status": "error",
            "message": "请求参数错误",
            "errors": e.errors()
        }), 400

    except IntegrityError as e:
        run_async_task(db_session.rollback())
        current_app.request_logger.error(
            f"❌ 学生注册数据库错误：{str(e)}",
            extra={'request_id': g.request_id}
        )
        return jsonify({
            "status": "error",
            "message": "该手机号已注册"
        }), 400

    except Exception as e:
        if db_session:
            run_async_task(db_session.rollback())
        current_app.request_logger.error(
            f"❌ 学生注册接口处理失败：{str(e)}",
            extra={'request_id': g.request_id},
            exc_info=True
        )
        return jsonify({
            "status": "error",
            "message": f"服务器错误：{str(e)}"
        }), 500

    finally:
        if db_session:
            try:
                run_async_task(db_session.close())
            except Exception:
                pass

        if db_session_generator:
            try:
                run_async_task(db_session_generator.aclose())
            except Exception:
                pass


@auth.route('/login', methods=['POST','OPTIONS'])
def login():

    # 依旧暴力解决跨域
    if request.method == "OPTIONS":
        # 使用 jsonify 创建空响应，然后添加头部
        response = jsonify({})
        response.headers.add("Access-Control-Allow-Origin", "*")
        response.headers.add("Access-Control-Allow-Headers", "*")
        response.headers.add("Access-Control-Allow-Methods", "*")
        response.headers.add("Access-Control-Max-Age", "3600")
        return response


    """学生登录接口"""
    db_session_generator = None
    db_session = None

    try:
        input_data = request.get_json()
        if not input_data:
            return jsonify({
                "status": "error",
                "message": "请求体不能为空"
            }), 400

        login_data = LoginRequest(**input_data)

        current_app.request_logger.info(
            f"📥 接收学生登录请求 - 手机号：{login_data.phone}",
            extra={'request_id': g.request_id}
        )

        db_session_generator = get_db()
        db_session = run_async_task(db_session_generator.__anext__())

        user = run_async_task(
            db_session.get(User, login_data.phone)
        )

        if not user:
            return jsonify({
                "status": "error",
                "message": "手机号或密码错误"
            }), 401

        if not user.check_password(login_data.password):
            return jsonify({
                "status": "error",
                "message": "手机号或密码错误"
            }), 401

        if not user.is_active:
            return jsonify({
                "status": "error",
                "message": "账户已被禁用"
            }), 403

        user.update_last_login()
        run_async_task(db_session.commit())

        current_app.request_logger.info(
            f"🎉 学生 {login_data.phone} 登录成功",
            extra={'request_id': g.request_id}
        )

        return jsonify({
            "status": "success",
            "message": "登录成功",
            "data": user.to_dict()
        })

    except ValidationError as e:
        current_app.request_logger.error(
            f"❌ 学生登录参数校验失败：{e.errors()}",
            extra={'request_id': g.request_id}
        )
        return jsonify({
            "status": "error",
            "message": "请求参数错误",
            "errors": e.errors()
        }), 400

    except Exception as e:
        if db_session:
            run_async_task(db_session.rollback())
        current_app.request_logger.error(
            f"❌ 学生登录接口处理失败：{str(e)}",
            extra={'request_id': g.request_id},
            exc_info=True
        )
        return jsonify({
            "status": "error",
            "message": f"服务器错误：{str(e)}"
        }), 500

    finally:
        if db_session:
            try:
                run_async_task(db_session.close())
            except Exception:
                pass

        if db_session_generator:
            try:
                run_async_task(db_session_generator.aclose())
            except Exception:
                pass


@auth.route('/user/<phone>', methods=['GET'])
def get_user(phone):
    """获取学生信息接口"""
    db_session_generator = None
    db_session = None

    try:
        current_app.request_logger.info(
            f"📥 接收获取学生信息请求 - 手机号：{phone}",
            extra={'request_id': g.request_id}
        )

        db_session_generator = get_db()
        db_session = run_async_task(db_session_generator.__anext__())

        user = run_async_task(
            db_session.get(User, phone)
        )

        if not user:
            return jsonify({
                "status": "error",
                "message": "学生不存在"
            }), 404

        return jsonify({
            "status": "success",
            "message": "获取学生信息成功",
            "data": user.to_dict()
        })

    except Exception as e:
        current_app.request_logger.error(
            f"❌ 获取学生信息接口处理失败：{str(e)}",
            extra={'request_id': g.request_id},
            exc_info=True
        )
        return jsonify({
            "status": "error",
            "message": f"服务器错误：{str(e)}"
        }), 500

    finally:
        if db_session:
            try:
                run_async_task(db_session.close())
            except Exception:
                pass

        if db_session_generator:
            try:
                run_async_task(db_session_generator.aclose())
            except Exception:
                pass


@auth.route('/admin/users', methods=['GET'])
def admin_get_all_users():
    """管理员获取所有学生信息接口（包含密码）"""
    db_session_generator = None
    db_session = None

    try:
        current_app.request_logger.info(
            f"📥 接收管理员获取所有学生信息请求",
            extra={'request_id': g.request_id}
        )

        db_session_generator = get_db()
        db_session = run_async_task(db_session_generator.__anext__())

        users = run_async_task(
            db_session.execute(
                text("SELECT phone, password_hash, nickname, created_at, last_login, is_active FROM rust_memory_agent.users")
            )
        ).fetchall()

        result = []
        for user in users:
            password = None
            try:
                if user[1]:
                    decoded = base64.b64decode(user[1]).decode('utf-8')
                    if ':' in decoded:
                        password = decoded
                    else:
                        password = user[1]
            except Exception:
                password = user[1]

            user_dict = {
                "phone": user[0],
                "password": password,
                "nickname": user[2],
                "created_at": str(user[3]),
                "last_login": str(user[4]) if user[4] else None,
                "is_active": user[5]
            }
            result.append(user_dict)

        return jsonify({
            "status": "success",
            "message": "获取所有学生信息成功",
            "count": len(result),
            "data": result
        })

    except Exception as e:
        current_app.request_logger.error(
            f"❌ 管理员获取所有学生信息接口处理失败：{str(e)}",
            extra={'request_id': g.request_id},
            exc_info=True
        )
        return jsonify({
            "status": "error",
            "message": f"服务器错误：{str(e)}"
        }), 500

    finally:
        if db_session:
            try:
                run_async_task(db_session.close())
            except Exception:
                pass

        if db_session_generator:
            try:
                run_async_task(db_session_generator.aclose())
            except Exception:
                pass









# ------------------------------ 教师端接口（路由添加 /tea/ 后缀） ------------------------------
@auth.route('/tea/register', methods=['POST','OPTIONS'])
def teacher_register():
    # 还是暴力解决跨域
    if request.method == "OPTIONS":
        # 使用 jsonify 创建空响应，然后添加头部
        response = jsonify({})
        response.headers.add("Access-Control-Allow-Origin", "*")
        response.headers.add("Access-Control-Allow-Headers", "*")
        response.headers.add("Access-Control-Allow-Methods", "*")
        response.headers.add("Access-Control-Max-Age", "3600")
        return response



    """教师注册接口（路由：/api/auth/tea/register）"""
    db_session_generator = None
    db_session = None

    try:
        input_data = request.get_json()
        if not input_data:
            return jsonify({
                "status": "error",
                "message": "请求体不能为空"
            }), 400

        register_data = TeacherRegisterRequest(**input_data)

        current_app.request_logger.info(
            f"📥 接收教师注册请求 - 手机号：{register_data.phone}，姓名：{register_data.teacher_name}",
            extra={'request_id': g.request_id}
        )

        db_session_generator = get_db()
        db_session = run_async_task(db_session_generator.__anext__())

        existing_teacher = run_async_task(
            db_session.get(Teacher, register_data.phone)
        )

        if existing_teacher:
            return jsonify({
                "status": "error",
                "message": "该手机号已注册教师账号"
            }), 400

        new_teacher = Teacher(
            phone=register_data.phone,
            teacher_name=register_data.teacher_name
        )
        new_teacher.set_password(register_data.password)

        db_session.add(new_teacher)
        run_async_task(db_session.commit())

        current_app.request_logger.info(
            f"🎉 教师 {register_data.phone}（{register_data.teacher_name}）注册成功",
            extra={'request_id': g.request_id}
        )

        return jsonify({
            "status": "success",
            "message": "教师注册成功",
            "data": new_teacher.to_dict()
        })

    except ValidationError as e:
        current_app.request_logger.error(
            f"❌ 教师注册参数校验失败：{e.errors()}",
            extra={'request_id': g.request_id}
        )
        return jsonify({
            "status": "error",
            "message": "请求参数错误",
            "errors": e.errors()
        }), 400

    except IntegrityError as e:
        run_async_task(db_session.rollback())
        current_app.request_logger.error(
            f"❌ 教师注册数据库错误：{str(e)}",
            extra={'request_id': g.request_id}
        )
        return jsonify({
            "status": "error",
            "message": "该手机号已注册教师账号"
        }), 400

    except Exception as e:
        if db_session:
            run_async_task(db_session.rollback())
        current_app.request_logger.error(
            f"❌ 教师注册接口处理失败：{str(e)}",
            extra={'request_id': g.request_id},
            exc_info=True
        )
        return jsonify({
            "status": "error",
            "message": f"服务器错误：{str(e)}"
        }), 500

    finally:
        if db_session:
            try:
                run_async_task(db_session.close())
            except Exception:
                pass

        if db_session_generator:
            try:
                run_async_task(db_session_generator.aclose())
            except Exception:
                pass


@auth.route('/tea/login', methods=['POST','OPTIONS'])
def teacher_login():
    # 还是暴力解决跨域
    if request.method == "OPTIONS":
        # 使用 jsonify 创建空响应，然后添加头部
        response = jsonify({})
        response.headers.add("Access-Control-Allow-Origin", "*")
        response.headers.add("Access-Control-Allow-Headers", "*")
        response.headers.add("Access-Control-Allow-Methods", "*")
        response.headers.add("Access-Control-Max-Age", "3600")
        return response

    """教师登录接口（路由：/api/auth/tea/login）"""
    db_session_generator = None
    db_session = None

    try:
        input_data = request.get_json()
        if not input_data:
            return jsonify({
                "status": "error",
                "message": "请求体不能为空"
            }), 400

        login_data = TeacherLoginRequest(**input_data)

        current_app.request_logger.info(
            f"📥 接收教师登录请求 - 手机号：{login_data.phone}",
            extra={'request_id': g.request_id}
        )

        db_session_generator = get_db()
        db_session = run_async_task(db_session_generator.__anext__())

        teacher = run_async_task(
            db_session.get(Teacher, login_data.phone)
        )

        if not teacher:
            return jsonify({
                "status": "error",
                "message": "手机号或密码错误"
            }), 401

        if not teacher.check_password(login_data.password):
            return jsonify({
                "status": "error",
                "message": "手机号或密码错误"
            }), 401

        if not teacher.is_active:
            return jsonify({
                "status": "error",
                "message": "教师账户已被禁用"
            }), 403

        teacher.update_last_login()
        run_async_task(db_session.commit())

        current_app.request_logger.info(
            f"🎉 教师 {login_data.phone} 登录成功",
            extra={'request_id': g.request_id}
        )

        return jsonify({
            "status": "success",
            "message": "教师登录成功",
            "data": teacher.to_dict()
        })

    except ValidationError as e:
        current_app.request_logger.error(
            f"❌ 教师登录参数校验失败：{e.errors()}",
            extra={'request_id': g.request_id}
        )
        return jsonify({
            "status": "error",
            "message": "请求参数错误",
            "errors": e.errors()
        }), 400

    except Exception as e:
        if db_session:
            run_async_task(db_session.rollback())
        current_app.request_logger.error(
            f"❌ 教师登录接口处理失败：{str(e)}",
            extra={'request_id': g.request_id},
            exc_info=True
        )
        return jsonify({
            "status": "error",
            "message": f"服务器错误：{str(e)}"
        }), 500

    finally:
        if db_session:
            try:
                run_async_task(db_session.close())
            except Exception:
                pass

        if db_session_generator:
            try:
                run_async_task(db_session_generator.aclose())
            except Exception:
                pass


@auth.route('/tea/info/<phone>', methods=['GET'])
def get_teacher_info(phone):
    """获取教师信息接口（路由：/api/auth/tea/info/<phone>）"""
    db_session_generator = None
    db_session = None

    try:
        current_app.request_logger.info(
            f"📥 接收获取教师信息请求 - 手机号：{phone}",
            extra={'request_id': g.request_id}
        )

        db_session_generator = get_db()
        db_session = run_async_task(db_session_generator.__anext__())

        teacher = run_async_task(
            db_session.get(Teacher, phone)
        )

        if not teacher:
            return jsonify({
                "status": "error",
                "message": "教师不存在"
            }), 404

        return jsonify({
            "status": "success",
            "message": "获取教师信息成功",
            "data": teacher.to_dict()
        })

    except Exception as e:
        current_app.request_logger.error(
            f"❌ 获取教师信息接口处理失败：{str(e)}",
            extra={'request_id': g.request_id},
            exc_info=True
        )
        return jsonify({
            "status": "error",
            "message": f"服务器错误：{str(e)}"
        }), 500

    finally:
        if db_session:
            try:
                run_async_task(db_session.close())
            except Exception:
                pass

        if db_session_generator:
            try:
                run_async_task(db_session_generator.aclose())
            except Exception:
                pass


@auth.route('/tea/admin/teachers', methods=['GET'])
def admin_get_all_teachers():
    """管理员获取所有教师信息接口（包含密码）（路由：/api/auth/tea/admin/teachers）"""
    db_session_generator = None
    db_session = None

    try:
        current_app.request_logger.info(
            f"📥 接收管理员获取所有教师信息请求",
            extra={'request_id': g.request_id}
        )

        db_session_generator = get_db()
        db_session = run_async_task(db_session_generator.__anext__())

        teachers = run_async_task(
            db_session.execute(
                text("""
                SELECT phone, password_hash, teacher_name, created_at, last_login, is_active 
                FROM rust_memory_agent.teachers
                """)
            )
        ).fetchall()

        result = []
        for teacher in teachers:
            password = None
            try:
                if teacher[1]:  # 解析Teacher模型的密码哈希（JSON格式存储）
                    encrypted_data = json.loads(teacher[1])
                    password = Teacher._simple_decrypt(encrypted_data)
            except Exception as decrypt_err:
                current_app.request_logger.warning(
                    f"⚠️  解析教师 {teacher[0]} 密码失败：{str(decrypt_err)}",
                    extra={'request_id': g.request_id}
                )
                password = teacher[1]

            teacher_dict = {
                "phone": teacher[0],
                "password": password,
                "teacher_name": teacher[2],
                "created_at": str(teacher[3]),
                "last_login": str(teacher[4]) if teacher[4] else None,
                "is_active": teacher[5]
            }
            result.append(teacher_dict)

        return jsonify({
            "status": "success",
            "message": "获取所有教师信息成功",
            "count": len(result),
            "data": result
        })

    except Exception as e:
        current_app.request_logger.error(
            f"❌ 管理员获取所有教师信息接口处理失败：{str(e)}",
            extra={'request_id': g.request_id},
            exc_info=True
        )
        return jsonify({
            "status": "error",
            "message": f"服务器错误：{str(e)}"
        }), 500

    finally:
        if db_session:
            try:
                run_async_task(db_session.close())
            except Exception:
                pass

        if db_session_generator:
            try:
                run_async_task(db_session_generator.aclose())
            except Exception:
                pass


# 就是到这一块