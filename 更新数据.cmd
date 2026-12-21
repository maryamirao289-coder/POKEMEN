@echo off
cd /d "%~dp0"
Godot_v4.7.1-stable_win64_console.exe --headless --path . --script design/build.gd
if errorlevel 1 (echo FAILED - previous database retained) else (echo OK - restart the project to use new data)
pause
