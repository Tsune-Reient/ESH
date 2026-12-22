@echo off
rem Starts install-windows.ps1 (it must be in the same folder). Double-click this file.
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0install-windows.ps1" %*
if "%~1"=="" pause
