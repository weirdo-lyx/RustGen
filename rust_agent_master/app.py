# Web应用主入口
from flask import Flask, render_template, request, jsonify, session, redirect, url_for, g
from openai import OpenAI, AuthenticationError, APIError
from requests import Timeout
import asyncio
import random
import string
import time  # 用于生成时间戳唯一标识
import uuid
from main import KnowledgeExplanationAgent
from config import (
    APP_HOST,
    APP_PORT,
    DEBUG_MODE,
    FLASK_SECRET_KEY,
    SPARK_API_KEY,
    SPARK_BASE_URL,
    SPARK_MODEL,
    SPARK_MODEL_DISPLAY,
)
from model_status import model_status
from multimodal_enhancer import multimodal_enhancer
from knowledge_enhancer import zhiyuan_enhancer
from user_model import get_user_db
import requests
import json
import os
import re
import sys
import threading
from functools import wraps
from tempfile import NamedTemporaryFile
import subprocess
# 导入性能计时器
from performance_timer import global_timer, StepTimer
from env_loader import load_project_env

loaded_env = load_project_env()
if loaded_env:
    print(f"已加载环境变量文件: {loaded_env}")

app = Flask(__name__)
app.config['SECRET_KEY'] = FLASK_SECRET_KEY


@app.before_request
def ensure_request_id():
    """兼容 memory_mentor 蓝图的请求日志链路。"""
    if not hasattr(g, 'request_id'):
        g.request_id = str(uuid.uuid4())


def init_memory_mentor_integration(app):
    """把 memory_mentor 的蓝图和数据库能力并入当前 Flask 服务。"""
    try:
        project_parent = os.path.dirname(os.path.abspath(os.path.dirname(__file__)))
        if project_parent not in sys.path:
            sys.path.insert(0, project_parent)

        from rust_agent_master.memory_mentor.app.utils.global_loop_manager import get_global_loop, set_global_loop

        try:
            get_global_loop()
        except Exception:
            loop = asyncio.new_event_loop()
            set_global_loop(loop)

        from rust_agent_master.memory_mentor.app import create_app as create_memory_mentor_app
        mentor_app = create_memory_mentor_app()
        if not mentor_app:
            print("memory_mentor 子应用初始化失败，跳过蓝图合并")
            return

        for key, value in mentor_app.config.items():
            app.config.setdefault(key, value)

        if hasattr(mentor_app, 'async_engine'):
            app.async_engine = mentor_app.async_engine
        if hasattr(mentor_app, 'async_session_factory'):
            app.async_session_factory = mentor_app.async_session_factory
        if hasattr(mentor_app, 'request_logger'):
            app.request_logger = mentor_app.request_logger
        if hasattr(mentor_app, 'shutdown_global_resources'):
            app.shutdown_global_resources = mentor_app.shutdown_global_resources

        from rust_agent_master.memory_mentor.app.routes.auth import auth as mentor_auth_bp
        from rust_agent_master.memory_mentor.app.routes.interaction import interaction_bp
        from rust_agent_master.memory_mentor.app.routes.tea_stu_view import teacher_student_bp

        app.register_blueprint(mentor_auth_bp)
        app.register_blueprint(interaction_bp)
        app.register_blueprint(teacher_student_bp, url_prefix='/api/tea-stu')
        print("memory_mentor 蓝图已并入当前服务")
    except Exception as e:
        print(f"memory_mentor 蓝图并入失败: {str(e)}")


init_memory_mentor_integration(app)

# 初始化知识解释智能体
agent = KnowledgeExplanationAgent()


def preload_resources():
    """
    预加载模型和FAISS索引，避免用户第一个问题时的延迟
    """
    try:
        print("开始预加载资源...")
        # 预加载retriever资源
        if hasattr(agent, 'retriever') and hasattr(agent.retriever, '_ensure_resources_loaded'):
            print("正在预加载检索器模型和FAISS索引...")
            agent.retriever._ensure_resources_loaded()
            print("检索器资源预加载完成")
        else:
            print("检索器不存在或没有_ensure_resources_loaded方法")

        # 这里可以添加其他需要预加载的资源
        print("所有资源预加载完成")
    except Exception as e:
        print(f"预加载资源时出错: {str(e)}")


def login_required(f):
    """登录验证装饰器"""

    @wraps(f)
    def decorated_function(*args, **kwargs):
        if 'user_id' not in session:
            return redirect(url_for('login'))
        return f(*args, **kwargs)

    return decorated_function


def sync_login_total_to_session(increment=False):
    """同步系统累计登录人次到当前会话。"""
    try:
        user_db = get_user_db()
        if increment:
            user_db.increment_login_total()
        session['login_total_count'] = user_db.get_login_total()
    except Exception as e:
        print(f"同步登录人次失败: {str(e)}")
        session.setdefault('login_total_count', 0)


def finalize_login_session(user_id, user_role, user_name):
    """统一写入登录态，并在成功登录后累计登录人次。"""
    session['user_id'] = user_id
    session['user_role'] = user_role
    session['user_name'] = user_name
    sync_login_total_to_session(increment=True)


@app.route('/')
def index():
    """重定向到登录页面"""
    return redirect(url_for('login'))


@app.route('/login', methods=['GET', 'POST'])
def login():
    """登录页面（保留页面渲染，核心逻辑转发到第二份接口）"""
    # 把常量提到函数外层（避免重复定义，更规范）
    SECOND_API_BASE = f"{request.host_url.rstrip('/')}/api/auth"
    REQUEST_TIMEOUT = 15

    if request.method == 'POST':
        try:
            data = request.get_json()
            phone = data.get('username')  # 前端字段名不变，对应手机号
            password = data.get('password')
            role = data.get('role', 'student')  # 前端传role，无则默认student

            # 1. 保留原有硬编码默认账号逻辑（admin/student/teacher）
            default_users = {
                'admin': {'password': '123456', 'role': 'admin', 'name': '管理员'},
                'student': {'password': '123456', 'role': 'student', 'name': '学生'},
                'teacher': {'password': '123456', 'role': 'teacher', 'name': '教师'}
            }
            if phone in default_users and default_users[phone]['password'] == password:
                user_info = default_users[phone]
                finalize_login_session(
                    user_id=phone,
                    user_role=user_info['role'],
                    user_name=user_info['name']
                )
                return jsonify({'status': 'success', 'redirect': '/dashboard'})

            # 2. 非默认账号：按角色分离处理（管理员单独分支，预留扩展）
            if role == 'admin':
                # 管理员逻辑：预留扩展（不转发到学生/教师接口）
                # 后续可扩展：新增管理员专属接口 /api/auth/admin/login
                return jsonify({
                    'status': 'error',
                    'message': '管理员账号仅支持系统默认账号，暂不支持自定义注册'
                }), 403

            elif role == 'teacher':
                # 教师：转发到教师专属接口
                login_url = f"{SECOND_API_BASE}/tea/login"
                req_data = {"phone": phone, "password": password}

            else:
                # 学生：优先使用本地数据库认证，避免依赖9999服务
                user_db = get_user_db()
                user = user_db.authenticate_user(phone, password)
                if user:
                    finalize_login_session(
                        user_id=user['phone'],
                        user_role='student',
                        user_name=user['name'] or phone
                    )
                    return jsonify({'status': 'success', 'redirect': '/dashboard'})

                login_url = f"{SECOND_API_BASE}/login"
                req_data = {"phone": phone, "password": password}

            # 3. 调用对应角色的接口（仅学生/教师执行）
            response = requests.post(
                login_url,
                json=req_data,
                timeout=REQUEST_TIMEOUT
            )

            # 4. 解析接口返回结果
            res_data = response.json()
            if response.status_code == 200 and res_data.get('status') == 'success':
                user_data = res_data.get('data', {})
                # 按角色匹配名称字段（学生取nickname，教师取teacher_name）
                display_name = (
                    user_data.get('teacher_name')
                    if role == 'teacher'
                    else user_data.get('nickname')
                ) or phone
                finalize_login_session(
                    user_id=phone,
                    user_role=role,
                    user_name=display_name
                )
                return jsonify({'status': 'success', 'redirect': '/dashboard'})
            else:
                error_msg = res_data.get('message', '用户名或密码错误')
                return jsonify({'status': 'error', 'message': error_msg}), 401

        except requests.exceptions.Timeout:
            return jsonify({'status': 'error', 'message': '登录请求超时，请重试'}), 500
        except requests.exceptions.ConnectionError:
            return jsonify({'status': 'error', 'message': '无法连接到认证服务，请稍后再试'}), 500
        except ValueError:
            return jsonify({'status': 'error', 'message': '认证服务返回了无效响应，请稍后再试'}), 500
        except Exception as e:
            return jsonify({'status': 'error', 'message': f'登录失败：{str(e)}'}), 500

    # GET方法保留原有逻辑：返回登录页面
    return render_template('login.html')


@app.route('/register', methods=['GET', 'POST'])
def register():
    """注册页面（保留页面渲染，核心逻辑转发到第二份接口）"""
    SECOND_API_BASE = f"{request.host_url.rstrip('/')}/api/auth"
    REQUEST_TIMEOUT = 15

    if request.method == 'POST':
        try:
            data = request.get_json()
            phone = data.get('phone')
            password = data.get('password')
            name = data.get('name')
            role = data.get('role', 'student')  # 默认角色为学生

            # 1. 核心：管理员角色禁止注册（预留扩展入口）
            if role == 'admin':
                return jsonify({
                    'status': 'error',
                    'message': '管理员账号仅支持系统配置，暂不支持自主注册'
                }), 403

            # 2. 保留原有输入验证逻辑（仅学生/教师）
            if not phone or not password or not name:
                return jsonify({'status': 'error', 'message': '所有字段都是必填的'}), 400
            if len(password) < 6:
                return jsonify({'status': 'error', 'message': '密码长度至少为6位'}), 400

            # 3. 按角色分离：学生/教师各自转发（管理员已提前拦截）
            if role == 'teacher':
                register_url = f"{SECOND_API_BASE}/tea/register"
                req_data = {
                    "phone": phone,
                    "password": password,
                    "teacher_name": name  # 教师专属字段
                }
            else:
                # 学生直接写本地数据库，避免依赖9999服务
                user_db = get_user_db()
                success, message = user_db.create_user(phone, password, name, role)
                if success:
                    return jsonify({'status': 'success', 'message': '注册成功，请登录'})
                return jsonify({'status': 'error', 'message': message}), 400

            # 4. 调用注册接口（仅学生/教师）
            response = requests.post(
                register_url,
                json=req_data,
                timeout=REQUEST_TIMEOUT
            )

            # 5. 解析返回结果
            res_data = response.json()
            if response.status_code == 200 and res_data.get('status') == 'success':
                return jsonify({'status': 'success', 'message': '注册成功，请登录'})
            else:
                error_msg = res_data.get('message', '注册失败')
                return jsonify({'status': 'error', 'message': error_msg}), 400

        except requests.exceptions.Timeout:
            return jsonify({'status': 'error', 'message': '注册请求超时，请重试'}), 500
        except requests.exceptions.ConnectionError:
            return jsonify({'status': 'error', 'message': '无法连接到认证服务，请稍后再试'}), 500
        except ValueError:
            return jsonify({'status': 'error', 'message': '认证服务返回了无效响应，请稍后再试'}), 500
        except Exception as e:
            return jsonify({'status': 'error', 'message': f'注册失败：{str(e)}'}), 500

    # GET方法保留原有逻辑：返回注册页面
    return render_template('register.html')


# ========================================================================================================================================================================
# 断开一下
# ========================================================================================================================================================================

@app.route('/logout')
def logout():
    """登出"""
    session.clear()
    return redirect(url_for('login'))


@app.route('/dashboard')
@login_required
def dashboard():
    """主页面（需要登录）"""
    user_role = session.get('user_role', 'student')
    sync_login_total_to_session()

    # 根据用户角色重定向到不同的页面
    if user_role == 'teacher':
        return render_template('teacher_dashboard.html', user=session)
    elif user_role == 'admin':
        return render_template('admin_dashboard.html', user=session)
    else:  # 默认为学生
        return render_template('index.html', user=session)


@app.route('/code_editor')
@login_required
def code_editor():
    return render_template('code_editor.html', user=session)


@app.route('/code_editor_question_usedb')
@login_required
def show_exercise_query():
    return render_template('code_editor_question_usedb.html', user=session)


# 新增：历史题目查询页面的渲染路由（页面跳转用）
@app.route('/history_questions')
@login_required  # 必须登录才能访问，与现有权限逻辑一致
def show_history_questions():
    """
    渲染历史题目查询页面（history_questions.html）
    作用：用户点击“查询历史题目”按钮时，跳转至此页面
    """
    # 将当前登录用户的session信息传递给前端（用于获取student_no）
    return render_template('history_questions.html', user=session)


# 下面是教师端的路由
@app.route('/teacher/students_analyse')
@login_required
def show_students_analysis():
    """渲染学生分析页面（students_analysis.html）"""
    sync_login_total_to_session()
    return render_template('teacher_students_analyse.html', user=session)  # 传入user保持页面登录态一致


@app.route('/teacher/dashboard')
@login_required
def show_teacher_dashboard():
    """渲染教师端概览页面（teacher_dashboard.html）"""
    sync_login_total_to_session()
    return render_template('teacher_dashboard.html', user=session)  # 传入user保持页面登录态一致


@app.route('/teacher/class_analyse')
@login_required
def show_class_analysis():
    """渲染班级分析页面（class_analysis.html）"""
    sync_login_total_to_session()
    return render_template('teacher_class_analyse.html', user=session)  # 传入user保持页面登录态一致


@app.route('/teacher/content')
@login_required
def show_content_management():
    """渲染内容管理页面（teacher_content_manage.html）"""
    sync_login_total_to_session()
    return render_template('teacher_content_manage.html', user=session)  # 传入user保持页面登录态一致


@app.route('/teacher/student/detail')
@login_required
def teacher_student_detail():
    """教师查看学生详情页面"""
    # 检查用户会话
    user_id = session.get('user_id')
    user_role = session.get('user_role')
    user_name = session.get('user_name')

    if not user_id:
        return redirect(url_for('index'))

    user_info = {
        'user_id': user_id,
        'user_role': user_role,
        'user_name': user_name
    }

    return render_template('teacher_student_detail.html', user=user_info)


# 教师端路由结束


# 新增：历史数据页面路由
@app.route('/history')
@login_required
def show_history():
    """渲染历史数据页面（history.html）"""
    return render_template('history.html', user=session)  # 传入user保持页面登录态一致


@app.route('/personalized_practice')
@login_required
def show_personalized_practice():
    """渲染个性化题目生成页面（personalized_practice.html）"""
    return render_template('personalized_practice.html', user=session)  # 传入user保持页面登录态一致


@app.route('/api/personalized_guidance_report', methods=['GET'])
@login_required
def personalized_guidance_report():
    """优先返回代码分析生成的指导报告，其次回退到本地练习数据总结。"""
    from db_config import execute_query

    student_no = request.args.get('student_no', '').strip()
    if not student_no:
        return jsonify({
            "status": "error",
            "message": "学生编号不能为空"
        }), 400

    try:
        report_rows = execute_query(
            """
            SELECT guidance_report, update_time
            FROM rust_memory_agent.student_comprehensive_guidance_report
            WHERE student_no = %s AND is_enabled = TRUE
            ORDER BY update_time DESC
            LIMIT 1
            """,
            (student_no,),
            fetch=True
        ) or []

        if report_rows:
            return jsonify({
                "status": "success",
                "data": {
                    "student_no": student_no,
                    "guidance_report": report_rows[0][0]
                }
            })

        code_analysis_rows = execute_query(
            """
            SELECT grade, knowledge_mastery, code_error, evaluate_report, advice, update_time
            FROM rust_memory_agent.student_code_analysis
            WHERE student_no = %s
            ORDER BY update_time DESC
            LIMIT 3
            """,
            (student_no,),
            fetch=True
        ) or []

        if code_analysis_rows:
            latest_grade = code_analysis_rows[0][0]
            latest_mastery = code_analysis_rows[0][1] or "暂无知识点掌握说明"
            latest_errors = code_analysis_rows[0][2] or "暂无错误记录"
            latest_evaluation = code_analysis_rows[0][3] or "暂无综合评估"
            latest_advice = code_analysis_rows[0][4] or "暂无练习建议"

            trend_lines = []
            for idx, row in enumerate(code_analysis_rows, 1):
                trend_lines.append(
                    f"{idx}. 得分 {row[0]}，知识点掌握：{row[1] or '暂无'}，建议：{row[4] or '暂无'}"
                )

            guidance_report = (
                f"学生 {student_no} 的代码分析练习指导报告\n\n"
                f"一、最近一次代码分析概况\n"
                f"- 最新得分：{latest_grade}\n"
                f"- 知识点掌握情况：{latest_mastery}\n"
                f"- 当前主要问题：{latest_errors}\n"
                f"- 综合评估：{latest_evaluation}\n\n"
                f"二、近期表现趋势\n"
                + "\n".join(trend_lines)
                + "\n\n三、下一步练习建议\n"
                f"- 优先根据最新建议继续练习：{latest_advice}\n"
                f"- 完成练习后，重点复查本次暴露的问题是否已经修正。\n"
                f"- 若后续再次提交代码分析，系统会优先显示新的综合指导报告。\n"
            )

            return jsonify({
                "status": "success",
                "data": {
                    "student_no": student_no,
                    "guidance_report": guidance_report
                }
            })

        knowledge_rows = execute_query(
            """
            SELECT skc.knowledge_id, COALESCE(dk.knowledge_name, '未知知识点') AS knowledge_name,
                   COALESCE(skc.question_count, 0) AS question_count,
                   skc.last_question_ts
            FROM rust_memory_agent.student_knowledge_count skc
            LEFT JOIN rust_memory_agent.dict_knowledge dk
              ON dk.knowledge_id = skc.knowledge_id
            WHERE skc.student_no = %s
            ORDER BY skc.question_count DESC, skc.last_question_ts DESC NULLS LAST
            LIMIT 5
            """,
            (student_no,),
            fetch=True
        ) or []

        ask_rows = execute_query(
            """
            SELECT COUNT(*)
            FROM rust_memory_agent.student_ask_questions
            WHERE student_no = %s
            """,
            (student_no,),
            fetch=True
        ) or [(0,)]

        total_questions = ask_rows[0][0] if ask_rows else 0

        if knowledge_rows:
            focus_points = [row[1] for row in knowledge_rows[:3]]
            focus_text = "、".join(focus_points)
            detail_lines = []
            for idx, row in enumerate(knowledge_rows, 1):
                detail_lines.append(
                    f"{idx}. {row[1]}：近期相关提问 {row[2]} 次"
                )

            guidance_report = (
                f"学生 {student_no} 的本地练习指导报告\n\n"
                f"一、学习概况\n"
                f"- 当前累计提问记录：{total_questions} 次\n"
                f"- 近期重点关注知识点：{focus_text}\n\n"
                f"二、建议优先强化的知识点\n"
                + "\n".join(detail_lines)
                + "\n\n三、练习建议\n"
                f"- 先围绕 {focus_text} 完成基础题，重点巩固变量、语法和输出结果。\n"
                f"- 每道题优先完成 main 函数中的核心逻辑，再检查输出是否符合题意。\n"
                f"- 若再次出错，优先排查变量声明、类型匹配、借用与控制流是否正确。\n"
            )
        else:
            guidance_report = (
                f"学生 {student_no} 的本地练习指导报告\n\n"
                "一、学习概况\n"
                "- 暂未查询到历史练习数据，当前使用通用入门指导。\n\n"
                "二、建议优先练习的基础知识点\n"
                "1. 变量声明与可变变量\n"
                "2. 基本数据类型与输出\n"
                "3. 条件判断与循环\n"
                "4. 函数、结构体与模式匹配\n\n"
                "三、练习建议\n"
                "- 从简单题开始，先确保代码能编译和运行。\n"
                "- 每次练习都明确输入数据、处理逻辑和最终输出。\n"
                "- 完成基础题后，再逐步尝试所有权、借用、Vec 和 Result 等中级内容。\n"
            )

        return jsonify({
            "status": "success",
            "data": {
                "student_no": student_no,
                "guidance_report": guidance_report
            }
        })
    except Exception as e:
        return jsonify({
            "status": "error",
            "message": f"生成练习指导报告失败：{str(e)}"
        }), 500


@app.route('/api/chat', methods=['POST'])
@login_required
def chat():
    """聊天API接口"""
    try:
        data = request.get_json()
        user_id = session.get('user_id', 'anonymous')
        message = data.get('message', '').strip()
        preferred_model = data.get('model', None)  # 获取用户选择的模型

        if not message:
            return jsonify({
                'status': 'error',
                'message': '消息不能为空'
            }), 400

        # 重置性能计时器
        global_timer.reset()

        with StepTimer("完整问答流程"):
            # 调用知识解释智能体处理问题
            with StepTimer("智能体处理问题"):
                result = agent.process_question(user_id, message, preferred_model=preferred_model)

        # 保存并打印性能报告
        global_timer.save_report(message, result.get('content', ''))
        global_timer.print_summary()

        return jsonify(result)

    except Exception as e:
        # 即使出错也要保存性能报告
        try:
            global_timer.save_report(message or "", f"错误: {str(e)}")
        except:
            pass
        return jsonify({
            'status': 'error',
            'message': f'服务器错误: {str(e)}'
        }), 500


@app.route('/api/status')
def status():
    """系统状态检查"""
    return jsonify({
        'status': 'success',
        'message': '系统运行正常',
        'version': '1.0.0',
        'model_status': model_status.get_status_summary()
    })


@app.route('/api/export', methods=['POST'])
def export_chat():
    """导出聊天记录"""
    try:
        data = request.get_json()
        chat_history = data.get('history', [])

        # 生成导出文件
        export_data = {
            'timestamp': data.get('timestamp'),
            'user_id': data.get('user_id'),
            'history': chat_history
        }

        return jsonify({
            'status': 'success',
            'data': export_data
        })

    except Exception as e:
        return jsonify({
            'status': 'error',
            'message': f'导出失败: {str(e)}'
        }), 500


@app.route('/api/knowledge', methods=['GET'])
def get_knowledge():
    """获取知识库信息"""
    try:
        # 这里可以返回知识库统计信息
        return jsonify({
            'status': 'success',
            'data': {
                'total_docs': len(agent.retriever.knowledge_base),
                'categories': ['definition', 'usage', 'error_debug', 'comparison', 'faq']
            }
        })

    except Exception as e:
        return jsonify({
            'status': 'error',
            'message': f'获取知识库信息失败: {str(e)}'
        }), 500


@app.route('/api/session/<session_id>', methods=['GET'])
def get_session(session_id):
    """获取会话信息"""
    try:
        context = agent.context_manager.get_context(session_id)
        summary = agent.context_manager.get_session_summary(session_id)

        return jsonify({
            'status': 'success',
            'data': {
                'context': context,
                'summary': summary
            }
        })

    except Exception as e:
        return jsonify({
            'status': 'error',
            'message': f'获取会话信息失败: {str(e)}'
        }), 500


@app.route('/api/session/<session_id>', methods=['DELETE'])
def clear_session(session_id):
    """清空会话"""
    try:
        agent.context_manager.clear_context(session_id)

        return jsonify({
            'status': 'success',
            'message': '会话已清空'
        })

    except Exception as e:
        return jsonify({
            'status': 'error',
            'message': f'清空会话失败: {str(e)}'
        }), 500


@app.route('/api/storage/stats', methods=['GET'])
@login_required
def get_storage_stats():
    """获取存储统计信息"""
    try:
        stats = agent.context_manager.get_storage_stats()
        return jsonify({
            'status': 'success',
            'stats': stats
        })
    except Exception as e:
        return jsonify({
            'status': 'error',
            'message': f'获取存储统计失败: {str(e)}'
        }), 500


@app.route('/api/render', methods=['POST'])
def render_markdown():
    """渲染Markdown为HTML"""
    try:
        data = request.get_json()
        markdown_content = data.get('markdown', '')

        if not markdown_content:
            return jsonify({
                'status': 'error',
                'message': 'Markdown内容不能为空'
            }), 400

        # 使用多模态增强器
        enhanced_content = multimodal_enhancer.enhance_content(markdown_content)

        return jsonify({
            'status': 'success',
            'html': enhanced_content['enhanced_html'],
            'code_blocks': enhanced_content['code_blocks'],
            'mermaid_diagrams': enhanced_content['mermaid_diagrams'],
            'tables': enhanced_content['tables']
        })

    except Exception as e:
        return jsonify({
            'status': 'error',
            'message': f'渲染失败: {str(e)}'
        }), 500


@app.route('/api/multimodal/styles')
def get_multimodal_styles():
    """获取多模态增强样式"""
    try:
        css_styles = multimodal_enhancer.generate_css_styles()
        return jsonify({
            'status': 'success',
            'css': css_styles
        })
    except Exception as e:
        return jsonify({
            'status': 'error',
            'message': f'获取样式失败: {str(e)}'
        }), 500


@app.route('/api/multimodal/scripts')
def get_multimodal_scripts():
    """获取多模态增强脚本"""
    try:
        js_functions = multimodal_enhancer.generate_js_functions()
        return jsonify({
            'status': 'success',
            'javascript': js_functions
        })
    except Exception as e:
        return jsonify({
            'status': 'error',
            'message': f'获取脚本失败: {str(e)}'
        }), 500


@app.route('/api/zhiyuan/stats', methods=['GET'])
@login_required
def get_zhiyuan_stats():
    """获取智源研究院知识统计"""
    try:
        stats = zhiyuan_enhancer.get_knowledge_statistics()
        return jsonify({
            'status': 'success',
            'stats': stats
        })
    except Exception as e:
        return jsonify({
            'status': 'error',
            'message': f'获取统计信息失败: {str(e)}'
        }), 500


@app.route('/api/run_rust_code', methods=['POST'])
@login_required
def run_rust_code():
    """运行Rust代码并返回结果"""
    try:
        data = request.get_json()
        code = data.get('code', '')
        if not code:
            return jsonify({'status': 'error', 'message': '代码不能为空'}), 400
        # 写入临时文件
        with NamedTemporaryFile('w', encoding='utf-8', suffix='.rs', delete=False) as f:
            f.write(code)
            rust_file = f.name
        exe_file = rust_file[:-3] + '.exe'
        # 编译
        compile_proc = subprocess.run(['rustc', rust_file, '-o', exe_file], capture_output=True, text=True, timeout=10)
        if compile_proc.returncode != 0:
            return jsonify({'status': 'error', 'message': '编译错误', 'stderr': compile_proc.stderr})
        # 运行
        run_proc = subprocess.run([exe_file], capture_output=True, text=True, timeout=5)
        return jsonify({'status': 'success', 'stdout': run_proc.stdout, 'stderr': run_proc.stderr})
    except subprocess.TimeoutExpired:
        return jsonify({'status': 'error', 'message': '运行超时'}), 500
    except Exception as e:
        return jsonify({'status': 'error', 'message': f'运行失败: {str(e)}'}), 500

SPARK_CONFIG = {
    "api_key": SPARK_API_KEY,
    "base_url": SPARK_BASE_URL,
    "model": SPARK_MODEL,
    "model_display": SPARK_MODEL_DISPLAY,
    "temperature": 0.9,
    "timeout": 60
}


def _extract_markdown_json_block(content):
    """提取```json```代码块中的内容。"""
    match = re.search(r"```json\s*(.*?)\s*```", content, re.DOTALL | re.IGNORECASE)
    if match:
        return match.group(1).strip()
    return content.strip()


def _extract_object_fields(content):
    """从不完全合法的对象文本中提取题目字段。"""
    field_order = ["question", "code", "answer", "explanation"]
    result = {}
    for idx, field in enumerate(field_order):
        next_field = field_order[idx + 1] if idx + 1 < len(field_order) else None
        if next_field:
            pattern = rf'"{field}"\s*:\s*"(.*?)"\s*,\s*"{next_field}"\s*:'
        else:
            pattern = rf'"{field}"\s*:\s*"(.*?)"\s*\}}'
        match = re.search(pattern, content, re.DOTALL)
        if not match:
            return None
        result[field] = match.group(1).replace('\\"', '"').strip()
    return result


def _extract_array_items(content):
    """从文本中提取对象数组。"""
    objects = []
    for match in re.finditer(r"\{.*?\}", content, re.DOTALL):
        item = _extract_object_fields(match.group(0))
        if item:
            objects.append(item)
    return objects or None


def _extract_balanced_json_segment(content, expect_array=False):
    """提取首个括号平衡的 JSON 片段，忽略前后解释性文本。"""
    opener = "[" if expect_array else "{"
    closer = "]" if expect_array else "}"
    start = content.find(opener)
    if start == -1:
        return None

    depth = 0
    in_string = False
    escape = False

    for idx in range(start, len(content)):
        ch = content[idx]
        if escape:
            escape = False
            continue
        if ch == "\\":
            escape = True
            continue
        if ch == '"':
            in_string = not in_string
            continue
        if in_string:
            continue
        if ch == opener:
            depth += 1
        elif ch == closer:
            depth -= 1
            if depth == 0:
                return content[start:idx + 1]
    return None


def _parse_spark_json_content(content, expect_array=False):
    """优先标准JSON解析，失败时做字段级容错提取。"""
    cleaned = _extract_markdown_json_block(content)
    candidates = [cleaned]

    balanced = _extract_balanced_json_segment(cleaned, expect_array=expect_array)
    if balanced and balanced not in candidates:
        candidates.insert(0, balanced)

    for candidate in candidates:
        try:
            return json.loads(candidate)
        except json.JSONDecodeError:
            if expect_array:
                parsed = _extract_array_items(candidate)
            else:
                parsed = _extract_object_fields(candidate)
            if parsed:
                return parsed

    if expect_array:
        parsed = _extract_array_items(cleaned)
    else:
        parsed = _extract_object_fields(cleaned)
    if parsed:
        return parsed
    raise json.JSONDecodeError("Unable to parse Spark response", cleaned, 0)


def _normalize_question_text(text):
    """压缩题干文本，便于生成骨架注释。"""
    if not text:
        return "根据题目要求补全程序逻辑"
    text = re.sub(r"\s+", " ", str(text)).strip()
    return text[:120]


def _build_todo_skeleton(question_text):
    """统一生成带 TODO 的 main 函数骨架。"""
    summary = _normalize_question_text(question_text)
    return (
        "fn main() {\n"
        f"    // TODO: {summary}\n"
        "    // TODO: 在这里声明需要的变量或示例数据\n"
        "    // TODO: 在这里补全核心逻辑\n"
        "    // TODO: 按题目要求输出结果\n"
        "}\n"
    )


def _apply_code_skeleton(question_item):
    """强制把题目的 code 字段替换为 TODO 骨架。"""
    if not isinstance(question_item, dict):
        return question_item
    question_item['code'] = _build_todo_skeleton(question_item.get('question', ''))
    return question_item


def _build_fallback_question(knowledge_points, difficulty):
    """当大模型返回异常格式时，生成一题稳定可用的本地兜底练习。"""
    primary = knowledge_points[0] if knowledge_points else "变量声明"
    difficulty_text = difficulty or "中等"

    if primary in ["变量声明", "可变变量", "数据类型"]:
        question = (
            f"请编写一个 Rust 程序，在 `main` 中声明整数变量 `base = 12` 和可变变量 `count = 5`，"
            f"然后根据难度“{difficulty_text}”完成基础运算练习：先把 `count` 增加 3，再计算两者之和与差值，"
            "最后按清晰格式输出 `base`、更新后的 `count`、sum 和 diff。"
        )
        answer = (
            "fn main() {\n"
            "    let base = 12;\n"
            "    let mut count = 5;\n"
            "\n"
            "    count += 3;\n"
            "    let sum = base + count;\n"
            "    let diff = base - count;\n"
            "\n"
            "    println!(\"base = {}, count = {}, sum = {}, diff = {}\", base, count, sum, diff);\n"
            "}\n"
        )
        explanation = "这道题练习变量声明、可变变量、整数运算与输出格式化，适合作为基础巩固。"
    elif primary in ["所有权", "借用", "生命周期"]:
        question = (
            "请编写一个 Rust 程序，在 `main` 中定义字符串 `message = String::from(\"rust\")`，"
            "再通过不可变借用获取其长度，并输出原字符串和长度。要求题目体现所有权不转移、通过引用读取数据。"
        )
        answer = (
            "fn main() {\n"
            "    let message = String::from(\"rust\");\n"
            "    let length = message.len();\n"
            "\n"
            "    println!(\"message = {}, length = {}\", message, length);\n"
            "}\n"
        )
        explanation = "这道题对应所有权与借用的基础用法，重点是通过借用读取数据而不转移所有权。"
    else:
        question = (
            f"请围绕“{primary}”编写一个 Rust 小练习：在 `main` 中给定示例数据，完成核心逻辑并打印结果。"
            "要求只使用标准库，代码保持单文件、可直接运行。"
        )
        answer = (
            "fn main() {\n"
            "    let numbers = vec![2, 4, 6, 8];\n"
            "    let total: i32 = numbers.iter().sum();\n"
            "\n"
            "    println!(\"numbers = {:?}\", numbers);\n"
            "    println!(\"total = {}\", total);\n"
            "}\n"
        )
        explanation = f"这道题围绕“{primary}”设计，用固定示例数据帮助学生聚焦语法与核心逻辑。"

    return {
        "question": question,
        "code": _build_todo_skeleton(question),
        "answer": answer,
        "explanation": explanation,
    }


def _extract_focus_points_from_report(guidance_report):
    """从指导报告中提取优先练习的知识点。"""
    focus_points = []
    patterns = [
        r"近期重点关注知识点：([^\n]+)",
        r"建议优先练习的基础知识点\s*(.*?)(?:\n\n|\Z)",
        r"建议优先强化的知识点\s*(.*?)(?:\n\n|\Z)",
    ]

    for pattern in patterns:
        match = re.search(pattern, guidance_report, re.DOTALL)
        if not match:
            continue
        block = match.group(1)
        for raw_line in re.split(r"[\n、,，]", block):
            line = re.sub(r"^\s*[-\d\.]+\s*", "", raw_line).strip()
            if line:
                focus_points.append(line)

    normalized = []
    seen = set()
    for point in focus_points:
        clean = re.sub(r"\s+", "", point)
        if clean and clean not in seen:
            normalized.append(point.strip())
            seen.add(clean)
    return normalized[:4]


def _point_aliases(point):
    """为知识点生成关键词别名，用于匹配题目相关性。"""
    aliases = {point.lower(), re.sub(r"\s+", "", point.lower())}
    mapping = {
        '变量': ['let', '变量', '可变变量', '声明', '赋值'],
        '数据类型': ['i32', 'u32', 'String', 'bool', '类型'],
        '输出': ['println', '打印', '输出'],
        '条件': ['if', '条件', '判断'],
        '循环': ['for', 'while', 'loop', '循环'],
        '函数': ['fn', '函数', '参数', '返回值'],
        '结构体': ['struct', '结构体'],
        '枚举': ['enum', '枚举'],
        '模式匹配': ['match', '模式匹配'],
        '所有权': ['所有权', 'ownership'],
        '借用': ['借用', '引用', '&'],
        'Vec': ['Vec', 'vector', '向量'],
        'Result': ['Result', '错误处理'],
    }
    for key, values in mapping.items():
        if key.lower() in point.lower():
            aliases.update(v.lower() for v in values)
    return aliases


def _question_matches_focus(question_item, focus_points):
    """判断题目是否和指导报告中的重点知识点贴合。"""
    haystack = " ".join([
        str(question_item.get('question', '')),
        str(question_item.get('answer', '')),
        str(question_item.get('explanation', ''))
    ]).lower()
    return any(any(alias in haystack for alias in _point_aliases(point)) for point in focus_points)


def _build_local_personalized_question(point, level):
    """按知识点生成更贴合练习报告的本地个性化题目。"""
    point_lower = point.lower()

    if '变量' in point or '数据类型' in point:
        question = f"题目{level}：围绕“{point}”完成一个基础练习。在 `main` 函数中声明整数变量 `score = 80` 和可变变量 `bonus = 5`，将 `bonus` 增加 3，计算总分并打印 `score`、`bonus` 和 `total`。"
        answer = (
            "fn main() {\n"
            "    let score = 80;\n"
            "    let mut bonus = 5;\n"
            "    bonus += 3;\n"
            "    let total = score + bonus;\n"
            "    println!(\"score = {}, bonus = {}, total = {}\", score, bonus, total);\n"
            "}"
        )
    elif '条件' in point or '循环' in point:
        question = f"题目{level}：围绕“{point}”完成一个判断与循环练习。在 `main` 中给定整数数组 `[3, 6, 9, 10]`，遍历数组并统计其中偶数的个数，最后打印统计结果。"
        answer = (
            "fn main() {\n"
            "    let nums = [3, 6, 9, 10];\n"
            "    let mut even_count = 0;\n"
            "    for num in nums {\n"
            "        if num % 2 == 0 {\n"
            "            even_count += 1;\n"
            "        }\n"
            "    }\n"
            "    println!(\"偶数个数: {}\", even_count);\n"
            "}"
        )
    elif '函数' in point:
        question = f"题目{level}：围绕“{point}”完成函数练习。定义一个函数 `square`，接收一个 `i32` 参数并返回它的平方；然后在 `main` 中调用该函数计算 `6` 的平方并打印结果。"
        answer = (
            "fn square(x: i32) -> i32 {\n"
            "    x * x\n"
            "}\n\n"
            "fn main() {\n"
            "    let result = square(6);\n"
            "    println!(\"6 的平方是 {}\", result);\n"
            "}"
        )
    elif '结构体' in point or '枚举' in point or '模式匹配' in point:
        question = f"题目{level}：围绕“{point}”完成结构化数据练习。定义一个 `enum TaskStatus`，包含 `Todo` 和 `Done` 两个变体；在 `main` 中创建一个状态值，并用 `match` 打印对应的中文说明。"
        answer = (
            "enum TaskStatus {\n"
            "    Todo,\n"
            "    Done,\n"
            "}\n\n"
            "fn main() {\n"
            "    let status = TaskStatus::Done;\n"
            "    match status {\n"
            "        TaskStatus::Todo => println!(\"任务待完成\"),\n"
            "        TaskStatus::Done => println!(\"任务已完成\"),\n"
            "    }\n"
            "}"
        )
    elif '所有权' in point or '借用' in point:
        question = f"题目{level}：围绕“{point}”完成所有权练习。在 `main` 中创建一个 `String`，再把它的引用传给函数 `print_len`，函数内部打印字符串长度，要求调用后原字符串仍可继续使用。"
        answer = (
            "fn print_len(text: &String) {\n"
            "    println!(\"长度: {}\", text.len());\n"
            "}\n\n"
            "fn main() {\n"
            "    let msg = String::from(\"rust\");\n"
            "    print_len(&msg);\n"
            "    println!(\"原字符串仍可使用: {}\", msg);\n"
            "}"
        )
    else:
        question = f"题目{level}：围绕“{point}”完成一个基础 Rust 练习。在 `main` 中定义示例数据，完成题目要求，并打印清晰结果。"
        answer = (
            "fn main() {\n"
            "    let values = [2, 4, 6];\n"
            "    let sum: i32 = values.iter().sum();\n"
            "    println!(\"sum = {}\", sum);\n"
            "}"
        )

    return {
        "question": question,
        "code": "",
        "answer": answer,
        "explanation": f"这道题直接围绕指导报告中的“{point}”设计，重点训练学生在真实 Rust 小程序中使用该知识点完成变量定义、逻辑处理和结果输出。"
    }


def _ensure_personalized_quality(questions_data, focus_points):
    """检查个性化题目与指导报告的一致性，不贴合时用本地模板替换。"""
    if not questions_data:
        questions_data = []

    if not focus_points:
        focus_points = ["变量声明与可变变量", "条件判断与循环", "函数与结构体"]

    fixed_questions = []
    for idx in range(3):
        point = focus_points[idx % len(focus_points)]
        if idx < len(questions_data) and _question_matches_focus(questions_data[idx], focus_points):
            item = questions_data[idx]
            item['explanation'] = f"{item.get('explanation', '')}\n\n本题重点对应指导报告中的“{point}”。".strip()
            fixed_questions.append(item)
        else:
            fixed_questions.append(_build_local_personalized_question(point, idx + 1))
    return fixed_questions


@app.route('/api/generate_question', methods=['POST'])
@login_required
def generate_question():
    """根据知识点和难度生成Rust编程题目（统一使用Spark Lite）"""

    from typing import Optional
    from typing import Dict

    def call_spark_api(user_prompt: str) -> Optional[Dict]:
        """内部封装：调用Spark Lite API，返回解析后的JSON数据"""
        try:
            client = OpenAI(
                api_key=SPARK_CONFIG["api_key"],
                base_url=SPARK_CONFIG["base_url"],
                timeout=SPARK_CONFIG["timeout"]
            )
        except Exception as e:
            print(f"客户端初始化失败：{str(e)}")
            return None

        try:
            response = client.chat.completions.create(
                model=SPARK_CONFIG["model"],
                messages=[
                    {"role": "user", "content": user_prompt}
                ],
                temperature=SPARK_CONFIG["temperature"],
                stream=False
            )

            content = response.choices[0].message.content.strip()
            if not content:
                print("API返回内容为空")
                return None

            return _parse_spark_json_content(content, expect_array=False)

        except AuthenticationError:
            print(f"API Key验证失败：请检查{SPARK_CONFIG['model_display']}配置是否正确")
            return None
        except Timeout:
            print(f"API调用超时（超时时间：{SPARK_CONFIG['timeout']}秒）")
            return None
        except ConnectionError:
            print("API调用失败：网络连接错误（检查网络或API地址）")
            return None
        except APIError as e:
            print(f"API服务错误：{e.error.message}（代码：{e.error.code}）")
            return None
        except json.JSONDecodeError as e:
            print(f"JSON解析失败（原始内容：{content}）：{str(e)}")
            return None
        except Exception as e:
            print(f"API调用未知异常：{str(e)}")
            return None

    # -------------------------- 核心业务逻辑（完全不变） --------------------------
    try:
        # 1. 获取并验证请求参数
        data = request.get_json()
        if not data:
            return (
                jsonify({"status": "error", "message": "请求参数为空（需JSON格式）"}),
                400  # Bad Request
            )

        # 提取参数并验证
        knowledge_points = data.get('knowledge_points', [])
        difficulty = data.get('difficulty', '中等').strip()

        # 验证知识点：非空列表且元素为字符串
        if not isinstance(knowledge_points, list) or len(knowledge_points) == 0:
            return (
                jsonify({"status": "error", "message": "知识点不能为空（需传入非空列表）"}),
                400
            )
        # 验证难度合法性（可选：限制只能是指定值）
        valid_difficulties = ['简单', '中等', '困难']
        if difficulty not in valid_difficulties:
            return (
                jsonify({
                    "status": "error",
                    "message": f"难度值不合法（仅支持：{', '.join(valid_difficulties)}）"
                }),
                400
            )

        # 【修改2】生成随机唯一标识（时间戳+随机字符串），确保每次prompt唯一
        random_id = f"{int(time.time())}_{''.join(random.choices(string.ascii_letters + string.digits, k=8))}"

        # 【修改3】定义随机场景/要求，增加题目多样性
        random_scenarios = [
            "要求使用函数式编程风格实现",
            "要求包含错误处理（Result/Option）",
            "要求使用泛型实现通用逻辑",
            "要求代码符合Rust Clippy规范",
            "要求包含单元测试示例",
            "要求使用迭代器链（iterator chain）实现",
            "要求避免使用可变变量（尽量用let而非let mut）"
        ]
        random_scenario = random.choice(random_scenarios)

        # 2. 构建规范的Prompt（增强可运行性、知识点贴合度和练习题实用性）
        prompt = f"""
你是一个专业的 Rust 练习题生成器。请生成“真正可用、可运行、适合学生练习”的 Rust 编程题。
本次请求唯一标识：{random_id}（仅用于避免重复，不要出现在输出中）

【本次题目参数】
- 知识点：{', '.join(knowledge_points)}
- 难度：{difficulty}
- 额外要求：{random_scenario}

【最重要的硬性要求，必须全部满足】
1. 题目必须紧扣“知识点”，不要跑题。
2. 题目必须是单文件、标准 Rust 小练习，默认只使用标准库。
3. `code` 必须是“待学生补全的代码框架”，且必须只包含一个 `fn main() {{ ... }}`。
4. `answer` 必须是完整、可直接编译运行的 Rust 程序，且也必须只包含一个 `fn main() {{ ... }}`。
5. 不要生成伪代码，不要生成不存在的 API，不要使用 `input()`、`get_integer()`、`read()` 这类虚构函数。
6. 如果需要输入，请直接在题目中说明“本题直接在代码中写死示例数据”或“在 `main` 中自行定义变量”，不要依赖交互输入。
7. 输出必须是合法 JSON，字符串内部的换行必须用 `\\n` 转义，内部双引号必须正确转义。
8. 题目、代码框架、答案三者必须一致，不能题干讲 A、答案写 B。

【按难度控制题目】
1. 如果难度是“简单”：
   - 只允许基础语法、变量、条件、循环、数组、字符串、简单函数。
   - 禁止递归、泛型、trait、生命周期、并发、异步、复杂错误处理。
2. 如果难度是“中等”：
   - 可以使用结构体、枚举、match、Option/Result、迭代器、Vec。
   - 但仍应保持题目规模小，能在 20-40 行内完成。
3. 如果难度是“困难”：
   - 可以适度使用多个知识点组合，但仍必须是单文件可运行示例。

【题目质量要求】
1. 题目要像真实练习平台的题目，不要像泛泛而谈的面试问答。
2. 必须写清楚任务目标、给定数据、期望输出或预期效果。
3. 优先生成“补全 main 函数中的逻辑”的练习，不要生成空泛描述。
4. `code` 应保留必要注释，例如 `// TODO: 在这里补充逻辑`，帮助学生作答。
5. `explanation` 必须明确说明：
   - 这道题为什么对应所选知识点
   - 学生需要补什么
   - 标准答案的关键思路

【严格禁止】
1. 禁止输出 markdown 代码块。
2. 禁止输出 JSON 以外的任何解释文字。
3. 禁止生成“1 到 100 求和”这类过于陈旧、与知识点弱相关的题目。
4. 禁止让“变量声明”题目变成递归、泛型、复杂算法题。
5. 禁止出现无法编译的代码、类型错误、未定义变量、未导入模块。

【专门针对本次知识点的附加约束】
1. 如果知识点包含“变量声明”“可变变量”“数据类型”：
   - 题目必须围绕变量声明、赋值、类型、可变性展开。
   - 不能跑去考递归、泛型或复杂算法。
2. 如果知识点包含“所有权”“借用”“生命周期”：
   - 题目应围绕所有权转移、引用、借用规则、作用域展开。
3. 如果知识点包含“结构体”“枚举”“模式匹配”：
   - 题目应明确出现对应语法结构。

【输出格式】
仅返回一个 JSON 对象，字段如下：
{{
  "question": "详细题目描述，必须明确任务、给定数据、预期输出",
  "code": "待补全代码框架，必须是只包含一个 main 函数的可编辑骨架",
  "answer": "完整正确答案，必须可直接编译运行",
  "explanation": "对知识点和解题思路的说明"
}}

【高质量示例】
{{
  "question": "请编写一个 Rust 程序，在 `main` 函数中声明一个不可变整数变量 `base = 10` 和一个可变整数变量 `count = 3`，然后将 `count` 增加 2，最后输出 `base`、更新后的 `count` 以及两者之和。输出信息应清晰可读，例如：`base = 10, count = 5, sum = 15`。本题重点练习变量声明、可变变量和基础整数运算。",
  "code": "fn main() {{\\n    let base = 10;\\n    let mut count = 3;\\n\\n    // TODO: 将 count 增加 2\\n    // TODO: 计算 base 和 count 的和\\n    // TODO: 按要求打印结果\\n}}",
  "answer": "fn main() {{\\n    let base = 10;\\n    let mut count = 3;\\n\\n    count += 2;\\n    let sum = base + count;\\n\\n    println!(\\\"base = {{}}, count = {{}}, sum = {{}}\\\", base, count, sum);\\n}}",
  "explanation": "这道题直接对应变量声明和可变性两个基础知识点。`base` 使用 `let` 声明后不可修改，`count` 使用 `let mut` 声明后可以更新。学生需要补全变量更新、求和和输出逻辑。标准答案展示了不可变变量、可变变量和整数运算在 `main` 函数中的典型用法。"
}}
"""

        # 3. 调用通义千问API生成题目（替换原讯飞星火调用）
        question_data = call_spark_api(prompt)
        if not question_data:
            print("大模型题目生成失败，使用本地兜底题目")
            question_data = _build_fallback_question(knowledge_points, difficulty)

        # 4. 验证生成的题目数据是否包含所有必填字段
        required_fields = ["question", "code", "answer", "explanation"]
        missing_fields = [field for field in required_fields if field not in question_data]
        if missing_fields:
            print(f"题目数据缺少字段，改用本地兜底题目：{missing_fields}")
            question_data = _build_fallback_question(knowledge_points, difficulty)

        question_data = _apply_code_skeleton(question_data)

        # 5. 成功响应（返回结构完全不变）
        return (
            jsonify({"status": "success", "question": question_data}),
            200
        )

    # 捕获业务逻辑异常
    except Exception as e:
        print(f"服务器业务处理异常：{str(e)}")
        return (
            jsonify({"status": "error", "message": f"服务器错误：{str(e)}"}),
            500
        )


@app.route('/api/generate_personalized_questions', methods=['POST'])
@login_required
def generate_personalized_questions():
    """基于练习指导报告生成个性化Rust题目（统一使用Spark Lite）"""
    from typing import Optional, Dict

    def call_spark_api(user_prompt: str) -> Optional[Dict]:
        """内部封装：调用Spark Lite API，返回解析后的JSON数据"""
        try:
            client = OpenAI(
                api_key=SPARK_CONFIG["api_key"],
                base_url=SPARK_CONFIG["base_url"],
                timeout=SPARK_CONFIG["timeout"]
            )
        except Exception as e:
            print(f"客户端初始化失败：{str(e)}")
            return None

        try:
            response = client.chat.completions.create(
                model=SPARK_CONFIG["model"],
                messages=[
                    {"role": "user", "content": user_prompt}
                ],
                temperature=SPARK_CONFIG["temperature"],
                stream=False
            )

            content = response.choices[0].message.content.strip()
            if not content:
                print("API返回内容为空")
                return None

            return _parse_spark_json_content(content, expect_array=True)

        except AuthenticationError:
            print(f"API Key验证失败：请检查{SPARK_CONFIG['model_display']}配置是否正确")
            return None
        except Timeout:
            print(f"API调用超时（超时时间：{SPARK_CONFIG['timeout']}秒）")
            return None
        except ConnectionError:
            print("API调用失败：网络连接错误")
            return None
        except APIError as e:
            print(f"API服务错误：{e.error.message}（代码：{e.error.code}）")
            return None
        except json.JSONDecodeError as e:
            print(f"JSON解析失败（原始内容：{content}）：{str(e)}")
            return None
        except Exception as e:
            print(f"API调用未知异常：{str(e)}")
            return None

    # 核心业务逻辑
    try:
        # 1. 获取并验证请求参数
        data = request.get_json()
        if not data:
            return jsonify({
                "status": "error",
                "message": "请求参数为空（需JSON格式）"
            }), 400

        student_no = data.get('student_no', '').strip()
        guidance_report = data.get('guidance_report', '').strip()
        focus_points = _extract_focus_points_from_report(guidance_report)

        # 验证参数
        if not student_no:
            return jsonify({
                "status": "error",
                "message": "学生编号不能为空"
            }), 400
        if not guidance_report:
            return jsonify({
                "status": "error",
                "message": "练习指导报告不能为空"
            }), 400

        # 2. 构建个性化题目生成Prompt（强调题目可运行、贴合薄弱点、难度递进）
        prompt = f"""
你是专业的 Rust 个性化练习题生成专家。请根据学生的练习指导报告，生成 3 道真正可用的 Rust 练习题。

【学生信息】
- 学生编号：{student_no}

【练习指导报告】
{guidance_report}

【从报告中提取出的优先知识点】
{', '.join(focus_points) if focus_points else '变量声明与可变变量、条件判断与循环、函数与结构体'}

【核心目标】
1. 题目必须精准对应报告中的薄弱知识点。
2. 题目必须适合学生在练习平台直接完成，而不是开放式问答。
3. 三道题要有递进关系：第 1 题基础巩固，第 2 题综合应用，第 3 题稍微提升。
4. 三道题应优先分别覆盖上方列出的优先知识点；如果知识点不足 3 个，可围绕最重要的知识点做递进练习。

【每道题都必须满足】
1. 只使用标准库，保持单文件、可运行。
2. `code` 必须是待补全的 `fn main() {{ ... }}` 骨架。
3. `answer` 必须是完整可运行的 `fn main() {{ ... }}`。
4. 不要使用虚构 API，不要依赖交互输入，不要出现无法编译的代码。
5. 题干要明确写出任务、给定数据、输出要求。
6. `explanation` 必须说明这题对应报告中的哪个薄弱点。

【难度控制】
1. 以“中等偏基础”为主。
2. 如果报告显示学生基础薄弱，前两题必须尽量基础，不要一上来就用复杂组合知识点。
3. 不要生成超纲题，例如：
   - 基础薄弱时禁止递归、泛型、生命周期、异步、并发
   - 不要把“变量声明”题出成算法题

【输出要求】
1. 仅返回 JSON 数组。
2. 数组长度必须为 3。
3. 每个元素必须包含 `question`、`code`、`answer`、`explanation` 四个字段。
4. 所有字符串都必须是合法 JSON 字符串，换行用 `\\n`。
5. 不要输出 markdown 代码块，不要输出任何解释性前缀。

【高质量题目风格】
1. 优先用“给定一组明确数据，在 main 中完成处理并打印结果”的形式。
2. 优先考察变量、条件、循环、Vec、字符串、结构体、枚举、match、所有权/借用等 Rust 常见基础能力。
3. 题目应贴近教学，不要空泛，不要像面试题，也不要像论文题。

【输出示例格式】
[
  {{
    "question": "题目1：......",
    "code": "fn main() {{\\n    // TODO\\n}}",
    "answer": "fn main() {{\\n    ...\\n}}",
    "explanation": "这道题对应报告中的......薄弱点，重点训练......"
  }},
  {{
    "question": "题目2：......",
    "code": "fn main() {{\\n    // TODO\\n}}",
    "answer": "fn main() {{\\n    ...\\n}}",
    "explanation": "......"
  }},
  {{
    "question": "题目3：......",
    "code": "fn main() {{\\n    // TODO\\n}}",
    "answer": "fn main() {{\\n    ...\\n}}",
    "explanation": "......"
  }}
]
"""

        # 3. 调用通义千问生成题目
        questions_data = call_spark_api(prompt)
        if not questions_data:
            questions_data = _ensure_personalized_quality([], focus_points)

        # 4. 验证生成结果（必须是数组且包含题目字段）
        if not isinstance(questions_data, list):
            return jsonify({
                "status": "error",
                "message": "生成的题目格式错误（非数组）"
            }), 500

        required_fields = ["question", "code", "answer", "explanation"]
        for idx, q in enumerate(questions_data):
            missing_fields = [f for f in required_fields if f not in q]
            if missing_fields:
                return jsonify({
                    "status": "error",
                    "message": f"第{idx + 1}道题目缺少必填字段：{', '.join(missing_fields)}"
                }), 500

        questions_data = _ensure_personalized_quality(questions_data, focus_points)
        questions_data = [_apply_code_skeleton(q) for q in questions_data]

        # 5. 成功响应
        return jsonify({
            "status": "success",
            "questions": questions_data
        }), 200

    except Exception as e:
        print(f"生成个性化题目异常：{str(e)}")
        return jsonify({
            "status": "error",
            "message": f"服务器错误：{str(e)}"
        }), 500

@app.route('/api/analyze_rust_code', methods=['POST'])
@login_required
def analyze_rust_code():
    """调用大模型分析Rust代码，并将结构化结果写入数据库。"""
    from db_config import execute_query

    def parse_analysis_payload(raw_content: str) -> dict:
        cleaned = raw_content.strip()
        if cleaned.startswith("```json"):
            cleaned = cleaned[len("```json"):].strip()
        elif cleaned.startswith("```"):
            cleaned = cleaned[len("```"):].strip()
        if cleaned.endswith("```"):
            cleaned = cleaned[:-3].strip()

        try:
            return json.loads(cleaned)
        except json.JSONDecodeError:
            pass

        result = {}

        grade_match = re.search(r'"grade"\s*:\s*(\d+)', cleaned)
        if grade_match:
            result["grade"] = int(grade_match.group(1))

        ordered_keys = [
            "knowledge_mastery",
            "code_error",
            "evaluate_report",
            "advice",
            "result_markdown",
        ]

        for idx, key in enumerate(ordered_keys):
            next_keys = ordered_keys[idx + 1:]
            if next_keys:
                next_pattern = "|".join(re.escape(k) for k in next_keys)
                pattern = rf'"{re.escape(key)}"\s*:\s*"([\s\S]*?)"\s*,\s*"({next_pattern})"\s*:'
            else:
                pattern = rf'"{re.escape(key)}"\s*:\s*"([\s\S]*?)"\s*\}}?\s*$'

            match = re.search(pattern, cleaned)
            if match:
                value = match.group(1)
                value = value.replace('\\"', '"').replace("\\n", "\n").replace("\\t", "\t")
                result[key] = value.strip()

        return result

    try:
        data = request.get_json()
        code = data.get('code', '')
        examples_raw = data.get('examples', '')
        student_no = (data.get('student_no') or session.get('user_id') or '').strip()
        if not code:
            return jsonify({'status': 'error', 'message': '代码不能为空'}), 400
        # 解析 examples
        try:
            examples = json.loads(examples_raw) if examples_raw else {}
        except Exception as e:
            examples = {}
        code_practice = examples.get('code_practice', '')
        comprehensive_case = examples.get('comprehensive_case', '')
        question_content = f"{code_practice}\n{comprehensive_case}".strip()
        prompt = f"""
你是一个专业的 Rust 编程题目批改与优化专家。请根据下方的【题目内容】和【用户提交代码】，返回一个 JSON 对象。
不要输出 Markdown 代码块，不要输出额外解释。

【题目内容】
{question_content or '未提供题目内容'}

【用户提交代码】
```rust
{code}
```

请严格返回以下字段：
{{
  "grade": 0-100 的整数,
  "knowledge_mastery": "一句话总结知识点掌握情况",
  "code_error": "一句话总结主要错误，没有错误时写“无明显错误”",
  "evaluate_report": "一小段综合评估",
  "advice": "一小段下一步改进建议",
  "result_markdown": "给学生展示的完整分析结果，使用 Markdown，包含题目归属判断、正确性分析、优化建议、完美代码示例、正向反馈"
}}
"""
        try:
            client = OpenAI(
                api_key=SPARK_CONFIG["api_key"],
                base_url=SPARK_CONFIG["base_url"],
                timeout=SPARK_CONFIG["timeout"]
            )
            response = client.chat.completions.create(
                model=SPARK_CONFIG["model"],
                messages=[{"role": "user", "content": prompt}],
                temperature=SPARK_CONFIG["temperature"],
                stream=False
            )
            content = (response.choices[0].message.content or '').strip()
            if not content:
                raise Exception("Spark Lite API返回内容为空")

            analysis_data = parse_analysis_payload(content)

            grade = int(analysis_data.get('grade', 0) or 0)
            grade = max(0, min(100, grade))
            knowledge_mastery = str(analysis_data.get('knowledge_mastery', '') or '暂无知识点掌握说明').strip()
            code_error = str(analysis_data.get('code_error', '') or '无明显错误').strip()
            evaluate_report = str(analysis_data.get('evaluate_report', '') or '暂无综合评估').strip()
            advice = str(analysis_data.get('advice', '') or '暂无改进建议').strip()
            result_markdown = str(analysis_data.get('result_markdown', '') or '').strip()

            if not result_markdown:
                result_markdown = (
                    f"## 正确性分析\n{evaluate_report}\n\n"
                    f"## 主要问题\n{code_error}\n\n"
                    f"## 改进建议\n{advice}\n"
                )

            if student_no:
                update_sql = """
                UPDATE rust_memory_agent.student_comprehensive_guidance_report
                SET is_enabled = FALSE
                WHERE student_no = %s AND is_enabled = TRUE
                """
                execute_query(update_sql, (student_no,))

                insert_code_analysis_sql = """
                INSERT INTO rust_memory_agent.student_code_analysis
                (student_no, grade, knowledge_mastery, code_error, evaluate_report, advice, update_time)
                VALUES (%s, %s, %s, %s, %s, %s, NOW())
                """
                execute_query(
                    insert_code_analysis_sql,
                    (student_no, grade, knowledge_mastery, code_error, evaluate_report, advice)
                )

                guidance_report = (
                    f"学生 {student_no} 的代码分析练习指导报告\n\n"
                    f"一、当前学习概况\n"
                    f"- 最新得分：{grade}\n"
                    f"- 知识点掌握情况：{knowledge_mastery}\n"
                    f"- 主要问题：{code_error}\n\n"
                    f"二、综合评估\n"
                    f"{evaluate_report}\n\n"
                    f"三、下一步建议\n"
                    f"{advice}\n"
                )
                insert_guidance_sql = """
                INSERT INTO rust_memory_agent.student_comprehensive_guidance_report
                (student_no, guidance_report, update_time, is_enabled)
                VALUES (%s, %s, NOW(), TRUE)
                """
                execute_query(insert_guidance_sql, (student_no, guidance_report))

            return jsonify({
                'status': 'success',
                'result': result_markdown,
                'saved': bool(student_no),
                'student_no': student_no
            })

        except Timeout:
            return jsonify({'status': 'error', 'message': '大模型分析超时，请重试'}), 503
        except requests.exceptions.ConnectionError:
            return jsonify({'status': 'error', 'message': '网络连接失败，请检查网络'}), 500
        except requests.exceptions.HTTPError as e:
            return jsonify({'status': 'error', 'message': f'HTTP错误：{resp.status_code} {str(e)}'}), 500
        except Exception as e:
            return jsonify({'status': 'error', 'message': f'大模型分析失败: {str(e)}'}), 500
    except Exception as e:
        return jsonify({'status': 'error', 'message': f'服务器错误: {str(e)}'}), 500


@app.errorhandler(404)
def not_found(error):
    return jsonify({
        'status': 'error',
        'message': '接口不存在'
    }), 404


@app.errorhandler(500)
def internal_error(error):
    return jsonify({
        'status': 'error',
        'message': '服务器内部错误'
    }), 500


if __name__ == '__main__':
    # 确保静态文件目录存在
    os.makedirs('static/css', exist_ok=True)
    os.makedirs('static/js', exist_ok=True)
    os.makedirs('templates', exist_ok=True)

    print("启动Rust知识解释智能体Web服务...")
    print(f"访问地址: http://localhost:{APP_PORT}")
    print(f"API文档: http://localhost:{APP_PORT}/api/status")

    # 异步预加载资源，避免阻塞应用启动
    preload_thread = threading.Thread(target=preload_resources)
    preload_thread.daemon = True  # 设置为守护线程，主线程结束时自动终止
    preload_thread.start()

    app.run(debug=DEBUG_MODE, host=APP_HOST, port=APP_PORT)
