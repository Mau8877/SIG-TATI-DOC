@echo off
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0scripts\latex.ps1" %*
