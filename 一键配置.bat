@echo off
chcp 65001 >nul
title 影刀触发器 - 一键配置

echo.
echo ╔════════════════════════════════════════════════════════════╗
echo ║           影刀触发器 - 一键配置                              ║
echo ╠════════════════════════════════════════════════════════════╣
echo ║  此脚本将自动完成以下操作：                                  ║
echo ║  1. 检查并安装 Node.js                                      ║
echo ║  2. 创建本地服务目录                                        ║
echo ║  3. 安装依赖                                                ║
echo ║  4. 启动本地服务                                            ║
echo ╚════════════════════════════════════════════════════════════╝
echo.

:: 检查 Node.js
echo [1/5] 检查 Node.js...
node --version >nul 2>&1
if %errorlevel% neq 0 (
    echo [提示] 未检测到 Node.js，正在下载安装...

    :: 创建临时目录
    if not exist "%TEMP%\yindao-setup" mkdir "%TEMP%\yindao-setup"

    :: 下载 Node.js
    echo [下载] 正在下载 Node.js v20.11.0...
    powershell -Command "Invoke-WebRequest -Uri 'https://nodejs.org/dist/v20.11.0/node-v20.11.0-x64.msi' -OutFile '%TEMP%\yindao-setup\node-installer.msi'"

    if not exist "%TEMP%\yindao-setup\node-installer.msi" (
        echo [错误] 下载失败，请手动安装 Node.js
        echo 下载地址: https://nodejs.org/
        pause
        exit /b 1
    )

    :: 安装 Node.js
    echo [安装] 正在安装 Node.js...
    msiexec /i "%TEMP%\yindao-setup\node-installer.msi" /quiet /norestart

    :: 等待安装完成
    timeout /t 10 /nobreak >nul

    :: 刷新环境变量
    call :RefreshPath

    :: 再次检查
    node --version >nul 2>&1
    if %errorlevel% neq 0 (
        echo [错误] Node.js 安装失败，请手动安装
        echo 下载地址: https://nodejs.org/
        pause
        exit /b 1
    )

    echo [成功] Node.js 安装完成
) else (
    for /f "tokens=*" %%i in ('node --version') do set NODE_VERSION=%%i
    echo [成功] Node.js 已安装: %NODE_VERSION%
)

:: 创建目录
echo.
echo [2/5] 创建目录...
set INSTALL_DIR=C:\yindao-trigger
if not exist "%INSTALL_DIR%" mkdir "%INSTALL_DIR%"
if not exist "%INSTALL_DIR%\triggers" mkdir "%INSTALL_DIR%\triggers"
echo [成功] 目录已创建: %INSTALL_DIR%

:: 创建本地服务文件
echo.
echo [3/5] 创建本地服务...

:: 创建 trigger-local.js
(
echo const express = require('express'^);
echo const cors = require('cors'^);
echo const fs = require('fs'^);
echo const path = require('path'^);
echo.
echo const app = express(^);
echo const PORT = 3001;
echo const TRIGGER_DIR = 'C:\\yindao-trigger\\triggers';
echo.
echo if (!fs.existsSync(TRIGGER_DIR^)^) {
echo     fs.mkdirSync(TRIGGER_DIR, { recursive: true }^);
echo }
echo.
echo app.use(cors(^^)^);
echo app.use(express.json(^)^);
echo.
echo app.get('/api/health', (req, res^) =^> {
echo     res.json({ status: 'ok', triggerDir: TRIGGER_DIR }^);
echo }^);
echo.
echo app.post('/api/trigger', (req, res^) =^> {
echo     const { flow, params } = req.body;
echo.
echo     if (!flow^) {
echo         return res.status(400^).json({ success: false, message: '缺少流程名称' }^);
echo     }
echo.
echo     const flowDir = path.join(TRIGGER_DIR, flow^);
echo     if (!fs.existsSync(flowDir^)^) {
echo         fs.mkdirSync(flowDir, { recursive: true }^);
echo     }
echo.
echo     const triggerData = {
echo         flow: flow,
echo         params: params ^|^| {},
echo         timestamp: new Date(^).toISOString(^)
echo     };
echo.
echo     const fileName = `trigger_${Date.now(^)}.json`;
echo     const filePath = path.join(flowDir, fileName^);
echo.
echo     fs.writeFileSync(filePath, JSON.stringify(triggerData, null, 2^)^);
echo     console.log(`[触发] ${flow} -^> ${flowDir}\\${fileName}`^);
echo.
echo     res.json({ success: true, file: fileName, dir: flowDir }^);
echo }^);
echo.
echo app.listen(PORT, (^) =^> {
echo     console.log(''^);
echo     console.log('╔════════════════════════════════════════════════════════════╗'^);
echo     console.log('║           影刀本地触发服务已启动                              ║'^);
echo     console.log('╠════════════════════════════════════════════════════════════╣'^);
echo     console.log(`║  地址: http://localhost:${PORT}                               ║`^);
echo     console.log(`║  触发目录: ${TRIGGER_DIR}                                     ║`^);
echo     console.log('║  格式: 触发目录\\流程名\\trigger_xxx.json                    ║'^);
echo     console.log('╚════════════════════════════════════════════════════════════╝'^);
echo     console.log(''^);
echo }^);
) > "%INSTALL_DIR%\trigger-local.js"

:: 创建 package.json
(
echo {
echo   "name": "yindao-trigger-local",
echo   "version": "1.0.0",
echo   "dependencies": {
echo     "express": "^4.18.2",
echo     "cors": "^2.8.5"
echo   }
echo }
) > "%INSTALL_DIR%\package.json"

:: 创建启动脚本
(
echo @echo off
echo title 影刀触发器 - 本地服务
echo cd /d "%%~dp0"
echo node trigger-local.js
echo pause
) > "%INSTALL_DIR%\启动服务.bat"

echo [成功] 文件已创建

:: 安装依赖
echo.
echo [4/5] 安装依赖...
cd /d "%INSTALL_DIR%"
call npm install
if %errorlevel% neq 0 (
    echo [错误] 依赖安装失败
    pause
    exit /b 1
)
echo [成功] 依赖安装完成

:: 启动服务
echo.
echo [5/5] 启动本地服务...
echo.
echo ╔════════════════════════════════════════════════════════════╗
echo ║                     配置完成！                              ║
echo ╠════════════════════════════════════════════════════════════╣
echo ║                                                            ║
echo ║  本地服务即将启动...                                        ║
echo ║                                                            ║
echo ║  服务地址: http://localhost:3001                            ║
echo ║  触发目录: C:\yindao-trigger\triggers                       ║
echo ║                                                            ║
echo ║  使用方法：                                                ║
echo ║  1. 保持此窗口运行                                         ║
echo ║  2. 打开网页: https://yd-production-75c6.up.railway.app/    ║
echo ║  3. 新增或选择流程                                         ║
echo ║  4. 点击"触发流程"                                         ║
echo ║                                                            ║
echo ║  影刀配置：                                                ║
echo ║  监听目录: C:\yindao-trigger\triggers                       ║
echo ║  文件过滤: *.json                                          ║
echo ║                                                            ║
echo ╚════════════════════════════════════════════════════════════╝
echo.

:: 启动服务
node trigger-local.js

goto :eof

:RefreshPath
:: 刷新环境变量
set PATH=%PATH%;C:\Program Files\nodejs\
goto :eof
