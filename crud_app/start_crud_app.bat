@echo off
cd /d "%~dp0"

set "BUNDLED_PY=C:\Users\mhamz\.cache\codex-runtimes\codex-primary-runtime\dependencies\python\python.exe"

if exist "%BUNDLED_PY%" (
    "%BUNDLED_PY%" app.py --host 127.0.0.1 --port 5080
) else (
    python app.py --host 127.0.0.1 --port 5080
)

pause
