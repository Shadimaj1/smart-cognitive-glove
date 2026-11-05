@echo off
REM Release web build into build\web (CanvasKit bundled locally, no CDN). Log: tool\logs\8_build_web.log
if not "%MINIMIZED%"=="1" (set MINIMIZED=1& start "build web" /min cmd /c "%~f0" %*& exit /b)
cd /d "%~dp0.."
call flutter build web --release --no-web-resources-cdn > tool\logs\8_build_web.log 2>&1
echo build_web=%ERRORLEVEL% >> tool\logs\8_build_web.log
