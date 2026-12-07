@echo off
chcp 65001 >nul
title Chrome DevTools MCP 원클릭 제거기
echo.
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0uninstall.ps1" %*
echo.
pause
