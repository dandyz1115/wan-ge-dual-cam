@echo off
setlocal

REM 设置 Git 路径（使用短路径）
set GIT_PATH=D:\PROGRA~2\Git\cmd;D:\PROGRA~2\Git\bin
set PATH=%GIT_PATH%;%PATH%

REM 验证 Git
echo Checking Git...
git --version

REM 运行 Flutter 命令
echo.
echo Running Flutter...
C:\src\flutter\bin\flutter.bat %*

endlocal
