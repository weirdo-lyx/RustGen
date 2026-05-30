// history.html 的动态逻辑（已适配start_with_auth.py登录态和路由）
document.addEventListener('DOMContentLoaded', () => {
    // 元素获取
    const container = document.getElementById('capsuleContainer');
    const durationSelect = document.getElementById('durationSelect');
    const emptyTip = document.getElementById('emptyTip');

    // 核心修改：从页面隐藏字段获取登录用户ID（与Flask登录态同步，替代localStorage）
    const studentNo = document.getElementById('loginUserId').value || "121801961733";

    // 初始化：加载默认7天数据
    fetchHistoryData(durationSelect.value);

    // 下拉菜单变化时，实时刷新数据
    durationSelect.addEventListener('change', (e) => {
        fetchHistoryData(e.target.value);
    });

    /**
     * 从后端接口获取历史数据（保持原请求逻辑，仅优化用户ID来源）
     * @param {string} duration - 时间粒度（3/7/30）
     */
    async function fetchHistoryData(duration) {
        try {
            // 显示加载状态
            container.innerHTML = '';
            emptyTip.style.display = 'none';
            emptyTip.textContent = '加载中...';
            emptyTip.style.display = 'block';

            const url = new URL('/api/interaction/show-history', window.location.origin);
            url.searchParams.append('student_no', studentNo);
            url.searchParams.append('duration', duration);

            // 发送请求
            const response = await fetch(url.toString(), { method: 'GET' });
            if (!response.ok) throw new Error(`状态码：${response.status}`);

            const result = await response.json();

            /* 适配Python后端响应格式 */
            // 验证响应格式合法性
            if (result.status !== "success" || !Array.isArray(result.data?.history_data)) {
                throw new Error(result.message || '数据格式错误');
            }

            const historyData = result.data.history_data;
            renderHistoryData(historyData);

        } catch (err) {
            console.error('获取历史数据失败：', err);
            container.innerHTML = '';
            emptyTip.textContent = `加载失败：${err.message || '未知错误'}`;
            emptyTip.style.display = 'block';
        }
    }

    /**
     * 渲染历史数据为胶囊列表（保持原渲染逻辑不变）
     * @param {Array} data - 知识点历史数据数组
     */
    function renderHistoryData(data) {
        // 清空容器和提示
        container.innerHTML = '';
        emptyTip.style.display = 'none';

        if (data.length === 0) {
            // 无数据时显示友好提示
            emptyTip.textContent = '暂无该时间范围内的查询记录';
            emptyTip.style.display = 'block';
            return;
        }

        // 渲染每个知识点胶囊
        data.forEach(item => {
            const capsule = document.createElement('div');
            capsule.className = 'capsule';
            capsule.innerHTML = `
                <span class="knowledge-name">${item.knowledge_name || '未知知识点'}</span>
                <span class="question-count">${item.question_count || 0}次</span>
                <div class="tooltip">简要描述：${item.knowledge_description || '无描述'}</div>
            `;

            // 胶囊点击事件：跳转主页面并填充输入框（核心修改：跳转路径适配Flask路由）
            capsule.addEventListener('click', () => {
                // 存储预填文本（与app.js的fillAutoInputText逻辑同步）
                localStorage.setItem('autoFillText', `为我详细解释Rust当中的：${item.knowledge_name}`);
                // 跳转至登录后的主页面路由（替代原模板文件路径，避免404）
                window.location.href = '/dashboard';
            });

            container.appendChild(capsule);
        });
    }
});
