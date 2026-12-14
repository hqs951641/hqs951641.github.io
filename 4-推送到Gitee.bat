@echo off
title 4 - Push to Gitee
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0deploy-gitee.ps1"
echo.
pause
