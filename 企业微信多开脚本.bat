::下载地址：https://learn.microsoft.com/zh-cn/sysinternals/downloads/handle

@echo off
setlocal enabledelayedexpansion

:: 企业微信互斥体自动关闭脚本
:: 需将handle.exe放在系统PATH路径下或与脚本同目录

:: 检查是否以管理员权限运行
net session >nul 2>&1
if %errorLevel% neq 0 (
    echo 错误: 请以管理员身份运行此脚本!
    goto :EOF
)

:: 互斥体名称定义
set "mutexName1=Tencent.WeWork.ExclusiveObject"
set "mutexName2=Tencent.WeWork.ExclusiveObjectInstance1"

:: 查找企业微信进程ID
echo 正在查找企业微信进程...
for /f "tokens=2 delims=," %%a in ('tasklist /fi "imagename eq WXWork.exe" /fo csv ^| findstr "WXWork.exe"') do (
    set "pid=%%~a"
    set "pid=!pid: =!"
)

:: 检查是否找到进程
if "%pid%"=="" (
    echo 错误: 未找到企业微信进程!
    goto :EOF
)

echo 找到企业微信进程，PID: %pid%

:: 临时文件存储handle输出
set "tempFile=C:\PerfLogs\yidhui\handle_output.txt"
handle64.exe -a -p %pid% > "%tempFile%" 2>&1

:: 分别处理每个互斥体查找
for /f "tokens=1,2 delims=:" %%a in ('findstr /i "Mutant" "%tempFile%" ^| findstr /i "%mutexName1%"') do (
    set "handle1=%%a"
    set "handle1=!handle1: =!"
    goto :found1
)
:found1

for /f "tokens=1,2 delims=:" %%a in ('findstr /i "Mutant" "%tempFile%" ^| findstr /i "%mutexName2%"') do (
    set "handle2=%%a"
    set "handle2=!handle2: =!"
    goto :found2
)
:found2

:: 删除临时文件
::del /f /q "%tempFile%" >nul 2>&1


:: 检查是否找到句柄
if "%handle1%"=="" (
    echo 错误: 未找到互斥体 "%mutexName1%"!
    goto :CLEANUP
)

if "%handle2%"=="" (
    echo 错误: 未找到互斥体 "%mutexName2%"!
    goto :CLEANUP
)

echo 找到互斥体句柄:
echo   %mutexName1%: %handle1%
echo   %mutexName2%: %handle2%

:: 关闭互斥体句柄
echo 正在关闭互斥体...
handle64.exe -c %handle1% -y -p %pid% >nul 2>&1
handle64.exe -c %handle2% -y -p %pid% >nul 2>&1

echo 操作完成!

:CLEANUP
:: 可选：显示当前企业微信句柄状态
echo.
echo 企业微信当前打开的句柄:
handle64.exe -p %pid% | findstr /i "mutant"

pause    

start "" "C:\Program Files (x86)\WXWork\WXWork.exe"