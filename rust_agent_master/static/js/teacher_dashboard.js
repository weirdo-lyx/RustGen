
(function monitorActivityList() {
    const list = document.getElementById('recentActivityList');
    if (!list) return;

    // 每秒检查一次
    setInterval(() => {
        const count = list.children.length;
        const height = list.offsetHeight;

        // 当数量 > 10 时触发警告（正常应 ≤ 10）
        if (count > 10) {
            console.warn(`【严重】活动列表溢出! 数量:${count}, 高度:${height}px`,
                {
                    timestamp: Date.now(),
                    stack: new Error().stack
                }
            );

            // 自动修复：强制清空（仅用于诊断）
            list.innerHTML = '';
            console.log("【自动修复】已强制清空溢出列表");
        }
    }, 1000);
})();
// 页面加载完成后初始化
document.addEventListener('DOMContentLoaded', () => {
    window.teacherDashboardApp = new teacherDashboardApp();
});
class TeacherCache {
    static TEACHER_DATA_KEY = 'teacher_full_data';
    static CHART_DATA_KEY = 'teacher_chart_data';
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
     * 获取缓存的教师数据
     * @returns {Object|null} 教师数据对象或null
     */
    static getCachedTeacherData() {
        if (!this.isStorageSupported()) return null;

        const cachedData = localStorage.getItem(this.TEACHER_DATA_KEY);
        if (!cachedData) return null;

        try {
            const parsedData = JSON.parse(cachedData);
            // 检查缓存是否过期
            const cacheAge = Date.now() - new Date(parsedData.timestamp).getTime();
            if (cacheAge > this.CACHE_EXPIRATION) {
                this.clearCache();
                return null;
            }
            return parsedData.data;
        } catch (e) {
            console.error('解析教师缓存数据失败:', e);
            this.clearCache();
            return null;
        }
    }

    /**
     * 设置教师数据到缓存
     * @param {Object} teacherData - 教师数据对象
     */
    static setTeacherData(teacherData) {
        if (!this.isStorageSupported()) return;

        const dataToCache = {
            data: teacherData,
            timestamp: new Date().toISOString()
        };

        try {
            localStorage.setItem(this.TEACHER_DATA_KEY, JSON.stringify(dataToCache));
            console.log('教师数据已缓存');
        } catch (e) {
            console.error('缓存教师数据失败:', e);
            // 尝试清理旧数据后重试
            try {
                localStorage.clear();
                localStorage.setItem(this.TEACHER_DATA_KEY, JSON.stringify(dataToCache));
                console.log('清理存储后，教师数据已缓存');
            } catch (clearErr) {
                console.error('无法缓存教师数据，存储空间可能已满');
            }
        }
    }

    /**
     * 清除教师数据缓存
     */
    static clearCache() {
        if (!this.isStorageSupported()) return;
        localStorage.removeItem(this.TEACHER_DATA_KEY);
        localStorage.removeItem(this.CHART_DATA_KEY);
        console.log('教师数据缓存已清除');
    }

    /**
     * 获取缓存的图表数据
     * @returns {Object|null} 图表数据对象或null
     */
    static getCachedChartData() {
        if (!this.isStorageSupported()) return null;

        const cachedData = localStorage.getItem(this.CHART_DATA_KEY);
        if (!cachedData) return null;

        try {
            const parsedData = JSON.parse(cachedData);
            // 检查缓存是否过期
            const cacheAge = Date.now() - new Date(parsedData.timestamp).getTime();
            if (cacheAge > this.CACHE_EXPIRATION) {
                localStorage.removeItem(this.CHART_DATA_KEY);
                return null;
            }
            return parsedData.data;
        } catch (e) {
            console.error('解析图表缓存数据失败:', e);
            localStorage.removeItem(this.CHART_DATA_KEY);
            return null;
        }
    }

    /**
     * 设置图表数据到缓存
     * @param {Object} chartData - 图表数据对象
     */
    static setChartData(chartData) {
        if (!this.isStorageSupported()) return;

        const dataToCache = {
            data: chartData,
            timestamp: new Date().toISOString()
        };

        try {
            localStorage.setItem(this.CHART_DATA_KEY, JSON.stringify(dataToCache));
            console.log('图表数据已缓存');
        } catch (e) {
            console.error('缓存图表数据失败:', e);
        }
    }

    /**
     * 从API获取教师班级数据
     * @param {string} teacherNo - 教师手机号
     * @param {string} apiBaseUrl - API基础URL
     * @returns {Promise<Object>} 包含班级数据和其他统计信息的对象
     */
    static async fetchTeacherClasses(teacherNo, apiBaseUrl = '/api/tea-stu') {
        try {
            // 获取班级列表
            const classResponse = await fetch(`${apiBaseUrl}/my-classes?teacher_no=${encodeURIComponent(teacherNo)}`);
            if (!classResponse.ok) {
                throw new Error(`获取班级列表失败: ${classResponse.status}`);
            }

            const classData = await classResponse.json();
            if (classData.status !== 'success') {
                throw new Error(classData.message || '获取班级列表失败');
            }

            try {
                const summaryResponse = await fetch(`${apiBaseUrl}/teacher-dashboard-summary?teacher_no=${encodeURIComponent(teacherNo)}`);
                if (summaryResponse.ok) {
                    const summaryData = await summaryResponse.json();
                    if (summaryData.status === 'success' && summaryData.data) {
                        return {
                            classes: classData.data.class_list,
                            totalStudents: summaryData.data.total_students || 0,
                            totalQuestions: summaryData.data.total_questions || 0,
                            activeStudents: summaryData.data.active_students || 0,
                            pendingIssues: summaryData.data.high_risk_students || 0
                        };
                    }
                }
            } catch (summaryError) {
                console.warn('教师端总览接口不可用，降级使用旧统计逻辑:', summaryError);
            }

            // 计算总学生数
            let totalStudents = 0;
            const studentRequests = classData.data.class_list.map(cls =>
                fetch(`${apiBaseUrl}/class-students?class_name=${encodeURIComponent(cls.class_name)}`)
                    .then(res => {
                        if (!res.ok) {
                            console.error(`获取班级 ${cls.class_name} 学生列表失败:`, res.status);
                            return { status: 'error' };
                        }
                        return res.json();
                    })
                    .then(data => {
                        if (data.status === 'success' && data.data.student_list) {
                            totalStudents += data.data.student_list.length;
                        }
                    })
            );

            // 获取知识点统计
            const knowledgeRequests = classData.data.class_list.map(cls =>
                fetch(`${apiBaseUrl}/class-knowledge-summary?class_name=${encodeURIComponent(cls.class_name)}`)
                    .then(res => {
                        if (!res.ok) {
                            console.error(`获取班级 ${cls.class_name} 知识点统计失败:`, res.status);
                            return { status: 'error' };
                        }
                        return res.json();
                    })
                    .then(data => {
                        if (data.status === 'success' && data.data.knowledge_summary) {
                            return data.data.knowledge_summary.reduce((sum, item) => sum + item.total_question_count, 0);
                        }
                        return 0;
                    })
            );

            // 等待所有请求完成
            await Promise.all([...studentRequests, ...knowledgeRequests]);

            // 获取本周活跃学生数
            const today = new Date();
            const startOfWeek = new Date(today);
            startOfWeek.setDate(today.getDate() - today.getDay() + (today.getDay() === 0 ? -6 : 1)); // 周一
            const endOfWeek = new Date(startOfWeek);
            endOfWeek.setDate(startOfWeek.getDate() + 6); // 周日

            // 格式化为 YYYY-MM-DD HH:MM:SS 格式
            const startDateStr = startOfWeek.getFullYear() + '-' + 
                               String(startOfWeek.getMonth() + 1).padStart(2, '0') + '-' + 
                               String(startOfWeek.getDate()).padStart(2, '0') + ' 00:00:00';
            const endDateStr = endOfWeek.getFullYear() + '-' + 
                              String(endOfWeek.getMonth() + 1).padStart(2, '0') + '-' + 
                              String(endOfWeek.getDate()).padStart(2, '0') + ' 23:59:59';

            const loginStatsRequests = classData.data.class_list.map(cls =>
                fetch(`${apiBaseUrl}/class-login-stats?class_name=${encodeURIComponent(cls.class_name)}&start_time=${encodeURIComponent(startDateStr)}&end_time=${encodeURIComponent(endDateStr)}`)
                    .then(res => {
                        if (!res.ok) {
                            console.error(`获取班级 ${cls.class_name} 登录统计失败:`, res.status);
                            return { status: 'error' };
                        }
                        return res.json();
                    })
                    .then(data => {
                        if (data.status === 'success' && data.data && data.data.daily_login_stats) {
                            // 计算本周总活跃学生数（周一到周日的总和）
                            return data.data.daily_login_stats.reduce((sum, stat) => sum + stat.login_count, 0);
                        }
                        return 0;
                    })
            );

            const activeStudents = (await Promise.all(loginStatsRequests)).reduce((sum, count) => sum + count, 0);

            return {
                classes: classData.data.class_list,
                totalStudents: totalStudents,
                totalQuestions: (await Promise.all(knowledgeRequests)).reduce((sum, count) => sum + count, 0),
                activeStudents: activeStudents,
                pendingIssues: 0 // 可以根据实际业务逻辑添加
            };
        } catch (error) {
            console.error('获取教师班级数据失败:', error);
            throw error;
        }
    }
}

class teacherDashboardApp {
    constructor() {
        this.teacherNo = this.getTeacherNo(); // 获取教师手机号
        this.teacherName = document.getElementById('currentTeacherName')?.textContent || '';
        this.activityChart = null;
        this.questionTypeChart = null;
        this.chartsInitialized = false; // 添加图表初始化状态标志
        this.init();
    }

    /**
     * 从页面或cookie中获取教师手机号
     * @returns {string|null}
     */
    getTeacherNo() {
        // 尝试从cookie获取教师手机号
        const cookies = document.cookie.split(';');
        for (let i = 0; i < cookies.length; i++) {
            const cookie = cookies[i].trim();
            if (cookie.startsWith('teacher_no=')) {
                return cookie.substring('teacher_no='.length, cookie.length);
            }
        }

        // 如果cookie中没有，尝试从隐藏元素获取
        const teacherNoElement = document.getElementById('currentUserId');
        if (teacherNoElement) {
            return teacherNoElement.value;
        }

        // 如果都没有，尝试从sessionStorage获取
        const sessionTeacherNo = sessionStorage.getItem('teacher_no');
        if (sessionTeacherNo) {
            return sessionTeacherNo;
        }
    }

    init() {
        console.log('初始化教师仪表盘应用');

        // 绑定事件
        this.bindEvents();

        // 初始化图表
        this.initCharts();

        // 加载教师数据
        this.loadTeacherData();

        // 定期刷新数据
        this.setupAutoRefresh();
    }

    bindEvents() {
        // 检查是否已经存在刷新按钮，避免重复创建
        if (document.getElementById('refresh-btn')) {
            return; // 如果已经存在，直接返回
        }

        // 添加刷新按钮事件
        const refreshBtn = document.createElement('button');
        refreshBtn.id = 'refresh-btn'; // 添加唯一ID
        refreshBtn.className = 'action-btn refresh-btn';
        refreshBtn.innerHTML = '<i class="fas fa-sync-alt"></i> 刷新数据';
        refreshBtn.style.marginTop = '10px';

        const userStatusElement = document.querySelector('.user-status');
        if (userStatusElement) {
            userStatusElement.parentNode.insertBefore(refreshBtn, userStatusElement.nextSibling);
        }

        refreshBtn.addEventListener('click', () => {
            this.refreshTeacherData();
            refreshBtn.innerHTML = '<i class="fas fa-sync-alt"></i> 正在刷新...';
            refreshBtn.disabled = true;

            // 3秒后恢复按钮状态
            setTimeout(() => {
                refreshBtn.innerHTML = '<i class="fas fa-sync-alt"></i> 刷新数据';
                refreshBtn.disabled = false;
            }, 3000);
        });

        // // 添加手动刷新图表按钮（用于调试）
        // const refreshChartsBtn = document.createElement('button');
        // refreshChartsBtn.id = 'refresh-charts-btn';
        // refreshChartsBtn.className = 'action-btn refresh-btn';
        // refreshChartsBtn.innerHTML = '<i class="fas fa-chart-bar"></i> 刷新图表';
        // refreshChartsBtn.style.marginTop = '10px';
        // refreshChartsBtn.style.marginLeft = '10px';
        //
        // if (userStatusElement) {
        //     userStatusElement.parentNode.insertBefore(refreshChartsBtn, userStatusElement.nextSibling.nextSibling);
        // }
        //
        // refreshChartsBtn.addEventListener('click', async () => {
        //     console.log('手动刷新图表...');
        //     const teacherData = TeacherCache.getCachedTeacherData();
        //     if (teacherData) {
        //         await this.loadChartData(teacherData);
        //         this.showSuccessMessage('图表刷新成功');
        //     } else {
        //         this.showErrorMessage('没有缓存数据，请先刷新数据');
        //     }
        // });
    }

    initCharts() {
        // 销毁现有图表实例（如果存在）
        if (this.activityChart) {
            this.activityChart.destroy();
            this.activityChart = null;
        }
        if (this.questionTypeChart) {
            this.questionTypeChart.destroy();
            this.questionTypeChart = null;
        }

        // 直接初始化图表，确保DOM完全加载
        // 初始化活跃度趋势图
        const activityCanvas = document.getElementById('activityChart');
        if (activityCanvas) {
            const activityCtx = activityCanvas.getContext('2d');
            if (activityCtx) {
                this.activityChart = new Chart(activityCtx, {
                    type: 'line',
                    data: {
                        labels: ['周一', '周二', '周三', '周四', '周五', '周六', '周日'],
                        datasets: [{
                            label: '活跃学生数',
                            data: [0, 0, 0, 0, 0, 0, 0],
                            borderColor: '#4e73df',
                            backgroundColor: 'rgba(78, 115, 223, 0.05)',
                            tension: 0.3,
                            fill: true
                        }]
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

        // 初始化问题类型分布图
        const questionCanvas = document.getElementById('questionTypeChart');
        if (questionCanvas) {
            const questionCtx = questionCanvas.getContext('2d');
            if (questionCtx) {
                this.questionTypeChart = new Chart(questionCtx, {
                    type: 'doughnut',
                    data: {
                        labels: ['所有权', '生命周期', '错误处理', '并发编程', '其他'],
                        datasets: [{
                            data: [0, 0, 0, 0, 0],
                            backgroundColor: [
                                '#4e73df', '#1cc88a', '#36b9cc', '#f6c23e', '#858796'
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

        // 标记图表已初始化完成
        this.chartsInitialized = true;
        console.log('图表初始化完成');
    }

    async loadTeacherData() {
        if (!this.teacherNo) {
            console.error('无法获取教师手机号，无法加载教师数据');
            this.showErrorMessage('无法获取教师身份信息，请重新登录');
            return;
        }

        try {
            console.log('从API获取最新教师数据...');
            // 直接从API获取最新数据
            const classesData = await TeacherCache.fetchTeacherClasses(this.teacherNo);

            const teacherData = {
                phone: this.teacherNo,
                name: this.teacherName,
                classes: classesData.classes,
                totalStudents: classesData.totalStudents,
                totalQuestions: classesData.totalQuestions,
                activeStudents: classesData.activeStudents,
                pendingIssues: classesData.pendingIssues
            };

            // 缓存最新数据
            TeacherCache.setTeacherData(teacherData);

            // 更新UI
            this.updateDashboard(teacherData);

            // 加载最近活动
            this.loadRecentActivities(teacherData);

            // 加载图表数据
            console.log("【更新触发】来源:", new Error().stack.split('\n')[1].trim());
            this.loadChartData(teacherData);

            console.log('教师数据加载成功', teacherData);
        } catch (error) {
            console.error('从API加载教师数据失败:', error);

            // API获取失败时，尝试使用缓存数据
            const cachedData = TeacherCache.getCachedTeacherData();
            if (cachedData) {
                console.warn('API请求失败，使用缓存数据:', error);
                this.updateDashboard(cachedData);
                this.loadRecentActivities(cachedData);
                this.loadChartData(cachedData);
                this.showWarningMessage('数据可能不是最新的，请检查网络连接');
            } else {
                this.showErrorMessage('无法加载教师数据，请检查网络连接');
            }
        }
    }

    async refreshTeacherData() {
        try {
            console.log('刷新教师数据...');
            TeacherCache.clearCache();

            const classesData = await TeacherCache.fetchTeacherClasses(this.teacherNo);

            const teacherData = {
                phone: this.teacherNo,
                name: this.teacherName,
                classes: classesData.classes,
                totalStudents: classesData.totalStudents,
                totalQuestions: classesData.totalQuestions,
                activeStudents: classesData.activeStudents,
                pendingIssues: classesData.pendingIssues
            };

            // 重新缓存数据
            TeacherCache.setTeacherData(teacherData);

            // 更新UI
            this.updateDashboard(teacherData);

            // 加载最近活动
            this.loadRecentActivities(teacherData);

            // 加载图表数据
            console.log("【更新触发】来源:", new Error().stack.split('\n')[1].trim());
            this.loadChartData(teacherData);

            console.log('教师数据刷新成功', teacherData);
            this.showSuccessMessage('数据刷新成功');
        } catch (error) {
            console.error('刷新教师数据失败:', error);
            this.showErrorMessage('数据刷新失败，请检查网络连接');

            // 尝试使用旧缓存数据
            const oldData = TeacherCache.getCachedTeacherData();
            if (oldData) {
                this.updateDashboard(oldData);
            }
        }
    }

    updateDashboard(teacherData) {
        // 更新KPI卡片
        document.getElementById('totalStudents').textContent = teacherData.totalStudents || 0;
        document.getElementById('totalClasses').textContent = teacherData.classes?.length || 0;
        document.getElementById('totalQuestions').textContent = teacherData.totalQuestions || 0;
        document.getElementById('activeStudents').textContent = teacherData.activeStudents || 0;
        document.getElementById('pendingIssues').textContent = teacherData.pendingIssues || 0;
    }

    async loadRecentActivities(teacherData) {
        const activityList = document.getElementById('recentActivityList');
        if (!activityList || !teacherData.classes) return;

        activityList.innerHTML = '<div class="loading">加载最近活动...</div>';

        try {
            const activities = [];
            const today = new Date();
            const apiBaseUrl = '/api/tea-stu';

            // 为每个班级获取最近活动
            for (const cls of teacherData.classes) {
                // 获取班级学生
                const studentResponse = await fetch(`${apiBaseUrl}/class-students?class_name=${encodeURIComponent(cls.class_name)}`);
                const studentData = await studentResponse.json();

                if (studentData.status === 'success' && studentData.data.student_list) {
                    // 为每个学生获取最近提问
                    for (const student of studentData.data.student_list.slice(0, 2)) { // 只取前2个学生
                        const knowledgeResponse = await fetch(`${apiBaseUrl}/class-knowledge-summary?class_name=${encodeURIComponent(cls.class_name)}`);
                        const knowledgeData = await knowledgeResponse.json();

                        if (knowledgeData.status === 'success' && knowledgeData.data.knowledge_summary?.length > 0) {
                            const latestKnowledge = knowledgeData.data.knowledge_summary[0];
                            const randomTime = new Date(today);
                            randomTime.setHours(today.getHours() - Math.floor(Math.random() * 24));
                            randomTime.setMinutes(Math.floor(Math.random() * 60));

                            activities.push({
                                time: randomTime,
                                desc: `学生 ${student.student_name} (${cls.class_name}) 提问了 "${latestKnowledge.knowledge_name}"`
                            });
                        }
                    }
                }
            }

            // 按时间排序
            activities.sort((a, b) => b.time - a.time);

            // 显示最近5条活动
            activityList.innerHTML = '';
            for (const activity of activities.slice(0, 5)) {
                const item = document.createElement('div');
                item.className = 'activity-item';
                item.innerHTML = `
                    <span class="activity-time">${activity.time.toLocaleTimeString([], { hour: '2-digit', minute: '2-digit' })}</span>
                    <span class="activity-desc">${activity.desc}</span>
                `;
                activityList.appendChild(item);
            }

            // 如果没有活动，显示提示
            if (activities.length === 0) {
                activityList.innerHTML = '<div class="no-activity">暂无最近活动</div>';
            }
        } catch (error) {
            console.error('加载最近活动失败:', error);
            activityList.innerHTML = '<div class="error">加载活动失败，请刷新页面</div>';
        }

    }

    async loadChartData(teacherData) {
        if (!teacherData.classes) return;

        try {
            // 尝试从缓存获取图表数据
            let cachedChartData = TeacherCache.getCachedChartData();
            if (cachedChartData) {
                console.log('使用缓存的图表数据');
                await this.updateChartDisplay(cachedChartData);
                return;
            }

            console.log('缓存中没有图表数据，从API获取...');

            // 获取本周活跃度数据
            const today = new Date();
            const startOfWeek = new Date(today);
            startOfWeek.setDate(today.getDate() - today.getDay() + (today.getDay() === 0 ? -6 : 1)); // 周一
            const apiBaseUrl = '/api/tea-stu';

            const activityChartData = {
                labels: ['周一', '周二', '周三', '周四', '周五', '周六', '周日'],
                datasets: [{
                    label: '活跃学生数',
                    data: [0, 0, 0, 0, 0, 0, 0],
                    borderColor: '#4e73df',
                    backgroundColor: 'rgba(78, 115, 223, 0.05)',
                    tension: 0.3,
                    fill: true
                }]
            };

            // 获取每个班级的登录统计
            for (const cls of teacherData.classes) {
                const startDateStr = startOfWeek.getFullYear() + '-' + 
                                   String(startOfWeek.getMonth() + 1).padStart(2, '0') + '-' + 
                                   String(startOfWeek.getDate()).padStart(2, '0') + ' 00:00:00';
                const endDateStr = today.getFullYear() + '-' + 
                                  String(today.getMonth() + 1).padStart(2, '0') + '-' + 
                                  String(today.getDate()).padStart(2, '0') + ' 23:59:59';
                
                const response = await fetch(`${apiBaseUrl}/class-login-stats?class_name=${encodeURIComponent(cls.class_name)}&start_time=${encodeURIComponent(startDateStr)}&end_time=${encodeURIComponent(endDateStr)}`);
                const responseText = await response.clone().text();
                console.log(`[简单调试] 班级: ${cls.class_name} | 状态: ${response.status}`, {
                    rawResponse: responseText,
                    parsedData: JSON.parse(responseText)
                });
                const data = await response.json();

                if (data.status === 'success' && data.data.daily_login_stats) {
                    // 将统计结果映射到图表数据
                    for (let i = 0; i < 7; i++) {
                        const weekday = activityChartData.labels[i];
                        const stat = data.data.daily_login_stats.find(s => s.weekday === weekday);
                        if (stat) {
                            activityChartData.datasets[0].data[i] += stat.login_count;
                        }
                    }
                }
            }

            // 获取问题类型分布
            const knowledgeSummary = [];
            for (const cls of teacherData.classes) {
                const response = await fetch(`${apiBaseUrl}/class-knowledge-summary?class_name=${encodeURIComponent(cls.class_name)}`);
                const data = await response.json();


                if (data.status === 'success' && data.data.knowledge_summary) {
                    for (const item of data.data.knowledge_summary) {
                        const existing = knowledgeSummary.find(k => k.knowledge_name === item.knowledge_name);
                        if (existing) {
                            existing.total_question_count += item.total_question_count;
                        } else {
                            knowledgeSummary.push({ 
                                knowledge_name: item.knowledge_name,
                                total_question_count: item.total_question_count
                            });
                        }
                    }
                }
            }

            // 按问题数量排序并取前5个
            knowledgeSummary.sort((a, b) => b.total_question_count - a.total_question_count);
            const top5 = knowledgeSummary.slice(0, 5);

            // 准备图表数据
            const questionTypeData = {
                labels: top5.map(item => item.knowledge_name),
                data: top5.map(item => item.total_question_count)
            };

            // 如果不足5个，填充其他
            if (questionTypeData.labels.length < 5) {
                const otherCount = knowledgeSummary.slice(5).reduce((sum, item) => sum + (item.total_question_count || 0), 0);
                if (otherCount > 0) {
                    questionTypeData.labels.push('其他');
                    questionTypeData.data.push(otherCount);
                }
            }

            // 确保至少有5个数据点
            while (questionTypeData.labels.length < 5) {
                questionTypeData.labels.push(`类别${questionTypeData.labels.length + 1}`);
                questionTypeData.data.push(0);
            }

            // 组装完整的图表数据
            const chartData = {
                activity: activityChartData,
                questionType: questionTypeData
            };

            // 缓存图表数据
            TeacherCache.setChartData(chartData);

            // 更新图表显示
            await this.updateChartDisplay(chartData);

        } catch (error) {
            console.error('加载图表数据失败:', error);
        }
    }

    /**
     * 等待图表初始化完成
     * @param {number} timeout - 超时时间（毫秒）
     * @returns {Promise<boolean>} 是否初始化完成
     */
    async waitForChartsInitialized(timeout = 5000) {
        const startTime = Date.now();
        while (!this.chartsInitialized && (Date.now() - startTime) < timeout) {
            await new Promise(resolve => setTimeout(resolve, 100));
        }
        return this.chartsInitialized;
    }

    /**
     * 更新图表显示
     * @param {Object} chartData - 图表数据
     */
    async updateChartDisplay(chartData) {
        // 等待图表初始化完成
        if (!this.chartsInitialized) {
            console.log('等待图表初始化完成...');
            const initialized = await this.waitForChartsInitialized();
            if (!initialized) {
                console.error('图表初始化超时');
                return;
            }
        }

        // 更新活跃度图表
        if (this.activityChart && chartData.activity) {
            console.log('更新活跃度图表数据:', chartData.activity);
            // 直接更新数据而不是重新赋值，确保使用完全纯净的数组
            this.activityChart.data.labels = chartData.activity.labels.slice(); // 创建纯净的标签数组副本
            // 创建纯净的数据数组，只包含数字值，使用Array.from确保创建新数组
            const cleanData = Array.from(chartData.activity.datasets[0].data || [])
                .filter(item => typeof item === 'number' && !isNaN(item))
                .map(item => Number(item));
            this.activityChart.data.datasets[0].data = cleanData;
            this.activityChart.update('none'); // 使用'none'动画模式减少性能消耗
            console.log('活跃度图表更新完成，数据:', cleanData);
        } else {
            console.warn('活跃度图表实例不存在');
        }

        // 更新问题类型分布图表
        if (this.questionTypeChart && chartData.questionType) {
            console.log('更新问题类型分布图表数据:', chartData.questionType);
            // 直接更新数据而不是重新赋值，确保使用完全纯净的数组
            this.questionTypeChart.data.labels = chartData.questionType.labels.slice(); // 创建纯净的标签数组副本
            // 创建纯净的数据数组，只包含数字值，使用Array.from确保创建新数组
            const cleanData = Array.from(chartData.questionType.data || [])
                .filter(item => typeof item === 'number' && !isNaN(item))
                .map(item => Number(item));
            this.questionTypeChart.data.datasets[0].data = cleanData;
            this.questionTypeChart.update('none'); // 使用'none'动画模式减少性能消耗
            console.log('问题类型分布图表更新完成，数据:', cleanData);
        } else {
            console.warn('问题类型分布图表实例不存在');
        }
    }

    setupAutoRefresh() {
        // 每60分钟自动刷新数据，减少刷新频率避免图表问题
        setInterval(() => {
            console.log('自动刷新教师数据...');
            this.refreshTeacherData();
        }, 60 * 60 * 1000);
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
                container.removeChild(messageDiv);
            }, 500);
        }, 3000);

        // 添加CSS样式
        const style = document.createElement('style');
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

// 添加必要的辅助函数
function logout() {
    // 清除缓存
    TeacherCache.clearCache();

    // 清除session
    sessionStorage.clear();

    // 重定向到登录页
    window.location.href = '/logout';
}
