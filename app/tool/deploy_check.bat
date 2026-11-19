@echo off
if not "%MINIMIZED%"=="1" (set MINIMIZED=1& start "deploy check" /min cmd /c "%~f0" %*& exit /b)
REM Runs analyze + tests, then the release web builds. Status: tool\logs\12_deploy_status.txt
cd /d "%~dp0.."
set LOG=tool\logs
set S=%LOG%\12_deploy_status.txt
set FLUTTER=flutter
where flutter >nul 2>nul || set FLUTTER="C:\Users\Shady\Downloads\flutter_windows_3.47.1-stable\flutter\bin\flutter.bat"
echo started %DATE% %TIME% > %S%
call %FLUTTER% pub get > %LOG%\1_pub_get.log 2>&1
echo pub_get=%ERRORLEVEL% >> %S%
call %FLUTTER% analyze --no-fatal-infos > %LOG%\3_analyze.log 2>&1
echo analyze=%ERRORLEVEL% >> %S%
call %FLUTTER% test --timeout=90s --reporter expanded > %LOG%\4_test.log 2>&1
echo test=%ERRORLEVEL% >> %S%
call %FLUTTER% build web --release --no-web-resources-cdn > %LOG%\8_build_web.log 2>&1
echo build_web=%ERRORLEVEL% >> %S%
call %FLUTTER% build web --release --no-web-resources-cdn --dart-define=HASH_URLS=true -o build\web_hash >> %LOG%\8_build_web.log 2>&1
echo build_web_hash=%ERRORLEVEL% >> %S%
echo finished %DATE% %TIME% >> %S%
