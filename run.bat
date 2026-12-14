@echo off
setlocal
cd /d "%~dp0"
where make >nul 2>nul
if errorlevel 1 (
    echo Error: make not found in PATH. Use WSL, MSYS2, or Linux with flex, bison, and g++. 1>&2
    exit /b 1
)
make -s all
if errorlevel 1 exit /b 1
.\build\cfg2toml.exe %*