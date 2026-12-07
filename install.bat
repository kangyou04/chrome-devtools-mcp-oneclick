@echo off
chcp 65001 >nul
title Chrome DevTools MCP 원클릭 설치기
echo.
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0install.ps1" %*
echo.
pause
