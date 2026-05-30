// 内容管理页面特有JS

document.addEventListener('DOMContentLoaded', function() {
    // 获取DOM元素
    const searchInput = document.getElementById('searchInput');
    const allKnowledgePointsBtn = document.getElementById('allKnowledgePointsBtn'); // 修改为按钮元素
    // 删除了 knowledgePointFilter 和 questionTypeFilter
    const addQuestionBtn = document.getElementById('addQuestionBtn');
    const questionsTableBody = document.getElementById('questionsTableBody');
    const questionModal = document.getElementById('questionModal');
    const modalTitle = document.getElementById('modalTitle');
    const questionForm = document.getElementById('questionForm');
    const closeButtons = document.querySelectorAll('.close, .cancel-btn');

    // 表单字段
    const questionId = document.getElementById('questionId');
    const knowledgePointId = document.getElementById('knowledgePointId');
    const questionType = document.getElementById('questionType');
    const questionContent = document.getElementById('questionContent');
    const questionAnswer = document.getElementById('questionAnswer');
    const questionAnalysis = document.getElementById('questionAnalysis');

    // 分页相关元素
    const paginationContainer = document.querySelector('.pagination');
    const prevButton = paginationContainer.querySelector('.fa-chevron-left').parentElement;
    const nextButton = paginationContainer.querySelector('.fa-chevron-right').parentElement;
    const pageInfo = paginationContainer.querySelector('span');

    // 知识点映射
    const knowledgePointMap = {
        '1': '所有权',
        '2': '生命周期',
        '3': '特征',
        '4': '并发',
        '5': '错误处理'
    };

    // 题型映射 - 修正为与后端返回的中文名称对应
    const questionTypeMap = {
        '选择题': '选择题',
        '阅读题': '阅读题',
        '填空题': '填空题',
        '简答题': '简答题',
        '编程题': '编程题'
    };

    // 分页状态
    let currentPage = 1;
    const perPage = 10;
    let totalPages = 1;
    let totalQuestions = 0;

    // 事件监听器
    searchInput.addEventListener('input', handleSearch);
    // 修改事件监听器，将原来绑定到下拉框的事件改为绑定到按钮
    allKnowledgePointsBtn.addEventListener('click', () => loadQuestions(1)); // 点击按钮时加载所有题目
    addQuestionBtn.addEventListener('click', showAddQuestionModal);

    // 分页按钮事件
    prevButton.addEventListener('click', () => {
        if (currentPage > 1) {
            loadQuestions(currentPage - 1);
        }
    });

    nextButton.addEventListener('click', () => {
        if (currentPage < totalPages) {
            loadQuestions(currentPage + 1);
        }
    });

    // 关闭模态框
    closeButtons.forEach(button => {
        button.addEventListener('click', closeModal);
    });

    // 表单提交
    questionForm.addEventListener('submit', handleFormSubmit);

    // 点击模态框外部关闭
    window.addEventListener('click', function(event) {
        if (event.target === questionModal) {
            closeModal();
        }
    });

    // 编辑和删除按钮事件委托
    questionsTableBody.addEventListener('click', function(event) {
        if (event.target.closest('.edit-btn')) {
            const id = event.target.closest('.edit-btn').dataset.id;
            showEditQuestionModal(id);
        } else if (event.target.closest('.delete-btn')) {
            const id = event.target.closest('.delete-btn').dataset.id;
            deleteQuestion(id);
        }
    });

    // 搜索处理
    function handleSearch() {
        const searchTerm = searchInput.value.trim().toLowerCase();
        console.log('搜索:', searchTerm);
        // TODO: 调用后端API进行搜索
        // filterQuestions();
    }

    // 筛选处理（已不再需要）
    // function handleFilter() {
    //     const knowledgePoint = knowledgePointFilter.value;
    //     const questionType = questionTypeFilter.value;
    //     console.log('筛选 - 知识点:', knowledgePoint, '题型:', questionType);
    //     // TODO: 调用后端API进行筛选
    //     // filterQuestions();
    // }

    // 显示添加题目模态框
    function showAddQuestionModal() {
        resetForm();
        modalTitle.textContent = '添加题目';
        questionModal.style.display = 'block';
    }

    // 显示编辑题目模态框
    function showEditQuestionModal(id) {
        // TODO: 调用后端API获取题目详情
        console.log('编辑题目ID:', id);

        // 模拟获取到的数据
        const mockData = {
            id: id,
            knowledge_point_id: '1',
            question_type: 'choice',
            question: `这是第${id}个题目的问题内容...`,
            answer: `这是第${id}个题目的答案...`,
            analysis: `这是第${id}个题目的解析...`
        };

        // 填充表单
        fillForm(mockData);
        modalTitle.textContent = '编辑题目';
        questionModal.style.display = 'block';
    }

    // 填充表单
    function fillForm(data) {
        questionId.value = data.id;
        knowledgePointId.value = data.knowledge_point_id;
        questionType.value = data.question_type;
        questionContent.value = data.question;
        questionAnswer.value = data.answer;
        questionAnalysis.value = data.analysis || '';
    }

    // 重置表单
    function resetForm() {
        questionForm.reset();
        questionId.value = '';
    }

    // 关闭模态框
    function closeModal() {
        questionModal.style.display = 'none';
        resetForm();
    }

    // 处理表单提交
    function handleFormSubmit(event) {
        event.preventDefault();

        // 获取表单数据
        const formData = {
            id: questionId.value,
            knowledge_point_id: knowledgePointId.value,
            question_type: questionType.value,
            question: questionContent.value,
            answer: questionAnswer.value,
            analysis: questionAnalysis.value
        };

        // 验证数据
        if (!formData.knowledge_point_id || !formData.question_type ||
            !formData.question || !formData.answer) {
            alert('请填写所有必填字段');
            return;
        }

        // 根据是否有ID判断是添加还是编辑
        if (formData.id) {
            updateQuestion(formData);
        } else {
            addQuestion(formData);
        }
    }

    // 添加题目
    function addQuestion(data) {
        console.log('添加题目:', data);
        // TODO: 调用后端API添加题目
        // fetch('/api/questions', {
        //     method: 'POST',
        //     headers: {
        //         'Content-Type': 'application/json'
        //     },
        //     body: JSON.stringify(data)
        // })
        // .then(response => response.json())
        // .then(result => {
        //     console.log('添加成功:', result);
        //     closeModal();
        //     loadQuestions(); // 重新加载题目列表
        // })
        // .catch(error => {
        //     console.error('添加失败:', error);
        //     alert('添加题目失败');
        // });

        // 模拟添加成功
        alert('题目添加成功！');
        closeModal();
        loadQuestions(1); // 重新加载题目列表，回到第一页
    }

    // 更新题目
    function updateQuestion(data) {
        console.log('更新题目:', data);
        // TODO: 调用后端API更新题目
        // fetch(`/api/questions/${data.id}`, {
        //     method: 'PUT',
        //     headers: {
        //         'Content-Type': 'application/json'
        //     },
        //     body: JSON.stringify(data)
        // })
        // .then(response => response.json())
        // .then(result => {
        //     console.log('更新成功:', result);
        //     closeModal();
        //     loadQuestions(); // 重新加载题目列表
        // })
        // .catch(error => {
        //     console.error('更新失败:', error);
        //     alert('更新题目失败');
        // });

        // 模拟更新成功
        alert('题目更新成功！');
        closeModal();
        loadQuestions(currentPage); // 重新加载当前页题目列表
    }

    // 删除题目
    function deleteQuestion(id) {
        if (!confirm('确定要删除这个题目吗？')) {
            return;
        }

        console.log('删除题目ID:', id);
        // TODO: 调用后端API删除题目
        // fetch(`/api/questions/${id}`, {
        //     method: 'DELETE'
        // })
        // .then(response => {
        //     if (response.ok) {
        //         console.log('删除成功');
        //         loadQuestions(); // 重新加载题目列表
        //     } else {
        //         throw new Error('删除失败');
        //     }
        // })
        // .catch(error => {
        //     console.error('删除失败:', error);
        //     alert('删除题目失败');
        // });

        // 模拟删除成功
        alert('题目删除成功！');
        loadQuestions(currentPage); // 重新加载当前页题目列表
    }

    // 加载题目列表（支持分页）
    function loadQuestions(page = 1) {
        console.log('加载题目列表，页码:', page);
        // 调用后端API获取题目列表
        // 使用完整的API地址，包括协议、主机名和端口号
        fetch(`/api/tea-stu/all-questions?page=${page}&per_page=${perPage}`)
        .then(response => {
            if (!response.ok) {
                throw new Error(`HTTP error! status: ${response.status}`);
            }
            return response.json();
        })
        .then(data => {
            if (data.status === 'success') {
                // 更新分页状态
                currentPage = data.data.pagination.page;
                totalPages = data.data.pagination.pages;
                totalQuestions = data.data.pagination.total;

                // 渲染题目和分页控件
                renderQuestions(data.data.questions);
                renderPagination();
            } else {
                console.error('加载题目列表失败:', data.message);
                // 显示错误信息或使用模拟数据
                renderQuestions([]);
                renderPagination();
            }
        })
        .catch(error => {
            console.error('加载题目列表失败:', error);
            // 出错时可以考虑显示错误信息或者使用模拟数据
            renderQuestions([]);
            renderPagination();
        });
    }

    // 渲染题目列表
    function renderQuestions(questions) {
        questionsTableBody.innerHTML = '';

        if (questions.length === 0) {
            const row = document.createElement('tr');
            row.innerHTML = '<td colspan="5" style="text-align: center;">暂无题目数据</td>';
            questionsTableBody.appendChild(row);
            return;
        }

        questions.forEach(question => {
            // 使用后端返回的知识点名称而不是映射
            const knowledgePointText = question.knowledge_point_name || '未知知识点';
            // 直接使用后端返回的题型，无需映射
            const questionTypeText = questionTypeMap[question.question_type] || '未知题型';

            const row = document.createElement('tr');
            row.innerHTML = `
                <td>${question.id}</td>
                <td>${knowledgePointText}</td>
                <td>${questionTypeText}</td>
                <td>${question.question}</td>
                <td>
                    <button class="action-btn small-btn edit-btn" data-id="${question.id}"><i class="fas fa-edit"></i> 编辑</button>
                    <button class="action-btn small-btn delete-btn" data-id="${question.id}"><i class="fas fa-trash"></i> 删除</button>
                </td>
            `;
            questionsTableBody.appendChild(row);
        });
    }

    // 渲染分页控件
    function renderPagination() {
        // 更新页面信息
        pageInfo.textContent = `${currentPage} / ${totalPages}`;

        // 更新按钮状态
        prevButton.disabled = currentPage <= 1;
        nextButton.disabled = currentPage >= totalPages;

        // 如果总页数为0，显示1/1
        if (totalPages === 0) {
            pageInfo.textContent = '1 / 1';
        }
    }

    // 初始化加载题目（第一页）
    loadQuestions(1);
});