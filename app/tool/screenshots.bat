@echo off
REM Renders reference screenshots to tool\screenshots\out (uses bundled fonts).
if not "%MINIMIZED%"=="1" (set MINIMIZED=1& start "screenshots" /min cmd /c "%~f0" %*& exit /b)
cd /d "%~dp0.."
call flutter test tool\screenshots\screenshot_test.dart --update-goldens > tool\logs\6_screenshots.log 2>&1
echo screenshots=%ERRORLEVEL% >> tool\logs\status.txt
