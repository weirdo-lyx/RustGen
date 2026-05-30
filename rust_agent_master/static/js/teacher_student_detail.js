/**
 * 学生详情页面JavaScript
 * 功能：展示学生学习进度、知识点提问统计等详细信息
 */

(function() {
    'use strict';

    // 页面加载完成后初始化
    document.addEventListener('DOMContentLoaded', () => {
        window.studentDetailApp = new StudentDetailApp();
    });

    class StudentDetailApp {
        constructor() {
            this.studentNo = this.getStudentNoFromUrl();
            this.studentData = null;
            this.learningProgress = [];

            this.currentTimeRange = '30';
            this.currentPracticeTimeRange = '30';
            this.currentEvaluationTimeRange = '30';
            this.practiceRecords = [];
            this.codeEvaluations = [];
            
            this.init();
        }
        /**
         * 从URL参数中获取学生学号
         */
        getStudentNoFromUrl() {
            const urlParams = new URLSearchParams(window.location.search);
            return urlParams.get('student_no') || '';
        }

        /**
         * 初始化页面
         */
        init() {
            console.log('初始化学生详情页面，学生学号:', this.studentNo);
            
            if (!this.studentNo) {
                this.showError('未找到学生信息');
                return;
            }

            this.bindEvents();
            this.loadAllData();
        }

        /**
         * 绑定事件监听器
         */
        bindEvents() {
            // 选项卡切换
            document.querySelectorAll('.tab-btn').forEach(btn => {
                btn.addEventListener('click', (e) => {
                    const tabName = e.target.dataset.tab;
                    this.switchTab(tabName);
                });
            });



            // 知识点统计时间筛选器事件
            document.getElementById('knowledgeTimeRange').addEventListener('change', (e) => {
                this.currentTimeRange = e.target.value;
                this.loadKnowledgeStats();
            });

            // 做题记录时间筛选器事件
            document.getElementById('practiceTimeRange').addEventListener('change', (e) => {
                this.currentPracticeTimeRange = e.target.value;
                this.loadPracticeRecords();
            });

            // 代码评估报告时间筛选器事件
            document.getElementById('evaluationTimeRange').addEventListener('change', (e) => {
                this.currentEvaluationTimeRange = e.target.value;
                // 代码评估报告不受时间筛选器影响，保持原有数据
                console.log('代码评估报告时间筛选器已更改，但数据不受时间范围影响');
            });

            // 查看学习报告按钮事件
            document.getElementById('viewStudyReportBtn').addEventListener('click', (e) => {
                e.preventDefault();
                this.viewStudyReport();
            });





            // 点击模态框外部关闭
            document.querySelectorAll('.modal').forEach(modal => {
                modal.addEventListener('click', (e) => {
                    if (e.target === modal) {
                        this.closeModal(modal.id);
                    }
                });
            });
        }

        /**
         * 切换选项卡（修改后的版本 - 不再重复加载数据）
         */
        switchTab(tabName) {
            // 更新按钮状态
            document.querySelectorAll('.tab-btn').forEach(btn => {
                btn.classList.remove('active');
            });
            document.querySelector(`[data-tab="${tabName}"]`).classList.add('active');

            // 更新内容显示
            document.querySelectorAll('.tab-content').forEach(content => {
                content.classList.remove('active');
            });
            document.getElementById(`${tabName}-tab`).classList.add('active');

            // 数据已在页面加载时获取，这里只负责显示对应标签页
            // 如果对应标签页内容为空，可以在这里添加重新加载逻辑
            console.log(`切换到${tabName}标签页`);
        }

        /**
         * 加载所有数据（新的刷新策略）
         */
        async loadAllData() {
            try {
                this.showLoading('正在加载学生数据...');
                
                // 首先加载学生基本信息
                await this.loadStudentData();
                
                // 学生信息加载完成后，并行加载所有其他数据
                if (this.studentData && this.studentData.student_no) {
                    // 并行加载所有数据，提高加载效率
                    const loadPromises = [
                        this.loadKnowledgeStats(),
                        this.loadPracticeRecords(),
                        this.loadCodeEvaluations()
                    ];
                    
                    // 等待所有数据加载完成
                    await Promise.all(loadPromises);
                    
                    console.log('所有数据加载完成');
                }
                
                this.hideLoading();
                
            } catch (error) {
                console.error('加载数据失败:', error);
                this.showError('加载数据失败');
                this.hideLoading();
            }
        }

        /**
         * 加载学生数据
         */
        async loadStudentData() {
            try {
                console.log('正在加载学生基本信息...');
                
                // 调用API获取学生基本信息
                const response = await fetch(`/api/tea-stu/student-info?student_no=${encodeURIComponent(this.studentNo)}`);
                const result = await response.json();
                
                if (result.status === 'success') {
                    this.studentData = {
                        student_no: this.studentNo,
                        student_name: result.data.student_name || '未知姓名',
                        class_name: result.data.class_name || '未加入班级',
                        join_time: result.data.join_time ? result.data.join_time.split('T')[0] : ''
                    };
                } else {
                    throw new Error(result.message || '获取学生信息失败');
                }

                this.renderStudentInfo();
                console.log('学生基本信息加载完成');
                
            } catch (error) {
                console.error('加载学生数据失败:', error);
                
                // 使用默认数据
                this.studentData = {
                    student_no: this.studentNo,
                    student_name: '未知姓名',
                    class_name: '未加入班级',
                    join_time: ''
                };
                this.renderStudentInfo();
                
                throw error; // 重新抛出错误，让上层函数处理
            }
        }

        /**
         * 渲染学生基本信息
         */
        renderStudentInfo() {
            if (!this.studentData) return;

            document.getElementById('studentName').textContent = this.studentData.student_name + ' - 学生详情';
            document.getElementById('studentNo').textContent = this.studentData.student_no;
            document.getElementById('studentNameDetail').textContent = this.studentData.student_name;
            document.getElementById('studentClass').textContent = this.studentData.class_name;
            document.getElementById('joinTime').textContent = this.formatDate(this.studentData.join_time);
        }

        /**
         * 查看学习报告
         */
        viewStudyReport() {
            if (!this.studentData || !this.studentData.student_no) {
                this.showError('学生信息未加载完成，请稍后重试');
                return;
            }

            // 跳转到学习报告页面，携带学生编号参数
            //window.location.href = `/study_report?student_no=${encodeURIComponent(this.studentData.student_no)}`;
            window.location.href = `/static/display_study_report.html?student_no=${encodeURIComponent(this.studentData.student_no)}`;



        }





        /**
         * 加载知识点提问统计
         */
        async loadKnowledgeStats() {
            try {
                const container = document.getElementById('knowledgeStatsList');
                container.innerHTML = '<div class="loading">正在加载知识点统计...</div>';
                
                // 检查学生数据是否可用
                if (!this.studentNo) {
                    throw new Error('学生信息未加载完成');
                }
                
                const durationParam = this.currentTimeRange === "all" ? 3650 : this.currentTimeRange;

                // 调用API获取知识点统计
                const response = await fetch(`/api/interaction/show-history?student_no=${this.studentNo}&duration=${durationParam}`);
                const result = await response.json();
                
                if (result.status === 'success' && result.data && result.data.history_data) {
                    // 将API数据转换为需要的格式
                    const knowledgeStats = result.data.history_data.map(item => ({
                        knowledge_name: item.knowledge_name,
                        knowledge_description: item.knowledge_description,
                        question_count: item.question_count,
                        last_question_time: new Date().toISOString() // 使用当前时间作为最后提问时间
                    }));
                    
                    this.renderKnowledgeStats(knowledgeStats);
                } else {
                    throw new Error(result.message || 'API返回数据格式错误');
                }
                
            } catch (error) {
                console.error('加载知识点统计失败:', error);
                this.showError('加载知识点统计失败');
                
                // 失败时显示空状态
                const container = document.getElementById('knowledgeStatsList');
                container.innerHTML = `
                    <div class="empty-state">
                        <i class="fas fa-question-circle"></i>
                        <h4>加载失败</h4>
                        <p>无法获取知识点提问统计</p>
                    </div>
                `;
            }
        }


        /**
         * 加载做题记录
         */
        async loadPracticeRecords() {
            try {
                const container = document.getElementById('practiceRecordsList');
                container.innerHTML = '<div class="loading">正在加载做题记录...</div>';

                // 检查学生数据是否可用
                if (!this.studentNo) {
                    throw new Error('学生信息未加载完成');
                }

                // 构建时间参数
                const durationParam = this.currentPracticeTimeRange === 'all' ? 3650 : this.currentPracticeTimeRange;
                
                // 调用API获取学生历史习题
                const response = await fetch(`/api/interaction/get-ask-questions?student_no=${this.studentNo}&duration=${durationParam}`);
                
                if (!response.ok) {
                    throw new Error(`HTTP错误! 状态: ${response.status}`);
                }
                
                const result = await response.json();
                
                if (result.status === 'success' && result.data && result.data.history_data) {
                    // 转换API数据格式为前端需要的格式
                    this.practiceRecords = result.data.history_data.map((item, index) => ({
                        id: `practice_${index + 1}`,
                        question: item.question,
                        student_code: item.code,
                        ai_answer: item.answer,
                        ai_analysis: item.explanation,
                        submit_time: new Date().toISOString() // API没有提供时间字段，使用当前时间
                    }));
                    
                    this.renderPracticeRecords(this.practiceRecords);
                } else {
                    throw new Error(result.message || '获取数据失败');
                }
                
            } catch (error) {
                console.error('加载做题记录失败:', error);
                this.showError('加载做题记录失败');
            }
        }



        /**
         * 渲染做题记录
         */
        renderPracticeRecords(records) {
            const container = document.getElementById('practiceRecordsList');

            if (records.length === 0) {
                container.innerHTML = `
                    <div class="empty-state">
                        <i class="fas fa-code"></i>
                        <h4>暂无做题记录</h4>
                        <p>该学生最近没有做题记录</p>
                    </div>
                `;
                return;
            }

            const html = records.map(record => `
                <div class="practice-record-item">
                    <div class="record-header">
                        <div class="question-info">
                            <div class="question-text">${record.question}</div>
                        </div>
                        <div class="submit-time">
                            <i class="fas fa-clock"></i> ${this.formatDateTime(record.submit_time)}
                        </div>
                    </div>

                    <div class="code-section">
                        <div class="code-header">
                            <h4><i class="fas fa-code"></i> 学生提交的代码</h4>
                        </div>
                        <div class="code-content">
                            <pre><code>${this.escapeHtml(record.student_code)}</code></pre>
                        </div>
                    </div>

                    <div class="ai-response-section">
                        <div class="ai-answer">
                            <h4><i class="fas fa-robot"></i> AI答案</h4>
                            <p>${record.ai_answer}</p>
                        </div>

                        <div class="ai-analysis">
                            <h4><i class="fas fa-lightbulb"></i> AI解析</h4>
                            <p>${record.ai_analysis}</p>
                        </div>
                    </div>
                </div>
            `).join('');

            container.innerHTML = html;
        }

        /**
         * HTML转义函数
         */
        escapeHtml(text) {
            const div = document.createElement('div');
            div.textContent = text;
            return div.innerHTML;
        }

        /**
         * 加载代码评估报告
         */
        async loadCodeEvaluations() {
            try {
                const container = document.getElementById('codeEvaluationList');
                container.innerHTML = '<div class="loading">正在加载代码评估报告...</div>';

                // 检查学生数据是否可用
                if (!this.studentNo || !this.studentData) {
                    throw new Error('学生信息未加载完成');
                }

                // 获取班级名称和学生编号
                const className = this.studentData.class_name;
                const studentNo = this.studentNo;

                if (!className || className === '未加入班级') {
                    throw new Error('学生未加入班级，无法获取代码评估报告');
                }

                // 调用API获取学生代码分析报告
                const response = await fetch(`/api/tea-stu/student-code-analysis?class_name=${encodeURIComponent(className)}&student_no=${encodeURIComponent(studentNo)}`);
                
                if (!response.ok) {
                    throw new Error(`HTTP错误! 状态: ${response.status}`);
                }
                
                const result = await response.json();
                
                if (result.status === 'success' && result.data && result.data.student_code_analysis) {
                    // 将API数据转换为需要的格式
                    const codeEvaluations = result.data.student_code_analysis.map(item => ({
                        evaluation_score: item.grade,
                        knowledge_mastery: item.knowledge_mastery,
                        code_errors: item.code_error,
                        ai_evaluation: item.evaluate_report,
                        ai_suggestion: item.advice,
                        update_time: item.update_time
                    }));
                    
                    this.codeEvaluations = codeEvaluations;
                    this.renderCodeEvaluations(this.codeEvaluations);
                } else {
                    throw new Error(result.message || 'API返回数据格式错误');
                }
                
            } catch (error) {
                console.error('加载代码评估报告失败:', error);
                this.showError('加载代码评估报告失败');
                
                // 失败时显示空状态
                const container = document.getElementById('codeEvaluationList');
                container.innerHTML = `
                    <div class="empty-state">
                        <i class="fas fa-chart-bar"></i>
                        <h4>加载失败</h4>
                        <p>${error.message || '无法获取代码评估报告'}</p>
                    </div>
                `;
            }
        }

        /**
         * 生成模拟代码评估报告数据
         */
        generateMockCodeEvaluations() {
            const evaluations = [
                {
                    id: 'eval_1',
                    evaluation_score: 85,
                    knowledge_mastery: '对基础语法掌握良好，能够正确使用变量、函数和控制结构',
                    code_errors: '代码逻辑基本正确，但存在少量格式不规范的问题',
                    ai_evaluation: '整体代码质量较好，结构清晰，逻辑正确',
                    ai_suggestion: '建议加强代码格式化规范，添加更多注释说明',
                    update_time: new Date(Date.now() - 2 * 24 * 60 * 60 * 1000).toISOString()
                },
                {
                    id: 'eval_2',
                    evaluation_score: 72,
                    knowledge_mastery: '对泛型概念理解不够深入，需要加强练习',
                    code_errors: '泛型约束使用不当，导致编译错误',
                    ai_evaluation: '代码实现思路正确，但泛型使用需要改进',
                    ai_suggestion: '建议多练习泛型相关的题目，理解trait约束的使用',
                    update_time: new Date(Date.now() - 5 * 24 * 60 * 60 * 1000).toISOString()
                },
                {
                    id: 'eval_3',
                    evaluation_score: 93,
                    knowledge_mastery: '对生命周期概念掌握优秀，能够正确处理复杂引用关系',
                    code_errors: '无明显错误',
                    ai_evaluation: '代码质量很高，生命周期注解使用恰当',
                    ai_suggestion: '继续保持，可以尝试更复杂的生命周期场景',
                    update_time: new Date(Date.now() - 7 * 24 * 60 * 60 * 1000).toISOString()
                }
            ];

            return evaluations.sort((a, b) => new Date(b.update_time) - new Date(a.update_time));
        }

        /**
         * 渲染代码评估报告
         */
        renderCodeEvaluations(evaluations) {
            const container = document.getElementById('codeEvaluationList');
            
            if (evaluations.length === 0) {
                container.innerHTML = `
                    <div class="empty-state">
                        <i class="fas fa-chart-bar"></i>
                        <h4>暂无代码评估报告</h4>
                        <p>该学生最近没有代码评估记录</p>
                    </div>
                `;
                return;
            }

            const html = evaluations.map(evaluation => {
                // 根据分数确定颜色类
                let scoreClass = 'score-good';
                if (evaluation.evaluation_score >= 90) {
                    scoreClass = 'score-excellent';
                } else if (evaluation.evaluation_score >= 80) {
                    scoreClass = 'score-good';
                } else if (evaluation.evaluation_score >= 60) {
                    scoreClass = 'score-average';
                } else {
                    scoreClass = 'score-poor';
                }

                return `
                <div class="code-evaluation-item">
                    <div class="evaluation-header">
                        <div class="score-section">
                            <div class="score-circle ${scoreClass}">
                                <span class="score-value">${evaluation.evaluation_score}</span>
                                <span class="score-label">分</span>
                            </div>
                        </div>
                        <div class="update-info">
                            <div class="update-time">
                                <i class="fas fa-clock"></i> ${this.formatDateTime(evaluation.update_time)}
                            </div>
                        </div>
                    </div>
                    
                    <div class="evaluation-content">
                        <div class="evaluation-section">
                            <h4><i class="fas fa-brain"></i> 知识点掌握情况</h4>
                            <p>${evaluation.knowledge_mastery}</p>
                        </div>
                        
                        <div class="evaluation-section">
                            <h4><i class="fas fa-exclamation-triangle"></i> 代码错误</h4>
                            <p>${evaluation.code_errors}</p>
                        </div>
                        
                        <div class="evaluation-section">
                            <h4><i class="fas fa-robot"></i> AI评价</h4>
                            <p>${evaluation.ai_evaluation}</p>
                        </div>
                        
                        <div class="evaluation-section">
                            <h4><i class="fas fa-lightbulb"></i> AI建议</h4>
                            <p>${evaluation.ai_suggestion}</p>
                        </div>
                    </div>
                </div>
            `;
            }).join('');

            container.innerHTML = html;
        }

        /**
         * 渲染知识点统计
         */
        renderKnowledgeStats(stats) {
            const container = document.getElementById('knowledgeStatsList');
            
            if (stats.length === 0) {
                container.innerHTML = `
                    <div class="empty-state">
                        <i class="fas fa-question-circle"></i>
                        <h4>暂无知识点提问记录</h4>
                        <p>该学生最近没有提问相关知识点</p>
                    </div>
                `;
                return;
            }

            const html = stats.map(stat => `
                <div class="knowledge-stat-item">
                    <div class="knowledge-info">
                        <div class="knowledge-name">${stat.knowledge_name}</div>
                        <div class="knowledge-description">${stat.knowledge_description}</div>
                    </div>
                    <div class="knowledge-stats">
                        <div class="question-count">
                            <span class="count-label">提问次数:</span>
                            <span class="count-value">${stat.question_count}</span>
                        </div>
                        <div class="last-question">
                            <span class="time-label">最后提问:</span>
                            <span class="time-value">${this.formatDateTime(stat.last_question_time)}</span>
                        </div>
                    </div>
                </div>
            `).join('');

            container.innerHTML = html;
        }



        /**
         * 工具函数：格式化日期
         */
        formatDate(dateString) {
            const date = new Date(dateString);
            return date.toLocaleDateString('zh-CN', {
                year: 'numeric',
                month: 'long',
                day: 'numeric'
            });
        }

        /**
         * 工具函数：格式化日期时间
         */
        formatDateTime(dateString) {
            const date = new Date(dateString);
            return date.toLocaleString('zh-CN', {
                year: 'numeric',
                month: '2-digit',
                day: '2-digit',
                hour: '2-digit',
                minute: '2-digit'
            });
        }

        /**
         * 显示加载状态
         */
        showLoading(message) {
            const container = document.createElement('div');
            container.className = 'loading-overlay';
            container.innerHTML = `
                <div class="loading-content">
                    <div class="loading-spinner"></div>
                    <p>${message}</p>
                </div>
            `;
            document.body.appendChild(container);
        }

        /**
         * 隐藏加载状态
         */
        hideLoading() {
            const loading = document.querySelector('.loading-overlay');
            if (loading) {
                loading.remove();
            }
        }

        /**
         * 显示错误信息
         */
        showError(message) {
            alert('错误: ' + message);
        }

        /**
         * 打开模态框
         */
        openModal(modalId) {
            document.getElementById(modalId).style.display = 'block';
        }

        /**
         * 关闭模态框
         */
        closeModal(modalId) {
            document.getElementById(modalId).style.display = 'none';
        }
    }



})();