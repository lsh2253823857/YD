const express = require('express');
const path = require('path');

const app = express();
const PORT = process.env.PORT || 3000;

// 静态文件服务
app.use(express.static(__dirname));

// 健康检查
app.get('/api/health', (req, res) => {
    res.json({
        status: 'ok',
        timestamp: new Date().toISOString(),
        message: '影刀触发器服务器运行正常'
    });
});

// 启动服务器
app.listen(PORT, () => {
    console.log(`
╔════════════════════════════════════════════════════════════╗
║           影刀触发器服务器已启动                              ║
╠════════════════════════════════════════════════════════════╣
║  访问地址: http://localhost:${PORT}                          ║
╚════════════════════════════════════════════════════════════╝
    `);
});
