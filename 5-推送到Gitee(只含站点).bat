@echo off
title 5 - Publish clean version to Gitee
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0deploy-gitee-clean.ps1"
echo.
pause
