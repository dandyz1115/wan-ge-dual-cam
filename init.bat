@echo off
echo ========================================
echo  Flutter 项目初始化
echo ========================================
echo.

REM 设置 Git 路径
set PATH=D:\Program Files\Git\cmd;D:\Program Files\Git\bin;%PATH%

echo 当前目录：%CD%
echo.

echo 正在运行 flutter pub get...
C:\src\flutter\bin\flutter.bat pub get

echo.
echo ========================================
echo  如果看到上方显示"Got dependencies!"
echo  说明依赖安装成功！
echo ========================================
echo.
pause
