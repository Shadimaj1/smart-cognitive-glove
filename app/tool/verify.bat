@echo off
if not "%MINIMIZED%"=="1" (set MINIMIZED=1& start "verify" /min cmd /c "%~f0" %*& exit /b)
REM Smart Cognitive Glove - verification script.
REM Runs pub get, code generation, analyze and tests; writes each step's output to tool\logs.
setlocal
cd /d "%~dp0.."
set LOG=tool\logs
if not exist %LOG% mkdir %LOG%
set FLUTTER=flutter
set DART=dart
where flutter >nul 2>nul || set FLUTTER="C:\Users\Shady\Downloads\flutter_windows_3.47.1-stable\flutter\bin\flutter.bat"
where dart >nul 2>nul || set DART="C:\Users\Shady\Downloads\flutter_windows_3.47.1-stable\flutter\bin\dart.bat"
echo started %DATE% %TIME% > %LOG%\status.txt
call %FLUTTER% --version > %LOG%\0_version.log 2>&1
call %FLUTTER% pub get > %LOG%\1_pub_get.log 2>&1
echo pub_get=%ERRORLEVEL% >> %LOG%\status.txt
call %FLUTTER% pub deps --style=compact > %LOG%\1b_deps.log 2>&1
call %FLUTTER% gen-l10n > %LOG%\1c_l10n.log 2>&1
echo gen_l10n=%ERRORLEVEL% >> %LOG%\status.txt
call %DART% run build_runner build --delete-conflicting-outputs > %LOG%\2_build_runner.log 2>&1
echo build_runner=%ERRORLEVEL% >> %LOG%\status.txt
call %FLUTTER% analyze > %LOG%\3_analyze.log 2>&1
echo analyze=%ERRORLEVEL% >> %LOG%\status.txt
call %FLUTTER% test --timeout=90s --reporter expanded > %LOG%\4_test.log 2>&1
echo test=%ERRORLEVEL% >> %LOG%\status.txt
if "%1"=="build" (
  call %FLUTTER% build web > %LOG%\5_build_web.log 2>&1
  echo build_web=%ERRORLEVEL% >> %LOG%\status.txt
)
echo finished %DATE% %TIME% >> %LOG%\status.txt
endlocal
