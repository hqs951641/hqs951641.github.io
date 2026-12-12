@echo off
title 1 - Fill in your student ID and class
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0set-profile.ps1"
echo.
pause
