@echo off
setlocal
cd /d "%~dp0"
if not exist ".venv\Scripts\python.exe" (
    echo Create the virtual environment and install requirements first.
    exit /b 1
)
REM Dedicated portfolio database only. Original CSVs are untouched.
".venv\Scripts\python.exe" -m src.pipeline --source "data/raw" --replace
if errorlevel 1 exit /b 1
".venv\Scripts\python.exe" -m src.build_powerbi
if errorlevel 1 exit /b 1
".venv\Scripts\python.exe" -m unittest discover -s tests
if errorlevel 1 exit /b 1
echo Refresh complete. Review changes, then commit and push manually.
