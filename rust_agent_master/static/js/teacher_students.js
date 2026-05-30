(function () {
    'use strict';

    // 页面加载完成后初始化
    document.addEventListener('DOMContentLoaded', () => {
        window.teacherStudentsApp = new TeacherStudentsApp();
    });

    class TeacherCache {
        static TEACHER_DATA_KEY = 'teacher_full_data';
        static STUDENTS_CACHE_KEY = 'students_data_v2';
        static CACHE_EXPIRATION = 24 * 60 * 60 * 1000; // 缓存有效期：24小时

        /**
         * 检查浏览器是否支持localStorage
         * @returns {boolean}
         */
        static isStorageSupported() {
            try {
                const testKey = '__storage_test__';
                localStorage.setItem(testKey, testKey);
                localStorage.removeItem(testKey);
                return true;
            } catch (e) {
                console.warn('浏览器不支持localStorage，无法使用缓存功能');
                return false;
            }
        }

        /**
         * 获取缓存的学生数据
         * @returns {Object|null} 学生数据对象或null
         */
        static getCachedStudentsData() {
            if (!this.isStorageSupported()) return null;

            const cachedData = localStorage.getItem(this.STUDENTS_CACHE_KEY);
            if (!cachedData) return null;

            try {
                const parsedData = JSON.parse(cachedData);
                // 检查缓存是否过期
                const cacheAge = Date.now() - new Date(parsedData.timestamp).getTime();
                if (cacheAge > this.CACHE_EXPIRATION) {
                    this.clearStudentsCache();
                    return null;
                }
                return parsedData.data;
            } catch (e) {
                console.error('解析学生缓存数据失败:', e);
                this.clearStudentsCache();
                return null;
            }
        }

        /**
         * 设置学生数据到缓存
         * @param {Object} studentsData - 学生数据对象
         */
        static setStudentsData(studentsData) {
            if (!this.isStorageSupported()) return;

            const dataToCache = {
                data: studentsData,
                timestamp: new Date().toISOString()
            };

            try {
                localStorage.setItem(this.STUDENTS_CACHE_KEY, JSON.stringify(dataToCache));
                console.log('学生数据已缓存');
            } catch (e) {
                console.error('缓存学生数据失败:', e);
                // 尝试清理旧数据后重试
                try {
                    localStorage.clear();
                    localStorage.setItem(this.STUDENTS_CACHE_KEY, JSON.stringify(dataToCache));
                    console.log('清理存储后，学生数据已缓存');
                } catch (clearErr) {
                    console.error('无法缓存学生数据，存储空间可能已满');
                }
            }
        }

        /**
         * 清除学生数据缓存
         */
        static clearStudentsCache() {
            if (!this.isStorageSupported()) return;
            localStorage.removeItem(this.STUDENTS_CACHE_KEY);
            console.log('学生数据缓存已清除');
        }

        /**
         * 从API获取班级列表
         * @param {string} teacherNo - 教师手机号
         * @param {string} apiBaseUrl - API基础URL
         * @returns {Promise<Array>} 班级列表数组
         */
        static async fetchClassList(teacherNo, apiBaseUrl = '/api/tea-stu') {
            try {
                const response = await fetch(`${apiBaseUrl}/my-classes?teacher_no=${encodeURIComponent(teacherNo)}`);
                if (!response.ok) {
                    throw new Error(`获取班级列表失败: ${response.status}`);
                }

                const data = await response.json();
                if (data.status !== 'success') {
                    throw new Error(data.message || '获取班级列表失败');
                }

                return data.data.class_list || [];
            } catch (error) {
                console.error('获取班级列表失败:', error);
                throw error;
            }
        }

        /**
         * 从API获取班级学生列表
         * @param {string} className - 班级名称
         * @param {string} apiBaseUrl - API基础URL
         * @returns {Promise<Array>} 学生列表数组
         */
        static async fetchClassStudents(className, apiBaseUrl = '/api/tea-stu') {
            try {
                const response = await fetch(`${apiBaseUrl}/class-students?class_name=${encodeURIComponent(className)}`);
                if (!response.ok) {
                    throw new Error(`获取班级学生列表失败: ${response.status}`);
                }

                const data = await response.json();
                if (data.status !== 'success') {
                    throw new Error(data.message || '获取班级学生列表失败');
                }

                return data.data.student_list || [];
            } catch (error) {
                console.error(`获取班级 ${className} 学生列表失败:`, error);
                throw error;
            }
        }
    }

    class TeacherStudentsApp {
        constructor() {
            this.teacherNo = this.getTeacherNo();
            this.apiBaseUrl = '/api/tea-stu';
            this.allClasses = []; // 所有班级
            this.currentSearchTerm = ''; // 当前搜索词
            this.isLoading = false; // 是否正在加载
            this.hasMoreData = true; // 是否还有更多数据
            this.currentPage = 1; // 当前页码
            this.pageSize = 20; // 每页显示数量
            this.allStudentsData = {}; // 所有班级的学生数据
            this.visibleStudentsData = {}; // 当前可见的学生数据
            this.init();
        }

        /**
         * 从页面或cookie中获取教师手机号
         * @returns {string|null}
         */
        getTeacherNo() {
            // 尝试从隐藏元素获取
            const teacherNoElement = document.getElementById('currentUserId');
            if (teacherNoElement) {
                return teacherNoElement.value;
            }

            // 尝试从cookie获取
            const cookies = document.cookie.split(';');
            for (let i = 0; i < cookies.length; i++) {
                const cookie = cookies[i].trim();
                if (cookie.startsWith('teacher_no=')) {
                    return cookie.substring('teacher_no='.length, cookie.length);
                }
            }

            // 尝试从sessionStorage获取
            return sessionStorage.getItem('teacher_no') || 'teacher';
        }

        init() {
            console.log('初始化学生管理应用');

            // 页面打开时刷新缓存
            this.refreshCacheOnPageLoad();

            // 绑定事件
            this.bindEvents();

            // 加载班级列表
            this.loadClassList();

            // 定期刷新数据
            this.setupAutoRefresh();
        }

        bindEvents() {
            // 班级选择器变化事件
            const classSelect = document.getElementById('classSelect');
            if (classSelect) {
                classSelect.addEventListener('change', (event) => {
                    this.onClassSelectionChange(event);
                });
            }

            // 创建班级按钮事件
            const createClassBtn = document.getElementById('createClassBtn');
            if (createClassBtn) {
                createClassBtn.addEventListener('click', () => {
                    this.openCreateClassModal();
                });
            }

            // 创建班级模态对话框事件
            const closeCreateClassModal = document.getElementById('closeCreateClassModal');
            const cancelCreateClassBtn = document.getElementById('cancelCreateClassBtn');
            const confirmCreateClassBtn = document.getElementById('confirmCreateClassBtn');
            const classNameInput = document.getElementById('classNameInput');

            if (closeCreateClassModal) {
                closeCreateClassModal.addEventListener('click', () => {
                    this.closeCreateClassModal();
                });
            }

            if (cancelCreateClassBtn) {
                cancelCreateClassBtn.addEventListener('click', () => {
                    this.closeCreateClassModal();
                });
            }

            if (confirmCreateClassBtn) {
                confirmCreateClassBtn.addEventListener('click', () => {
                    this.createClass();
                });
            }

            // 回车键确认创建
            if (classNameInput) {
                classNameInput.addEventListener('keypress', (e) => {
                    if (e.key === 'Enter') {
                        this.createClass();
                    }
                });
            }

            // 点击模态背景关闭创建班级对话框
            const createClassModal = document.getElementById('createClassModal');
            if (createClassModal) {
                createClassModal.addEventListener('click', (e) => {
                    if (e.target === createClassModal) {
                        this.closeCreateClassModal();
                    }
                });
            }

            // 邀请码模态对话框事件
            const closeInviteCodeModal = document.getElementById('closeInviteCodeModal');
            const confirmInviteCodeBtn = document.getElementById('confirmInviteCodeBtn');
            const copyInviteCodeBtn = document.getElementById('copyInviteCodeBtn');

            if (closeInviteCodeModal) {
                closeInviteCodeModal.addEventListener('click', () => {
                    this.closeInviteCodeModal();
                });
            }

            if (confirmInviteCodeBtn) {
                confirmInviteCodeBtn.addEventListener('click', () => {
                    this.closeInviteCodeModal();
                });
            }

            if (copyInviteCodeBtn) {
                copyInviteCodeBtn.addEventListener('click', () => {
                    this.copyInviteCode();
                });
            }

            // 点击模态背景关闭邀请码对话框
            const inviteCodeModal = document.getElementById('inviteCodeModal');
            if (inviteCodeModal) {
                inviteCodeModal.addEventListener('click', (e) => {
                    if (e.target === inviteCodeModal) {
                        this.closeInviteCodeModal();
                    }
                });
            }

            // 搜索输入框事件
            const searchInput = document.getElementById('searchInput');
            if (searchInput) {
                // 使用防抖处理搜索输入
                let searchTimeout;
                searchInput.addEventListener('input', (event) => {
                    clearTimeout(searchTimeout);
                    searchTimeout = setTimeout(() => {
                        this.currentSearchTerm = event.target.value.trim();
                        this.resetAndFilterStudents();
                    }, 300);
                });
            }

            // 监听滚动事件实现无限滚动
            const mainContent = document.querySelector('.main-content');
            if (mainContent) {
                // 添加防抖处理滚动事件
                let scrollTimeout;
                mainContent.addEventListener('scroll', () => {
                    clearTimeout(scrollTimeout);
                    scrollTimeout = setTimeout(() => {
                        this.handleScroll();
                    }, 100); // 100ms防抖
                });
            }

            // 添加刷新按钮
            if (!document.getElementById('refresh-btn')) {
                const refreshBtn = document.createElement('button');
                refreshBtn.id = 'refresh-btn';
                refreshBtn.className = 'action-btn refresh-btn';
                refreshBtn.innerHTML = '<i class="fas fa-sync-alt"></i> 刷新数据';
                refreshBtn.style.marginTop = '10px';

                const userStatusElement = document.querySelector('.user-status');
                if (userStatusElement) {
                    userStatusElement.parentNode.insertBefore(refreshBtn, userStatusElement.nextSibling);
                }

                refreshBtn.addEventListener('click', () => {
                    this.refreshData();
                    refreshBtn.innerHTML = '<i class="fas fa-sync-alt"></i> 正在刷新...';
                    refreshBtn.disabled = true;

                    setTimeout(() => {
                        refreshBtn.innerHTML = '<i class="fas fa-sync-alt"></i> 刷新数据';
                        refreshBtn.disabled = false;
                    }, 3000);
                });
            }
        }

        // 处理滚动事件
        handleScroll() {
            const mainContent = document.querySelector('.main-content');
            if (!mainContent) return;

            const scrollTop = mainContent.scrollTop;
            const scrollHeight = mainContent.scrollHeight;
            const clientHeight = mainContent.clientHeight;

            // 当滚动到距离底部100px以内时加载更多数据
            if (scrollTop + clientHeight >= scrollHeight - 100) {
                this.loadMoreData();
            }
        }

        // 加载更多数据
        async loadMoreData() {
            if (this.isLoading || !this.hasMoreData) return;

            this.isLoading = true;
            this.showLoadingIndicator();

            try {
                // 这里可以根据需要加载更多数据
                // 目前我们是一次性加载所有数据，但可以通过分页来优化
                await this.loadVisibleStudents();

                this.isLoading = false;
                this.hideLoadingIndicator();
            } catch (error) {
                console.error('加载更多数据失败:', error);
                this.showErrorMessage('加载更多数据失败');
                this.isLoading = false;
                this.hideLoadingIndicator();
            }
        }

        // 显示加载指示器
        showLoadingIndicator() {
            let loadingIndicator = document.getElementById('loading-indicator');
            if (!loadingIndicator) {
                loadingIndicator = document.createElement('div');
                loadingIndicator.id = 'loading-indicator';
                loadingIndicator.innerHTML = '<div class="loading-spinner"><i class="fas fa-spinner fa-spin"></i> 加载中...</div>';
                loadingIndicator.style.textAlign = 'center';
                loadingIndicator.style.padding = '20px';
                loadingIndicator.style.color = '#666';

                const container = document.getElementById('classListContainer');
                if (container) {
                    container.parentNode.insertBefore(loadingIndicator, container.nextSibling);
                }
            }
            loadingIndicator.style.display = 'block';
        }

        // 隐藏加载指示器
        hideLoadingIndicator() {
            const loadingIndicator = document.getElementById('loading-indicator');
            if (loadingIndicator) {
                loadingIndicator.style.display = 'none';
            }
        }

        async loadClassList() {
            if (!this.teacherNo) {
                console.error('无法获取教师手机号，无法加载班级列表');
                this.showErrorMessage('无法获取教师身份信息，请重新登录');
                return;
            }

            try {
                // 尝试从缓存获取
                let classList = TeacherCache.getCachedStudentsData()?.classList;

                // 如果缓存中没有，从API获取
                if (!classList) {
                    console.log('缓存中没有班级列表，从API获取...');
                    classList = await TeacherCache.fetchClassList(this.teacherNo, this.apiBaseUrl);

                    // 缓存数据
                    const cacheData = TeacherCache.getCachedStudentsData() || {};
                    cacheData.classList = classList;
                    TeacherCache.setStudentsData(cacheData);
                } else {
                    console.log('使用缓存的班级列表');
                }

                this.allClasses = classList;

                // 更新班级选择器
                this.updateClassSelector(classList);

                // 加载所有班级的学生数据
                await this.loadAllClassStudents();

            } catch (error) {
                console.error('加载班级列表失败:', error);
                this.showErrorMessage('无法加载班级列表，请检查网络连接');
            }
        }

        updateClassSelector(classList) {
            const classSelect = document.getElementById('classSelect');
            if (classSelect) {
                // 保存当前选中的值
                const currentValue = classSelect.value;

                // 清空并重新填充选项
                classSelect.innerHTML = '<option value="">全部班级</option>';

                classList.forEach(cls => {
                    const option = document.createElement('option');
                    option.value = cls.class_name;
                    option.textContent = cls.class_name;
                    classSelect.appendChild(option);
                });

                // 恢复之前的选择
                classSelect.value = currentValue;
            }
        }

        async loadAllClassStudents() {
            try {
                console.log('加载所有班级的学生数据...');

                // 显示加载状态
                this.showLoadingState();

                // 获取缓存数据
                let cachedData = TeacherCache.getCachedStudentsData() || {};
                let studentsData = cachedData.studentsData || {};

                // 并行获取所有班级的学生数据
                const studentDataPromises = this.allClasses.map(async cls => {
                    try {
                        const students = await TeacherCache.fetchClassStudents(cls.class_name, this.apiBaseUrl);
                        return {
                            className: cls.class_name,
                            students: students
                        };
                    } catch (error) {
                        console.error(`获取班级 ${cls.class_name} 学生数据失败:`, error);
                        return {
                            className: cls.class_name,
                            students: []
                        };
                    }
                });

                const results = await Promise.all(studentDataPromises);

                // 更新学生数据
                results.forEach(result => {
                    this.allStudentsData[result.className] = result.students;
                    this.visibleStudentsData[result.className] = result.students.slice(0, this.pageSize); // 初始只显示前pageSize条
                });

                // 缓存数据
                cachedData.studentsData = this.allStudentsData;
                TeacherCache.setStudentsData(cachedData);

                // 更新UI显示
                this.updateStudentDisplay();

                console.log('所有班级学生数据加载完成');

            } catch (error) {
                console.error('加载学生数据失败:', error);
                this.showErrorMessage('加载学生数据失败，请检查网络连接');
            }
        }

        // 加载可见的学生数据
        async loadVisibleStudents() {
            // 这里可以实现分页加载逻辑
            // 目前我们简单地显示所有数据
            this.updateStudentDisplay();
        }

        updateStudentDisplay() {
            // 动态生成班级卡片
            this.generateClassCards();

            // 填充每个班级的学生数据
            Object.keys(this.visibleStudentsData).forEach(className => {
                const students = this.visibleStudentsData[className];
                const tbody = document.querySelector(`tbody[id="studentTableBody-${className}"]`);

                if (tbody && students) {
                    // 应用当前搜索过滤
                    const filteredStudents = this.filterStudentsBySearch(students, this.currentSearchTerm);
                    this.renderStudents(tbody, filteredStudents, className);
                }
            });
        }

        generateClassCards() {
            const container = document.getElementById('classListContainer');
            if (!container) return;

            // 清空容器
            container.innerHTML = '';

            // 为每个班级生成卡片
            this.allClasses.forEach(cls => {
                const classCard = document.createElement('div');
                classCard.className = 'class-card';
                classCard.dataset.class = cls.class_name;
                const inviteCode = cls.invite_code || '暂无邀请码';

                classCard.innerHTML = `
                    <div class="class-header">
                        <div class="class-title-group">
                            <h3><i class="fas fa-chalkboard-teacher"></i> ${this.escapeHtml(cls.class_name)}</h3>
                            <div class="invite-code-inline">
                                <span>邀请码：</span>
                                <strong>${this.escapeHtml(inviteCode)}</strong>
                                <button class="action-btn tiny-btn copy-invite-btn" type="button">
                                    <i class="fas fa-copy"></i> 复制
                                </button>
                            </div>
                        </div>
                        <span class="class-student-count">学生数: 0</span>
                        <button class="action-btn small-btn delete-btn" type="button"><i class="fas fa-trash"></i> 删除班级</button>
                    </div>
                    <div class="student-list-container">
                        <table class="student-table">
                            <thead>
                                <tr>
                                    <th>学号</th>
                                    <th>姓名</th>
                                    <th>角色</th>
                                    <th>加入时间</th>
                                    <th>提问次数</th>
                                    <th>登录次数</th>
                                    <th>代码练习次数</th>
                                    <th>操作</th>
                                </tr>
                            </thead>
                            <tbody id="studentTableBody-${cls.class_name}">
                                <!-- 学生数据将动态加载 -->
                            </tbody>
                        </table>
                    </div>
                `;

                container.appendChild(classCard);

                const copyInviteBtn = classCard.querySelector('.copy-invite-btn');
                if (copyInviteBtn) {
                    copyInviteBtn.addEventListener('click', () => this.copyTextToClipboard(inviteCode, '邀请码已复制到剪贴板'));
                }

                const deleteBtn = classCard.querySelector('.delete-btn');
                if (deleteBtn) {
                    deleteBtn.addEventListener('click', () => this.deleteClass(cls.class_name));
                }
            });
        }

        escapeHtml(value) {
            return String(value ?? '').replace(/[&<>"']/g, char => ({
                '&': '&amp;',
                '<': '&lt;',
                '>': '&gt;',
                '"': '&quot;',
                "'": '&#39;'
            }[char]));
        }

        filterStudentsBySearch(students, searchTerm) {
            if (!searchTerm) {
                return students;
            }

            const term = searchTerm.toLowerCase();
            return students.filter(student => {
                return (student.student_no && student.student_no.toLowerCase().includes(term)) ||
                       (student.student_name && student.student_name.toLowerCase().includes(term));
            });
        }

        async renderStudents(tbody, students, className) {
            tbody.innerHTML = '';

            if (students.length === 0) {
                const row = document.createElement('tr');
                row.innerHTML = `
                    <td colspan="8" style="text-align: center;">暂无学生数据</td>
                `;
                tbody.appendChild(row);
                return;
            }

            students.forEach(student => {
                const row = document.createElement('tr');
                const lastLogin = student.join_time || '2025-12-01 10:30:45';

                row.innerHTML = `
                    <td>${student.student_no || '未知'}</td>
                    <td>${student.student_name || '未知姓名'}</td>
                    <td>学生</td>
                    <td>${lastLogin}</td>
                    <td>${student.question_count ?? 0}</td>
                    <td>${student.login_count ?? 0}</td>
                    <td>${student.practice_count ?? 0}</td>
                    <td>
                        <button class="action-btn small-btn view-btn" onclick="teacherStudentsApp.viewStudent('${student.student_no}', '${className}')"><i class="fas fa-eye"></i> 查看</button>
                        <button class="action-btn small-btn edit-btn" onclick="teacherStudentsApp.editStudent('${student.student_no}', '${className}')"><i class="fas fa-edit"></i> 删除</button>
                    </td>
                `;
                tbody.appendChild(row);
            });

            // 更新班级学生数量
            const countElement = document.querySelector(`.class-card[data-class="${className}"] .class-student-count`);
            if (countElement) {
                countElement.textContent = `学生数: ${students.length}`;
            }
        }

        // 重置并过滤学生数据
        resetAndFilterStudents() {
            // 重新应用过滤并更新显示
            this.updateStudentDisplay();
        }

        /**
         * 处理班级选择变更事件
         * @param {Event} event - change事件对象
         */
        onClassSelectionChange(event) {
            const selectedClass = event.target.value;
            console.log('选择班级:', selectedClass);

            // 显示/隐藏对应的班级卡片
            const classCards = document.querySelectorAll('.class-card');
            classCards.forEach(card => {
                if (selectedClass === '' || card.dataset.class === selectedClass) {
                    card.style.display = 'block';
                } else {
                    card.style.display = 'none';
                }
            });
        }

        viewStudent(studentNo, className) {
            console.log('查看学生:', studentNo, '班级:', className);
            // 跳转到学生详情页面
            window.location.href = `/teacher/student/detail?student_no=${studentNo}`;
        }

        async editStudent(studentNo, className) {
            // 确认删除操作
            const confirmed = confirm(`确定要删除学生 "${studentNo}" 吗？此操作不可撤销。`);
            if (!confirmed) {
                return;
            }

            try {
                // 发送删除请求到后端API
                const response = await fetch('/api/tea-stu/remove-student', {
                    method: 'POST',
                    headers: {
                        'Content-Type': 'application/json',
                    },
                    body: JSON.stringify({
                        class_name: className,
                        student_no: studentNo,
                        teacher_no: this.teacherNo
                    })
                });

                const data = await response.json();

                if (data.status === 'success') {
                    // 删除成功，立即刷新学生列表
                    console.log('学生删除成功，正在刷新学生列表...');
                    await this.refreshData();
                    
                    // 显示成功消息
                    this.showSuccessMessage(`学生 "${studentNo}" 删除成功`);
                } else {
                    // 显示错误消息
                    this.showErrorMessage(data.message || '删除学生失败');
                }
            } catch (error) {
                console.error('删除学生失败:', error);
                this.showErrorMessage('删除学生失败，请检查网络连接');
            }
        }

        showLoadingState() {
            // 可以在这里添加加载状态的UI反馈
            console.log('正在加载数据...');
        }

        /**
         * 页面打开时刷新缓存
         */
        async refreshCacheOnPageLoad() {
            try {
                console.log('页面加载时刷新缓存...');
                // 清除现有的缓存
                TeacherCache.clearStudentsCache();
                console.log('缓存已清除，将从API获取最新数据');
            } catch (error) {
                console.error('页面加载时刷新缓存失败:', error);
            }
        }

        async refreshData() {
            try {
                console.log('刷新学生管理数据...');
                TeacherCache.clearStudentsCache();

                // 重新加载班级列表
                await this.loadClassList();

                console.log('学生管理数据刷新成功');
                this.showSuccessMessage('数据刷新成功');

            } catch (error) {
                console.error('刷新学生管理数据失败:', error);
                this.showErrorMessage('数据刷新失败，请检查网络连接');
            }
        }

        setupAutoRefresh() {
            // 每30分钟自动刷新数据
            setInterval(() => {
                console.log('自动刷新学生管理数据...');
                this.refreshData();
            }, 30 * 60 * 1000);
        }

        showSuccessMessage(message) {
            this.showMessage(message, 'success');
        }

        showInfoMessage(message) {
            this.showMessage(message, 'info');
        }

        showWarningMessage(message) {
            this.showMessage(message, 'warning');
        }

        showErrorMessage(message) {
            this.showMessage(message, 'error');
        }

        showMessage(message, type) {
            let container = document.getElementById('message-container');
            if (!container) {
                container = document.createElement('div');
                container.id = 'message-container';
                container.style.position = 'fixed';
                container.style.top = '20px';
                container.style.right = '20px';
                container.style.zIndex = '1000';
                document.body.appendChild(container);
            }

            const messageDiv = document.createElement('div');
            messageDiv.className = `message ${type}`;
            messageDiv.textContent = message;
            container.appendChild(messageDiv);

            // 3秒后自动隐藏
            setTimeout(() => {
                messageDiv.style.opacity = '0';
                setTimeout(() => {
                    if (container.contains(messageDiv)) {
                        container.removeChild(messageDiv);
                    }
                }, 500);
            }, 3000);

            // 添加CSS样式
            if (!document.getElementById('message-styles')) {
                const style = document.createElement('style');
                style.id = 'message-styles';
                style.textContent = `
                    .message {
                        padding: 12px 20px;
                        margin-bottom: 10px;
                        border-radius: 4px;
                        color: white;
                        font-weight: bold;
                        transition: opacity 0.5s;
                        box-shadow: 0 2px 10px rgba(0,0,0,0.2);
                    }
                    .message.success {
                        background-color: #28a745;
                    }
                    .message.info {
                        background-color: #17a2b8;
                    }
                    .message.warning {
                        background-color: #ffc107;
                        color: #212529;
                    }
                    .message.error {
                        background-color: #dc3545;
                    }
                    .loading-spinner {
                        display: flex;
                        align-items: center;
                        justify-content: center;
                        gap: 10px;
                    }
                `;
                document.head.appendChild(style);
            }
        }

        /**
         * 打开创建班级模态对话框
         */
        openCreateClassModal() {
            const modal = document.getElementById('createClassModal');
            const classNameInput = document.getElementById('classNameInput');
            
            if (modal && classNameInput) {
                modal.style.display = 'block';
                classNameInput.value = '';
                classNameInput.focus();
                
                // 阻止背景滚动
                document.body.style.overflow = 'hidden';
            }
        }

        /**
         * 打开邀请码展示模态对话框
         * @param {string} inviteCode - 邀请码
         */
        openInviteCodeModal(inviteCode) {
            const modal = document.getElementById('inviteCodeModal');
            const inviteCodeText = document.getElementById('inviteCodeText');
            
            if (modal && inviteCodeText) {
                inviteCodeText.textContent = inviteCode;
                modal.style.display = 'block';
                
                // 阻止背景滚动
                document.body.style.overflow = 'hidden';
            }
        }

        /**
         * 关闭邀请码展示模态对话框
         */
        closeInviteCodeModal() {
            const modal = document.getElementById('inviteCodeModal');
            if (modal) {
                modal.style.display = 'none';
                document.body.style.overflow = 'auto';
            }
        }

        /**
         * 复制邀请码到剪贴板
         */
        copyInviteCode() {
            const inviteCodeText = document.getElementById('inviteCodeText');
            if (inviteCodeText) {
                const text = inviteCodeText.textContent;
                this.copyTextToClipboard(text, '邀请码已复制到剪贴板', inviteCodeText);
            }
        }

        copyTextToClipboard(text, successMessage, fallbackNode = null) {
            if (navigator.clipboard && window.isSecureContext) {
                navigator.clipboard.writeText(text).then(() => {
                    this.showSuccessMessage(successMessage);
                }).catch(err => {
                    console.error('复制失败:', err);
                    this.fallbackCopyText(text, successMessage, fallbackNode);
                });
                return;
            }

            this.fallbackCopyText(text, successMessage, fallbackNode);
        }

        fallbackCopyText(text, successMessage, fallbackNode = null) {
            try {
                if (fallbackNode) {
                    const range = document.createRange();
                    range.selectNode(fallbackNode);
                    window.getSelection().removeAllRanges();
                    window.getSelection().addRange(range);
                    document.execCommand('copy');
                    window.getSelection().removeAllRanges();
                } else {
                    const tempInput = document.createElement('textarea');
                    tempInput.value = text;
                    tempInput.style.position = 'fixed';
                    tempInput.style.left = '-9999px';
                    document.body.appendChild(tempInput);
                    tempInput.select();
                    document.execCommand('copy');
                    document.body.removeChild(tempInput);
                }
                this.showSuccessMessage(successMessage);
            } catch (error) {
                console.error('降级复制失败:', error);
                this.showWarningMessage(`请手动复制邀请码：${text}`);
            }
        }

        /**
         * 关闭创建班级模态对话框
         */
        closeCreateClassModal() {
            const modal = document.getElementById('createClassModal');
            if (modal) {
                modal.style.display = 'none';
                document.body.style.overflow = 'auto';
            }
        }

        /**
         * 创建班级
         */
        async createClass() {
            const classNameInput = document.getElementById('classNameInput');
            const className = classNameInput ? classNameInput.value.trim() : '';
            
            if (!className) {
                this.showWarningMessage('请输入班级名称');
                return;
            }
            
            if (className.length > 50) {
                this.showWarningMessage('班级名称长度不能超过50个字符');
                return;
            }
            
            if (!this.teacherNo) {
                this.showErrorMessage('无法获取教师身份信息，请重新登录');
                return;
            }
            
            // 防止重复提交
            const confirmBtn = document.getElementById('confirmCreateClassBtn');
            if (confirmBtn && confirmBtn.disabled) {
                return; // 如果按钮已禁用，说明正在提交中
            }
            
            try {
                // 显示加载状态
                const originalHtml = confirmBtn.innerHTML;
                confirmBtn.innerHTML = '<i class="fas fa-spinner fa-spin"></i> 创建中...';
                confirmBtn.disabled = true;
                
                // 调用创建班级API
                const response = await fetch(`${this.apiBaseUrl}/create-class`, {
                    method: 'POST',
                    headers: {
                        'Content-Type': 'application/json',
                    },
                    body: JSON.stringify({
                        teacher_no: this.teacherNo,
                        class_name: className
                    })
                });
                
                const data = await response.json();
                
                if (data.status === 'success') {
                    // 关闭创建班级模态对话框
                    this.closeCreateClassModal();
                    
                    // 显示邀请码模态对话框
                    if (data.data && data.data.invite_code) {
                        this.openInviteCodeModal(data.data.invite_code);
                    }
                    
                    // 重新加载班级列表和学生数据
                    await this.loadClassList();
                    
                    // 刷新缓存
                    TeacherCache.clearStudentsCache();
                } else {
                    // 特别处理班级名称重复的情况
                    if (data.message && data.message.includes('已存在')) {
                        this.showErrorMessage(`班级名称"${className}"已存在，请使用其他名称`);
                    } else {
                        this.showErrorMessage(data.message || '创建班级失败');
                    }
                }
            } catch (error) {
                console.error('创建班级失败:', error);
                this.showErrorMessage('创建班级失败，请检查网络连接');
            } finally {
                // 确保总是恢复按钮状态
                if (confirmBtn) {
                    confirmBtn.innerHTML = '<i class="fas fa-check"></i> 确认创建';
                    confirmBtn.disabled = false;
                }
            }
        }
        /**
         * 删除指定班级
         * @param {string} className - 要删除的班级名称
         */
        async deleteClass(className) {
            // 确认删除操作
            const confirmed = confirm(`确定要删除班级 "${className}" 吗？此操作不可撤销。`);
            if (!confirmed) {
                return;
            }

            try {
                // 发送删除请求到后端API
                const response = await fetch(`${this.apiBaseUrl}/delete-class`, {
                    method: 'POST',
                    headers: {
                        'Content-Type': 'application/json',
                    },
                    body: JSON.stringify({
                        class_name: className,
                        teacher_no: this.teacherNo
                    })
                });

                const data = await response.json();

                if (data.status === 'success') {
                    // 删除成功，从界面移除对应班级卡片
                    const classCard = document.querySelector(`.class-card[data-class="${className}"]`);
                    if (classCard) {
                        classCard.remove();
                    }

                    // 从allClasses数组中移除该班级
                    this.allClasses = this.allClasses.filter(cls => cls.class_name !== className);

                    // 更新班级选择器
                    this.updateClassSelector(this.allClasses);

                    // 显示成功消息
                    this.showSuccessMessage(`班级 "${className}" 删除成功`);
                } else {
                    // 显示错误消息
                    this.showErrorMessage(data.message || '删除班级失败');
                }
            } catch (error) {
                console.error('删除班级失败:', error);
                this.showErrorMessage('删除班级失败，请检查网络连接');
            }
        }

    }

    // 添加登出函数
    window.logout = function() {
        // 清除缓存
        TeacherCache.clearStudentsCache();

        // 清除session
        sessionStorage.clear();

        // 重定向到登录页
        window.location.href = '/logout';
    };

    // 将应用实例暴露到全局作用域，供HTML中的事件处理器使用
    window.teacherStudentsApp = new TeacherStudentsApp();

})();
