// 认证页面JavaScript
class AuthApp {
    constructor() {
        this.defaultUsers = {
            'admin': { password: '123456', role: 'admin', name: '管理员' },
            'student': { password: '123456', role: 'student', name: '学生' },
            'teacher': { password: '123456', role: 'teacher', name: '教师' }
        };
        this.init();
    }

    init() {
        this.bindEvents();
        this.loadSavedCredentials();
    }

    bindEvents() {
        // 登录表单提交
        const loginForm = document.getElementById('loginForm');
        if (loginForm) {
            loginForm.addEventListener('submit', (e) => {
                e.preventDefault();
                this.handleLogin();
            });
        }

        // 注册表单提交
        const registerForm = document.getElementById('registerForm');
        if (registerForm) {
            registerForm.addEventListener('submit', (e) => {
                e.preventDefault();
                this.handleRegister();
            });
        }

        // 回车键提交
        document.addEventListener('keypress', (e) => {
            if (e.key === 'Enter') {
                const activeForm = document.querySelector('.auth-form:not([style*="display: none"])');
                if (activeForm) {
                    const submitBtn = activeForm.querySelector('button[type="submit"]');
                    if (submitBtn) {
                        submitBtn.click();
                    }
                }
            }
        });
    }

    async handleLogin() {
        const username = document.getElementById('username').value.trim();
        const password = document.getElementById('password').value;
        const role = document.getElementById('loginRole').value;

        // 验证输入
        if (!username || !password) {
            this.showStatus('请填写用户名和密码', 'error');
            return;
        }

        if (username.length < 1 || username.length > 50) {
            this.showStatus('用户名长度应在1-50个字符之间', 'error');
            return;
        }

        try {
            const response = await fetch('/login', {
                method: 'POST',
                headers: {
                    'Content-Type': 'application/json',
                },
                body: JSON.stringify({
                    username: username,
                    password: password,
                    role: role
                })
            });

            const data = await response.json();

            if (data.status === 'success') {
                const userInfo = {
                    username: username,
                    role: role,
                    loginTime: new Date().toISOString()
                };
                localStorage.setItem('rustAgentUser', JSON.stringify(userInfo));

                this.showStatus('登录成功，正在跳转...', 'success');

                setTimeout(() => {
                    window.location.href = data.redirect || '/dashboard';
                }, 1000);
            } else {
                this.showStatus(data.message || '登录失败', 'error');
            }
        } catch (error) {
            console.error('登录请求失败:', error);
            this.showStatus('网络错误，请稍后重试', 'error');
        }
    }

    async handleRegister() {
        const phone = document.getElementById('regPhone').value.trim();
        const name = document.getElementById('regName').value.trim();
        const role = document.getElementById('regRole').value;
        const password = document.getElementById('regPassword').value;
        const confirmPassword = document.getElementById('regConfirmPassword').value;
        const agreeTerms = document.getElementById('agreeTerms').checked;

        // 验证输入
        if (!phone || !name || !password || !confirmPassword) {
            this.showStatus('请填写所有必填字段', 'error');
            return;
        }

        if (phone.length < 1 || phone.length > 50) {
            this.showStatus('用户名长度应在1-50个字符之间', 'error');
            return;
        }

        if (password !== confirmPassword) {
            this.showStatus('两次输入的密码不一致', 'error');
            return;
        }

        if (password.length < 6) {
            this.showStatus('密码长度至少6位', 'error');
            return;
        }

        if (!agreeTerms) {
            this.showStatus('请同意服务条款和隐私政策', 'error');
            return;
        }

        try {
            const response = await fetch('/register', {
                method: 'POST',
                headers: {
                    'Content-Type': 'application/json',
                },
                body: JSON.stringify({
                    phone: phone,
                    name: name,
                    role: role,
                    password: password
                })
            });

            const data = await response.json();

            if (data.status === 'success') {
                this.showStatus('注册成功！请使用手机号和密码登录', 'success');
                document.getElementById('registerForm').reset();

                setTimeout(() => {
                    this.showLogin();
                }, 1500);
            } else {
                this.showStatus(data.message || '注册失败', 'error');
            }
        } catch (error) {
            console.error('注册请求失败:', error);
            this.showStatus('网络错误，请稍后重试', 'error');
        }
    }

    showStatus(message, type = 'info') {
        const statusElement = document.getElementById('statusMessage');
        if (statusElement) {
            statusElement.textContent = message;
            statusElement.className = `status-message ${type}`;
            statusElement.style.display = 'block';

            setTimeout(() => {
                statusElement.style.display = 'none';
            }, 3000);
        }
    }

    loadSavedCredentials() {
        const savedUser = localStorage.getItem('rustAgentUser') || sessionStorage.getItem('rustAgentUser');
        if (savedUser) {
            try {
                const userInfo = JSON.parse(savedUser);
                document.getElementById('username').value = userInfo.username;
                if (userInfo.role && document.getElementById('loginRole')) {
                    document.getElementById('loginRole').value = userInfo.role;
                }
            } catch (e) {
                console.error('解析保存的用户信息失败:', e);
            }
        }
    }

    // 新增：统一的表单切换方法（内部调用）
    switchForm(showFormId, hideFormId) {
        const showForm = document.getElementById(showFormId);
        const hideForm = document.getElementById(hideFormId);
        if (!showForm || !hideForm) return;

        // 重置样式类，避免重复添加
        hideForm.style.display = 'none';
        hideForm.classList.add('hidden');
        hideForm.classList.remove('visible');

        showForm.style.display = 'block';
        showForm.classList.add('visible');
        showForm.classList.remove('hidden');
    }
}

// 全局函数 - 优化表单切换（解决样式异常）
function showRegister() {
    // 复用类内的切换逻辑，保证样式统一
    if (window.authApp) {
        window.authApp.switchForm('registerForm', 'loginForm');
    } else {
        const loginForm = document.getElementById('loginForm');
        const registerForm = document.getElementById('registerForm');
        if (loginForm && registerForm) {
            loginForm.style.display = 'none';
            loginForm.classList.add('hidden');
            loginForm.classList.remove('visible');

            registerForm.style.display = 'block';
            registerForm.classList.add('visible');
            registerForm.classList.remove('hidden');
        }
    }
}

function showLogin() {
    if (window.authApp) {
        window.authApp.switchForm('loginForm', 'registerForm');
    } else {
        const loginForm = document.getElementById('loginForm');
        const registerForm = document.getElementById('registerForm');
        if (loginForm && registerForm) {
            registerForm.style.display = 'none';
            registerForm.classList.add('hidden');
            registerForm.classList.remove('visible');

            loginForm.style.display = 'block';
            loginForm.classList.add('visible');
            loginForm.classList.remove('hidden');
        }
    }
}

// 核心修复：通用密码切换逻辑（自动获取触发按钮，无需传参）
function _togglePasswordCore(triggerBtn) {
    // 容错：如果没传按钮，通过调用栈找当前点击的按钮（兼容旧调用方式）
    const btn = triggerBtn || (window.event ? window.event.target : null);
    if (!btn) return;

    // 步骤：找到密码输入框父容器 → 找到密码输入框
    const passwordContainer = btn.closest('.password-input');
    if (!passwordContainer) return;

    const passwordInput = passwordContainer.querySelector('input[type="password"], input[type="text"]');
    const icon = btn.querySelector('i');
    if (!passwordInput || !icon) return;

    // 切换密码显示/隐藏 + 图标
    if (passwordInput.type === 'password') {
        passwordInput.type = 'text';
        icon.className = 'fas fa-eye-slash';
    } else {
        passwordInput.type = 'password';
        icon.className = 'fas fa-eye';
    }
}

// 保留原有函数名，内部调用通用逻辑（无需修改HTML的onclick）
function togglePassword() {
    _togglePasswordCore(window.event ? window.event.target : null);
}

function toggleRegPassword() {
    _togglePasswordCore(window.event ? window.event.target : null);
}

function toggleRegConfirmPassword() {
    _togglePasswordCore(window.event ? window.event.target : null);
}

// 页面加载完成后初始化
document.addEventListener('DOMContentLoaded', () => {
    window.authApp = new AuthApp();

    // 兜底：给所有密码切换按钮绑定点击事件（防止兼容问题）
    document.querySelectorAll('.toggle-password').forEach(btn => {
        btn.addEventListener('click', function(e) {
            e.preventDefault(); // 阻止按钮默认行为
            _togglePasswordCore(this); // 传当前按钮
        });
    });
});