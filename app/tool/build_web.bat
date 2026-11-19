@echo off
REM Release web builds (CanvasKit bundled locally, no CDN). Log: tool\logs\8_build_web.log
REM   build\web        : clean path URLs (normal hosting at a site root)
REM   build\web_hash   : hash URLs (#/route), for hosts that only allow hash navigation
if not "%MINIMIZED%"=="1" (set MINIMIZED=1& start "build web" /min cmd /c "%~f0" %*& exit /b)
cd /d "%~dp0.."
call flutter build web --release --no-web-resources-cdn > tool\logs\8_build_web.log 2>&1
echo build_web=%ERRORLEVEL% >> tool\logs\8_build_web.log
call flutter build web --release --no-web-resources-cdn --dart-define=HASH_URLS=true -o build\web_hash >> tool\logs\8_build_web.log 2>&1
echo build_web_hash=%ERRORLEVEL% >> tool\logs\8_build_web.log
