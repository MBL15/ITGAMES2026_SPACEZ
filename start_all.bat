@echo off
chcp 65001 >nul
cd /d "%~dp0"

echo ========================================
echo  TrueConf Admin Bot + Web (run_all)
echo  Папка: %CD%
echo ========================================
echo.

if not exist ".venv\Scripts\python.exe" (
    echo [ОШИБКА] Нет виртуального окружения .venv
    echo.
    echo Выполните в PowerShell:
    echo   py -3.12 -m venv .venv
    echo   .\.venv\Scripts\python.exe -m pip install -r requirements.txt
    echo.
    pause
    exit /b 1
)

if not exist ".env" (
    echo [ОШИБКА] Нет файла .env
    echo.
    echo   copy .env.example .env
    echo   Заполните TRUECONF_BOT_LOGIN, TRUECONF_BOT_PASSWORD и остальное.
    echo.
    pause
    exit /b 1
)

echo Запуск бота и веб-панели...
echo Веб: http://127.0.0.1:8080
echo Остановка: Ctrl+C в этом окне
echo.

".venv\Scripts\python.exe" run_all.py
set EXITCODE=%ERRORLEVEL%

if %EXITCODE% neq 0 (
    echo.
    echo [ОШИБКА] Код выхода: %EXITCODE%
    echo.
    echo Частые причины:
    echo   - Неверный TRUECONF_BOT_LOGIN или TRUECONF_BOT_PASSWORD в .env
    echo   - Учётка бота без Chatbot Connector на сервере
    echo   - Неверный TRUECONF_API_TOKEN
    echo.
    echo Проверка API: .venv\Scripts\python.exe scripts\check_api.py
    echo.
)

pause
exit /b %EXITCODE%
