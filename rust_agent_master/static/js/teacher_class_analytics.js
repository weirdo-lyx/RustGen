(function () {
    'use strict';

    // 页面加载完成后初始化
    document.addEventListener('DOMContentLoaded', () => {
        window.teacherClassAnalyticsApp = new TeacherClassAnalyticsApp();
    });

    class TeacherCache {
        static TEACHER_DATA_KEY = 'teacher_full_data';
        static CLASS_ANALYTICS_CACHE_KEY = 'class_analytics_data';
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
         * 获取缓存的班级分析数据
         * @returns {Object|null} 班级分析数据对象或null
         */
        static getCachedClassAnalyticsData() {
            if (!this.isStorageSupported()) return null;

            const cachedData = localStorage.getItem(this.CLASS_ANALYTICS_CACHE_KEY);
            if (!cachedData) return null;

            try {
                const parsedData = JSON.parse(cachedData);
                // 检查缓存是否过期
                const cacheAge = Date.now() - new Date(parsedData.timestamp).getTime();
                if (cacheAge > this.CACHE_EXPIRATION) {
                    this.clearClassAnalyticsCache();
                    return null;
                }
                return parsedData.data;
            } catch (e) {
                console.error('解析班级分析缓存数据失败:', e);
                this.clearClassAnalyticsCache();
                return null;
            }
        }

        /**
         * 设置班级分析数据到缓存
         * @param {Object} analyticsData - 班级分析数据对象
         */
        static setClassAnalyticsData(analyticsData) {
            if (!this.isStorageSupported()) return;

            const dataToCache = {
                data: analyticsData,
                timestamp: new Date().toISOString()
            };

            try {
                localStorage.setItem(this.CLASS_ANALYTICS_CACHE_KEY, JSON.stringify(dataToCache));
                console.log('班级分析数据已缓存');
            } catch (e) {
                console.error('缓存班级分析数据失败:', e);
                // 尝试清理旧数据后重试
                try {
                    localStorage.clear();
                    localStorage.setItem(this.CLASS_ANALYTICS_CACHE_KEY, JSON.stringify(dataToCache));
                    console.log('清理存储后，班级分析数据已缓存');
                } catch (clearErr) {
                    console.error('无法缓存班级分析数据，存储空间可能已满');
                }
            }
        }

        /**
         * 清除班级分析数据缓存
         */
        static clearClassAnalyticsCache() {
            if (!this.isStorageSupported()) return;
            localStorage.removeItem(this.CLASS_ANALYTICS_CACHE_KEY);
            console.log('班级分析数据缓存已清除');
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

        /**
         * 从API获取班级知识点统计
         * @param {string} className - 班级名称
         * @param {string} apiBaseUrl - API基础URL
         * @returns {Promise<Array>} 知识点统计数组
         */
        static async fetchClassKnowledgeSummary(className, apiBaseUrl = '/api/tea-stu') {
            try {
                const response = await fetch(`${apiBaseUrl}/class-knowledge-summary?class_name=${encodeURIComponent(className)}`);
                if (!response.ok) {
                    throw new Error(`获取班级知识点统计失败: ${response.status}`);
                }

                const data = await response.json();
                if (data.status !== 'success') {
                    throw new Error(data.message || '获取班级知识点统计失败');
                }

                return data.data.knowledge_summary || [];
            } catch (error) {
                console.error(`获取班级 ${className} 知识点统计失败:`, error);
                throw error;
            }
        }

        /**
         * 从API获取班级登录统计
         * @param {string} className - 班级名称
         * @param {string} startTime - 开始时间
         * @param {string} endTime - 结束时间
         * @param {string} apiBaseUrl - API基础URL
         * @returns {Promise<Array>} 登录统计数组
         */
        static async fetchClassLoginStats(className, startTime, endTime, apiBaseUrl = '/api/tea-stu') {
            try {
                const response = await fetch(`${apiBaseUrl}/class-login-stats?class_name=${encodeURIComponent(className)}&start_time=${encodeURIComponent(startTime)}&end_time=${encodeURIComponent(endTime)}`);
                if (!response.ok) {
                    throw new Error(`获取班级登录统计失败: ${response.status}`);
                }

                const data = await response.json();
                if (data.status !== 'success') {
                    throw new Error(data.message || '获取班级登录统计失败');
                }

                return data.data.daily_login_stats || [];
            } catch (error) {
                console.error(`获取班级 ${className} 登录统计失败:`, error);
                throw error;
            }
        }
    }

    class TeacherClassAnalyticsApp {
        constructor() {
            this.teacherNo = this.getTeacherNo();
            this.apiBaseUrl = '/api/tea-stu';
            this.activityChart = null;
            this.knowledgeChart = null;
            this.questionTypeChart = null;
            this.studentEngagementChart = null;
            this.chartsInitialized = false;
            this.selectedClasses = []; // 当前选中的班级
            this.allClasses = []; // 所有班级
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
            console.log('初始化班级分析应用');

            // 页面打开时刷新缓存
            this.refreshCacheOnPageLoad();

            // 绑定事件
            this.bindEvents();

            // 初始化图表
            this.initCharts();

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

            // 时间范围选择器变化事件
            const timeRangeSelect = document.getElementById('timeRangeSelect');
            if (timeRangeSelect) {
                timeRangeSelect.addEventListener('change', () => {
                    this.loadDataForSelectedClasses();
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

        initCharts() {
            // 销毁现有图表实例（如果存在）
            if (this.activityChart) {
                this.activityChart.destroy();
                this.activityChart = null;
            }
            if (this.knowledgeChart) {
                this.knowledgeChart.destroy();
                this.knowledgeChart = null;
            }
            if (this.questionTypeChart) {
                this.questionTypeChart.destroy();
                this.questionTypeChart = null;
            }
            if (this.studentEngagementChart) {
                this.studentEngagementChart.destroy();
                this.studentEngagementChart = null;
            }

            // 初始化班级活跃度趋势图
            const activityCanvas = document.getElementById('classActivityChart');
            if (activityCanvas) {
                const activityCtx = activityCanvas.getContext('2d');
                if (activityCtx) {
                    this.activityChart = new Chart(activityCtx, {
                        type: 'line',
                        data: {
                            labels: ['周一', '周二', '周三', '周四', '周五', '周六', '周日'],
                            datasets: []
                        },
                        options: {
                            responsive: true,
                            maintainAspectRatio: false,
                            scales: {
                                y: {
                                    beginAtZero: true,
                                    ticks: {
                                        precision: 0
                                    }
                                }
                            }
                        }
                    });
                }
            }

            // 初始化班级知识点疑难分布图
            const knowledgeCanvas = document.getElementById('classKnowledgeChart');
            if (knowledgeCanvas) {
                const knowledgeCtx = knowledgeCanvas.getContext('2d');
                if (knowledgeCtx) {
                    this.knowledgeChart = new Chart(knowledgeCtx, {
                        type: 'bar',
                        data: {
                            labels: [],
                            datasets: []
                        },
                        options: {
                            indexAxis: 'y',
                            responsive: true,
                            maintainAspectRatio: false,
                            scales: {
                                x: {
                                    beginAtZero: true
                                }
                            }
                        }
                    });
                }
            }

            // 初始化班级问题类型分布图
            const questionTypeCanvas = document.getElementById('classQuestionTypeChart');
            if (questionTypeCanvas) {
                const questionTypeCtx = questionTypeCanvas.getContext('2d');
                if (questionTypeCtx) {
                    this.questionTypeChart = new Chart(questionTypeCtx, {
                        type: 'doughnut',
                        data: {
                            labels: [],
                            datasets: [{
                                data: [],
                                backgroundColor: [
                                    '#4e73df', '#1cc88a', '#36b9cc', '#f6c23e', '#858796',
                                    '#e74a3b', '#6f42c1', '#20c997', '#fd7e14', '#6c757d'
                                ]
                            }]
                        },
                        options: {
                            responsive: true,
                            maintainAspectRatio: false,
                            plugins: {
                                legend: {
                                    position: 'right'
                                }
                            }
                        }
                    });
                }
            }

            // 初始化学生活跃度分布图
            const studentEngagementCanvas = document.getElementById('studentEngagementChart');
            if (studentEngagementCanvas) {
                const studentEngagementCtx = studentEngagementCanvas.getContext('2d');
                if (studentEngagementCtx) {
                    this.studentEngagementChart = new Chart(studentEngagementCtx, {
                        type: 'bar',
                        data: {
                            labels: ['非常活跃', '活跃', '一般', '不活跃', '非常不活跃'],
                            datasets: [{
                                label: '学生数量',
                                data: [0, 0, 0, 0, 0],
                                backgroundColor: '#4e73df'
                            }]
                        },
                        options: {
                            indexAxis: 'y',
                            responsive: true,
                            maintainAspectRatio: false,
                            scales: {
                                x: {
                                    beginAtZero: true,
                                    ticks: {
                                        precision: 0
                                    }
                                }
                            }
                        }
                    });
                }
            }

            // 标记图表已初始化完成
            this.chartsInitialized = true;
            console.log('班级分析图表初始化完成');
        }

        async loadClassList() {
            if (!this.teacherNo) {
                console.error('无法获取教师手机号，无法加载班级列表');
                this.showErrorMessage('无法获取教师身份信息，请重新登录');
                return;
            }

            try {
                // 尝试从缓存获取
                let classList = TeacherCache.getCachedClassAnalyticsData()?.classList;

                // 如果缓存中没有，从API获取
                if (!classList) {
                    console.log('缓存中没有班级列表，从API获取...');
                    classList = await TeacherCache.fetchClassList(this.teacherNo, this.apiBaseUrl);

                    // 缓存数据
                    const cacheData = TeacherCache.getCachedClassAnalyticsData() || {};
                    cacheData.classList = classList;
                    TeacherCache.setClassAnalyticsData(cacheData);
                } else {
                    console.log('使用缓存的班级列表');
                }

                this.allClasses = classList;

                // 更新班级选择器
                this.updateClassSelector(classList);

                // 默认选择所有班级
                this.selectAllClasses();

            } catch (error) {
                console.error('加载班级列表失败:', error);
                this.showErrorMessage('无法加载班级列表，请检查网络连接');
            }
        }

        updateClassSelector(classList) {
            const classSelect = document.getElementById('classSelect');
            const compareClassSelect = document.getElementById('compareClassSelect');

            if (classSelect) {
                // 保存当前选中的值
                const currentValue = Array.from(classSelect.selectedOptions).map(option => option.value);

                // 清空并重新填充选项
                classSelect.innerHTML = '<option value="ALL" data-all-select="true">全部班级</option>';

                classList.forEach(cls => {
                    const option = document.createElement('option');
                    option.value = cls.class_name;
                    option.textContent = cls.class_name;
                    classSelect.appendChild(option);
                });

                // 恢复之前的选择
                if (currentValue.length > 0) {
                    Array.from(classSelect.options).forEach(option => {
                        if (currentValue.includes(option.value)) {
                            option.selected = true;
                        }
                    });
                }
            }

            if (compareClassSelect) {
                // 保存当前选中的值
                const currentValue = compareClassSelect.value;

                // 清空并重新填充选项
                compareClassSelect.innerHTML = '<option value="">无对比</option>';

                classList.forEach(cls => {
                    const option = document.createElement('option');
                    option.value = cls.class_name;
                    option.textContent = cls.class_name;
                    compareClassSelect.appendChild(option);
                });

                // 恢复之前的选择
                compareClassSelect.value = currentValue;
            }
        }

        selectAllClasses() {
            const classSelect = document.getElementById('classSelect');
            if (classSelect) {
                // 选择所有班级（除了"全部班级"选项）
                Array.from(classSelect.options).forEach((option, index) => {
                    if (index > 0) { // 跳过第一个"全部班级"选项
                        option.selected = true;
                    }
                });

                this.onClassSelectionChange();
            }
        }

        /**
         * 处理班级选择变更事件
         * @param {Event} event - change事件对象
         */
        onClassSelectionChange(event) {
            const classSelect = document.getElementById('classSelect');
            if (!classSelect) return;

            const selectedOptions = Array.from(classSelect.selectedOptions);
            const allSelectOption = Array.from(classSelect.options).find(option =>
                option.dataset.allSelect === 'true'
            );

            // 检查是否选择了"全部班级"选项
            const hasAllSelectOption = selectedOptions.some(option =>
                option.dataset.allSelect === 'true'
            );

            if (hasAllSelectOption) {
                // 如果选择了"全部班级"选项，则选中所有其他班级
                Array.from(classSelect.options).forEach(option => {
                    if (option.value !== '') { // 不要选中空值选项
                        option.selected = true;
                    }
                });
            }

            // 获取选中的班级（过滤掉空值和特殊选项）
            this.selectedClasses = Array.from(classSelect.selectedOptions)
                .map(option => option.value)
                .filter(value => value !== '' && value !== 'ALL');

            console.log('选中的班级:', this.selectedClasses);

            // 加载选中班级的数据
            this.loadDataForSelectedClasses();
        }

        async loadDataForSelectedClasses() {
            if (this.selectedClasses.length === 0) {
                console.log('未选择任何班级，清空数据');
                this.clearAllData();
                return;
            }

            try {
                console.log('加载选中班级的数据:', this.selectedClasses);

                // 显示加载状态
                this.showLoadingState();

                // 获取时间范围
                const timeRange = this.getTimeRange();

                // 获取对比班级
                const compareClassSelect = document.getElementById('compareClassSelect');
                const compareClass = compareClassSelect ? compareClassSelect.value : '';

                // 合并主选班级和对比班级
                let allClassesToLoad = [...this.selectedClasses];
                if (compareClass && !this.selectedClasses.includes(compareClass)) {
                    allClassesToLoad.push(compareClass);
                }

                // 并行获取所有班级的数据
                const classDataPromises = allClassesToLoad.map(async className => {
                    const students = await TeacherCache.fetchClassStudents(className, this.apiBaseUrl);
                    const knowledgeSummary = await TeacherCache.fetchClassKnowledgeSummary(className, this.apiBaseUrl);
                    const loginStats = await TeacherCache.fetchClassLoginStats(
                        className,
                        timeRange.startTime,
                        timeRange.endTime,
                        this.apiBaseUrl
                    );

                    // 修复：正确等待calculateClassEngagement异步方法
                    const avgEngagement = await this.calculateClassEngagement(loginStats, students);

                    return {
                        className,
                        students,
                        knowledgeSummary,
                        loginStats,
                        studentCount: students.length,
                        questionCount: knowledgeSummary.reduce((sum, item) => sum + (item.total_question_count || 0), 0),
                        avgEngagement: avgEngagement,
                        isCompareClass: className === compareClass
                    };
                });

                const classDataResults = await Promise.allSettled(classDataPromises);
                const successfulResults = classDataResults
                    .filter(result => result.status === 'fulfilled')
                    .map(result => result.value);

                if (successfulResults.length === 0) {
                    throw new Error('所有班级数据获取都失败了');
                }

                // 分离主选班级和对比班级数据
                const mainClassResults = successfulResults.filter(data => !data.isCompareClass);
                const compareClassResult = successfulResults.find(data => data.isCompareClass);

                // 更新UI
                this.updateDashboard(mainClassResults);
                await this.updateCharts(mainClassResults, compareClassResult);
                this.updateTable(mainClassResults, compareClassResult);
                await this.loadTeacherInsights(mainClassResults[0]?.className || '');

                console.log('班级数据分析完成', {
                    mainClasses: mainClassResults,
                    compareClass: compareClassResult
                });

            } catch (error) {
                console.error('加载班级数据失败:', error);
                this.showErrorMessage('加载班级数据失败，请检查网络连接');
                this.clearAllData();
            }
        }

        async loadTeacherInsights(className) {
            if (!className) return;

            const learningBody = document.getElementById('learningReportTableBody');
            const riskBody = document.getElementById('riskStudentsTableBody');
            const commonPanel = document.getElementById('commonIssuesPanel');

                if (learningBody) learningBody.innerHTML = '<tr><td colspan="7">正在加载知识点疑难分析...</td></tr>';
            if (riskBody) riskBody.innerHTML = '<tr><td colspan="6">正在加载风险预警...</td></tr>';
            if (commonPanel) commonPanel.innerHTML = '<p>正在加载共性问题...</p>';

            try {
                const [learningRes, riskRes, commonRes] = await Promise.all([
                    fetch(`${this.apiBaseUrl}/class-knowledge-difficulty?class_name=${encodeURIComponent(className)}`),
                    fetch(`${this.apiBaseUrl}/high-risk-students?class_name=${encodeURIComponent(className)}`),
                    fetch(`${this.apiBaseUrl}/common-issues?class_name=${encodeURIComponent(className)}&limit=8`)
                ]);

                const [learningData, riskData, commonData] = await Promise.all([
                    learningRes.json(),
                    riskRes.json(),
                    commonRes.json()
                ]);

                this.renderLearningReport(
                    learningData.data?.knowledge_difficulty ||
                    learningData.data?.knowledge_mastery ||
                    []
                );
                this.renderRiskStudents(riskData.data?.risk_students || []);
                this.renderCommonIssues(commonData.data || {});
            } catch (error) {
                console.error('加载教师端分析洞察失败:', error);
                if (learningBody) learningBody.innerHTML = '<tr><td colspan="7">知识点疑难分析加载失败</td></tr>';
                if (riskBody) riskBody.innerHTML = '<tr><td colspan="6">风险预警加载失败</td></tr>';
                if (commonPanel) commonPanel.innerHTML = '<p>共性问题加载失败</p>';
            }
        }

        renderLearningReport(items) {
            const body = document.getElementById('learningReportTableBody');
            if (!body) return;

            if (!items.length) {
                body.innerHTML = '<tr><td colspan="7">暂无知识点疑难数据</td></tr>';
                return;
            }

            body.innerHTML = items.map(item => `
                <tr>
                    <td>${this.escapeHtml(item.knowledge_name)}</td>
                    <td>${item.difficulty_index ?? '-'}</td>
                    <td>${this.escapeHtml(item.difficulty_level || item.mastery_level || '-')}</td>
                    <td>${item.question_count ?? 0}</td>
                    <td>${item.attempt_count ?? 0}</td>
                    <td>${item.mistake_count ?? 0}</td>
                    <td>${item.incorrect_rate == null ? '-' : `${item.incorrect_rate}%`}</td>
                </tr>
            `).join('');
        }

        renderRiskStudents(items) {
            const body = document.getElementById('riskStudentsTableBody');
            if (!body) return;

            if (!items.length) {
                body.innerHTML = '<tr><td colspan="6">暂无高风险学生</td></tr>';
                return;
            }

            body.innerHTML = items.map(item => `
                <tr>
                    <td>${this.escapeHtml(item.student_name)} (${this.escapeHtml(item.student_no)})</td>
                    <td>${item.risk_score}</td>
                    <td>${this.escapeHtml(item.risk_level)}</td>
                    <td>${this.escapeHtml(item.last_login_time || '-')}</td>
                    <td>${item.avg_code_grade == null ? '-' : item.avg_code_grade}</td>
                    <td>${(item.reasons || []).map(reason => this.escapeHtml(reason)).join('；')}</td>
                </tr>
            `).join('');
        }

        renderCommonIssues(data) {
            const panel = document.getElementById('commonIssuesPanel');
            if (!panel) return;

            const knowledgeItems = data.frequent_knowledge_questions || [];
            const mistakeItems = data.frequent_practice_mistakes || [];
            const codeErrorItems = data.frequent_code_errors || [];

            panel.innerHTML = `
                <div class="common-issues-grid">
                    <div>
                        <h4>高频知识点提问</h4>
                        ${this.renderIssueList(knowledgeItems, item => `${item.knowledge_name}：${item.question_count}次`)}
                    </div>
                    <div>
                        <h4>练习高频错误</h4>
                        ${this.renderIssueList(mistakeItems, item => `${item.knowledge_name}：${item.mistake_detail}（${item.mistake_count}次）`)}
                    </div>
                    <div>
                        <h4>代码共性错误</h4>
                        ${this.renderIssueList(codeErrorItems, item => `${item.code_error}（${item.error_count}次）`)}
                    </div>
                </div>
            `;
        }

        renderIssueList(items, formatter) {
            if (!items.length) return '<p>暂无数据</p>';
            return `<ul>${items.map(item => `<li>${this.escapeHtml(formatter(item))}</li>`).join('')}</ul>`;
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

        getTimeRange() {
            const timeRangeSelect = document.getElementById('timeRangeSelect');
            let days = 7; // 默认7天

            if (timeRangeSelect) {
                const selectedValue = timeRangeSelect.value;
                if (selectedValue.includes('7')) {
                    days = 7;
                } else if (selectedValue.includes('30')) {
                    days = 30;
                } else if (selectedValue.includes('90')) {
                    days = 90;
                }
            }

            const endDate = new Date();
            const startDate = new Date();
            startDate.setDate(endDate.getDate() - days + 1);

            // 格式化为 YYYY-MM-DD HH:MM:SS
            const formatDate = (date) => {
                return date.getFullYear() + '-' +
                    String(date.getMonth() + 1).padStart(2, '0') + '-' +
                    String(date.getDate()).padStart(2, '0') + ' 00:00:00';
            };

            const endTime = endDate.getFullYear() + '-' +
                String(endDate.getMonth() + 1).padStart(2, '0') + '-' +
                String(endDate.getDate()).padStart(2, '0') + ' 23:59:59';

            return {
                startTime: formatDate(startDate),
                endTime: endTime,
                days: days
            };
        }

        /**
         * 统一活跃度计算方法（改进版 - 结合登录次数和真实提问次数）
         * @param {Array} loginStats - 登录统计数据
         * @param {Array} students - 学生列表
         * @returns {number} 活跃度分数 (0-100)
         */
        async calculateClassEngagement(loginStats, students = []) {
            try {
                // 简化版本：基于登录天数和真实提问次数计算班级活跃度
                let loginDays = 0;
                let totalLogins = 0;
                let totalQuestions = 0;

                if (loginStats && loginStats.length > 0) {
                    // 计算总登录次数
                    totalLogins = loginStats.reduce((sum, stat) => sum + (stat.login_count || 0), 0);

                    // 计算登录天数
                    loginDays = loginStats.length;
                }

                // 如果有学生列表，获取真实提问次数
                if (students && students.length > 0) {
                    // 并行获取所有学生的提问历史
                    const questionPromises = students.map(async student => {
                        try {
                            const response = await fetch(`/api/interaction/show-history?student_no=${encodeURIComponent(student.student_no)}&duration=30`, {
                                method: 'GET'
                            });

                            if (response.ok) {
                                const data = await response.json();
                                if (data.status === "success" && Array.isArray(data.data.history_data)) {
                                    // 计算该学生的总提问次数
                                    return data.data.history_data.reduce((sum, item) => sum + (item.question_count || 0), 0);
                                }
                            }
                            return 0;
                        } catch (error) {
                            console.error(`获取学生 ${student.student_no} 提问历史失败:`, error);
                            return 0;
                        }
                    });

                    // 等待所有请求完成并计算总提问次数
                    const questionCounts = await Promise.all(questionPromises);
                    totalQuestions = questionCounts.reduce((sum, count) => sum + count, 0);
                }

                // 改进的活跃度计算 - 结合登录天数、总登录次数和提问次数
                const loginDayScore = Math.min(100, loginDays * 2); // 每天登录增加2分
                const totalLoginScore = Math.min(100, totalLogins); // 总登录次数直接作为分数
                const questionScore = Math.min(100, totalQuestions * 1.5); // 提问次数作为活跃度的重要指标

                // 加权计算最终活跃度 (登录天数30% + 总登录次数20% + 提问次数50%)
                const activityScore = Math.round(
                    loginDayScore * 0.3 +
                    totalLoginScore * 0.2 +
                    questionScore * 0.5
                );

                // 确保活跃度在合理范围内
                const finalActivityScore = Math.max(0, Math.min(100, activityScore));

                return finalActivityScore;
            } catch (error) {
                console.error('计算班级活跃度失败:', error);
                return 0;
            }
        }

        updateDashboard(classDataResults) {
            // 计算总计
            const totalClasses = classDataResults.length;
            const totalStudents = classDataResults.reduce((sum, data) => sum + data.studentCount, 0);
            const totalQuestions = classDataResults.reduce((sum, data) => sum + data.questionCount, 0);
            const avgEngagement = totalClasses > 0 ?
                Math.round(classDataResults.reduce((sum, data) => sum + data.avgEngagement, 0) / totalClasses) : 0;

            // 更新KPI卡片
            document.getElementById('totalClassesKpi').textContent = totalClasses;
            document.getElementById('totalStudentsKpi').textContent = totalStudents;
            document.getElementById('totalQuestionsKpi').textContent = totalQuestions;
            document.getElementById('avgEngagementKpi').textContent = avgEngagement + '%';
        }

        async updateCharts(classDataResults, compareClassResult = null) {
            if (!this.chartsInitialized) {
                console.warn('图表未初始化完成');
                return;
            }

            // 更新班级活跃度趋势图
            this.updateActivityChart(classDataResults, compareClassResult);

            // 更新班级知识点疑难分布图
            this.updateKnowledgeChart(classDataResults, compareClassResult);

            // 更新班级问题类型分布图
            this.updateQuestionTypeChart(classDataResults, compareClassResult);

            // 更新学生活跃度分布图表
            await this.updateStudentEngagementChart(classDataResults, compareClassResult);
        }

        updateActivityChart(classDataResults, compareClassResult = null) {
            if (!this.activityChart) return;

            // 准备图表数据
            const labels = ['周一', '周二', '周三', '周四', '周五', '周六', '周日'];
            const datasets = [];

            // 为主选班级创建数据集
            classDataResults.forEach((data, index) => {
                const colors = [
                    'rgb(75, 192, 192)',   // 青色
                    'rgb(255, 99, 132)',   // 红色
                    'rgb(54, 162, 235)',   // 蓝色
                    'rgb(255, 205, 86)',   // 黄色
                    'rgb(153, 102, 255)'   // 紫色
                ];

                const color = colors[index % colors.length];

                // 将登录统计数据映射到一周的每一天
                const dataPoints = labels.map(label => {
                    const stat = data.loginStats.find(s => s.weekday === label);
                    return stat ? stat.login_count : 0;
                });

                datasets.push({
                    label: data.className,
                    data: dataPoints,
                    borderColor: color,
                    backgroundColor: color.replace(')', ', 0.1)').replace('rgb', 'rgba'),
                    tension: 0.1
                });
            });

            // 为对比班级创建特殊样式的数据集（如果存在）
            if (compareClassResult) {
                const dataPoints = labels.map(label => {
                    const stat = compareClassResult.loginStats.find(s => s.weekday === label);
                    return stat ? stat.login_count : 0;
                });

                datasets.push({
                    label: `${compareClassResult.className} (对比)`,
                    data: dataPoints,
                    borderColor: 'rgb(255, 99, 132)', // 红色边框
                    backgroundColor: 'rgba(255, 99, 132, 0.1)',
                    borderWidth: 3, // 更粗的线条用于突出显示
                    borderDash: [5, 5], // 虚线样式
                    tension: 0.1
                });
            }

            // 更新图表
            this.activityChart.data.labels = [...labels]; // 创建新数组避免引用问题
            this.activityChart.data.datasets = datasets;
            this.activityChart.update('none');
        }

        updateKnowledgeChart(classDataResults, compareClassResult = null) {
            if (!this.knowledgeChart) return;

            // 合并所有班级的知识点数据，取前10个最常被提问的疑难知识点
            const allKnowledge = {};
            [...classDataResults, ...(compareClassResult ? [compareClassResult] : [])].forEach(data => {
                data.knowledgeSummary.forEach(item => {
                    const knowledgeName = item.knowledge_name;
                    const count = item.total_question_count || 0;
                    if (allKnowledge[knowledgeName]) {
                        allKnowledge[knowledgeName] += count;
                    } else {
                        allKnowledge[knowledgeName] = count;
                    }
                });
            });

            // 排序并取前10个
            const sortedKnowledge = Object.entries(allKnowledge)
                .sort(([, a], [, b]) => b - a)
                .slice(0, 10);

            const labels = sortedKnowledge.map(([name]) => name);
            const datasets = [];

            // 为每个班级创建数据集
            [...classDataResults, ...(compareClassResult ? [compareClassResult] : [])].forEach((data, index) => {
                const colors = [
                    'rgba(75, 192, 192, 0.6)',
                    'rgba(255, 99, 132, 0.6)',
                    'rgba(54, 162, 235, 0.6)',
                    'rgba(255, 205, 86, 0.6)',
                    'rgba(153, 102, 255, 0.6)'
                ];

                const color = colors[index % colors.length];

                const dataPoints = labels.map(label => {
                    const item = data.knowledgeSummary.find(k => k.knowledge_name === label);
                    return item ? item.total_question_count : 0;
                });

                datasets.push({
                    label: `${data.className}${data.isCompareClass ? ' (对比)' : ''} 提问次数`,
                    data: dataPoints,
                    backgroundColor: color
                });
            });

            // 更新图表
            this.knowledgeChart.data.labels = [...labels]; // 创建新数组避免引用问题
            this.knowledgeChart.data.datasets = datasets;
            this.knowledgeChart.update('none');
        }

        updateQuestionTypeChart(classDataResults, compareClassResult = null) {
            if (!this.questionTypeChart) return;

            // 合并所有班级的问题类型数据
            const questionTypes = {};
            [...classDataResults, ...(compareClassResult ? [compareClassResult] : [])].forEach(data => {
                data.knowledgeSummary.forEach(item => {
                    const typeName = item.knowledge_name;
                    const count = item.total_question_count || 0;
                    if (questionTypes[typeName]) {
                        questionTypes[typeName] += count;
                    } else {
                        questionTypes[typeName] = count;
                    }
                });
            });

            // 排序并取前5个
            const sortedTypes = Object.entries(questionTypes)
                .sort(([, a], [, b]) => b - a)
                .slice(0, 5);

            const labels = sortedTypes.map(([name]) => name);
            const data = sortedTypes.map(([, count]) => count);

            // 如果不足5个，填充其他
            while (labels.length < 5) {
                labels.push(`知识点${labels.length + 1}`);
                data.push(0);
            }

            // 更新图表
            this.questionTypeChart.data.labels = [...labels]; // 创建新数组避免引用问题
            this.questionTypeChart.data.datasets[0].data = [...data]; // 创建新数组避免引用问题
            this.questionTypeChart.update('none');
        }

        /**
         * 更新学生活跃度分布图（改进版 - 结合登录天数和真实提问次数）
         * @param {Array} classDataResults - 班级数据结果
         * @param {Object} compareClassResult - 对比班级数据
         */
        async updateStudentEngagementChart(classDataResults, compareClassResult = null) {
            if (!this.studentEngagementChart) return;

            // 初始化活跃度等级分布
            const distribution = {
                '非常活跃': 0,    // >= 80分
                '活跃': 0,        // 60-79分
                '一般': 0,        // 40-59分
                '不活跃': 0,      // 20-39分
                '非常不活跃': 0   // < 20分
            };

            // 合并主选班级和对比班级数据
            const allClassResults = [...classDataResults, ...(compareClassResult ? [compareClassResult] : [])];

            // 为每个班级计算学生活跃度分布（改进版本）
            for (const data of allClassResults) {
                try {
                    // 获取班级学生列表
                    const students = await TeacherCache.fetchClassStudents(data.className, this.apiBaseUrl);

                    // 为每个学生计算基于登录天数和真实提问次数的活跃度
                    for (const student of students) {
                        try {
                            // 获取学生的真实提问次数数据
                            let questionCount = 0;
                            try {
                                const interactionApiUrl = '/api/interaction';
                                const response = await fetch(`${interactionApiUrl}/show-history?student_no=${encodeURIComponent(student.student_no)}&duration=30`, {
                                    method: 'GET',
                                });

                                if (response.ok) {
                                    const responseData = await response.json();

                                    if (responseData.status === 'success' && responseData.data.history_data) {
                                        // 计算总提问次数
                                        questionCount = responseData.data.history_data.reduce((sum, item) => sum + (item.question_count || 0), 0);
                                    }
                                }
                            } catch (error) {
                                console.error(`获取学生 ${student.student_no} 提问历史失败:`, error);
                            }

                            // 基于提问次数计算活跃度分数
                            const questionScore = Math.min(100, questionCount * 2); // 提问权重

                            // 结合登录天数计算综合活跃度（保留原有的登录天数逻辑）
                            let loginDays = 0;
                            if (student.join_time) {
                                const joinDate = new Date(student.join_time);
                                const today = new Date();
                                const daysSinceJoin = Math.max(1, Math.floor((today - joinDate) / (1000 * 60 * 60 * 24)));
                                loginDays = Math.min(daysSinceJoin, Math.floor(daysSinceJoin * 0.7) );
                            } else {
                                loginDays = 5;
                            }

                            // 登录天数权重
                            const loginScore = Math.min(100, loginDays * 5);

                            // 综合活跃度分数（提问次数占70%，登录天数占30%）
                            const activityScore = Math.max(0, Math.min(100, questionScore * 0.7 + loginScore * 0.3));

                            // 添加调试信息：打印各个学生的活跃度
                            console.log(`学生 ${student.student_no} (${student.student_name}) 的活跃度详情:`);
                            console.log(`  提问次数: ${questionCount}`);
                            console.log(`  提问得分: ${questionScore}`);
                            console.log(`  登录天数: ${loginDays}`);
                            console.log(`  登录得分: ${loginScore}`);
                            console.log(`  综合活跃度分数: ${activityScore}`);

                            // 根据活跃度分数统计分布
                            if (activityScore >= 80) {
                                distribution['非常活跃']++;
                            } else if (activityScore >= 60) {
                                distribution['活跃']++;
                            } else if (activityScore >= 40) {
                                distribution['一般']++;
                            } else if (activityScore >= 20) {
                                distribution['不活跃']++;
                            } else {
                                distribution['非常不活跃']++;
                            }
                        } catch (error) {
                            console.error('计算学生活跃度失败:', error);
                            // 默认归类为非常不活跃
                            distribution['非常不活跃']++;
                        }
                    }
                } catch (error) {
                    console.error(`获取班级 ${data.className} 学生数据失败:`, error);
                    // 即使某个班级失败，也继续处理其他班级
                    continue;
                }
            }

            // 转换为图表所需的数据格式
            const chartData = [
                distribution['非常活跃'],
                distribution['活跃'],
                distribution['一般'],
                distribution['不活跃'],
                distribution['非常不活跃']
            ];

            // 更新图表
            this.studentEngagementChart.data.datasets[0].data = chartData;
            this.studentEngagementChart.update('none');
        }

        updateTable(classDataResults) {
            const tableBody = document.getElementById('classDataTableBody');
            if (!tableBody) return;

            // 清空表格
            tableBody.innerHTML = '';

            // 填充数据
            classDataResults.forEach(data => {
                // 找出高频和低频疑难知识点
                const sortedKnowledge = [...data.knowledgeSummary]
                    .sort((a, b) => (b.total_question_count || 0) - (a.total_question_count || 0));

                const highestKnowledge = sortedKnowledge[0]?.knowledge_name || '无';
                const lowestKnowledge = sortedKnowledge[sortedKnowledge.length - 1]?.knowledge_name || '无';

                const row = document.createElement('tr');
                row.innerHTML = `
                    <td>${data.className}</td>
                    <td>${data.studentCount}</td>
                    <td>${data.questionCount}</td>
                    <td>${data.avgEngagement}%</td>
                    <td>${highestKnowledge}</td>
                    <td>${lowestKnowledge}</td>
                `;
                tableBody.appendChild(row);
            });
        }

        clearAllData() {
            // 清空KPI
            document.getElementById('totalClassesKpi').textContent = '0';
            document.getElementById('totalStudentsKpi').textContent = '0';
            document.getElementById('totalQuestionsKpi').textContent = '0';
            document.getElementById('avgEngagementKpi').textContent = '0%';

            // 清空表格
            const tableBody = document.getElementById('classDataTableBody');
            if (tableBody) {
                tableBody.innerHTML = '';
            }

            // 清空图表
            if (this.activityChart) {
                this.activityChart.data.datasets = [];
                this.activityChart.update('none');
            }
            if (this.knowledgeChart) {
                this.knowledgeChart.data.labels = [];
                this.knowledgeChart.data.datasets = [];
                this.knowledgeChart.update('none');
            }
            if (this.questionTypeChart) {
                this.questionTypeChart.data.labels = [];
                this.questionTypeChart.data.datasets[0].data = [];
                this.questionTypeChart.update('none');
            }
            if (this.studentEngagementChart) {
                this.studentEngagementChart.data.datasets[0].data = [0, 0, 0, 0, 0];
                this.studentEngagementChart.update('none');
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
                TeacherCache.clearClassAnalyticsCache();
                console.log('缓存已清除，将从API获取最新数据');
            } catch (error) {
                console.error('页面加载时刷新缓存失败:', error);
            }
        }

        async refreshData() {
            try {
                console.log('刷新班级分析数据...');
                TeacherCache.clearClassAnalyticsCache();

                // 重新加载班级列表
                await this.loadClassList();

                // 重新加载选中班级的数据
                await this.loadDataForSelectedClasses();

                console.log('班级分析数据刷新成功');
                this.showSuccessMessage('数据刷新成功');

            } catch (error) {
                console.error('刷新班级分析数据失败:', error);
                this.showErrorMessage('数据刷新失败，请检查网络连接');
            }
        }

        setupAutoRefresh() {
            // 每30分钟自动刷新数据
            setInterval(() => {
                console.log('自动刷新班级分析数据...');
                this.refreshData();
            }, 30 * 60 * 1000);
        }

        showSuccessMessage(message) {
            this.showMessage(message, 'success');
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
                    .message.warning {
                        background-color: #ffc107;
                        color: #212529;
                    }
                    .message.error {
                        background-color: #dc3545;
                    }
                `;
                document.head.appendChild(style);
            }
        }
    }

    // 添加登出函数
    window.logout = function () {
        // 清除缓存
        TeacherCache.clearClassAnalyticsCache();

        // 清除session
        sessionStorage.clear();

        // 重定向到登录页
        window.location.href = '/logout';
    };

})();
