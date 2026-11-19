@echo off
REM Compiles and UPLOADS firmware\SmartCognitiveGlove to the ESP32, then captures
REM 8 s of serial output. Logs: tool\logs\10_firmware_upload.log, tool\logs\11_serial_capture.log
REM Usage: upload_firmware.bat [COMx]   (default COM5)
if not "%MINIMIZED%"=="1" (set MINIMIZED=1& start "upload firmware" /min cmd /c "%~f0" %*& exit /b)
cd /d "%~dp0.."
set PORT=%1
if "%PORT%"=="" set PORT=COM5
set LOG=tool\logs\10_firmware_upload.log
set CLI=%LOCALAPPDATA%\Programs\Arduino IDE\resources\app\lib\backend\resources\arduino-cli.exe
set CFG=%USERPROFILE%\.arduinoIDE\arduino-cli.yaml
echo started %DATE% %TIME% port=%PORT% > %LOG%
if not exist "%CLI%" (echo arduino-cli not found >> %LOG% & echo upload=notfound >> %LOG% & exit /b 1)
set CFGARG=
if exist "%CFG%" set CFGARG=--config-file "%CFG%"
"%CLI%" %CFGARG% compile --fqbn esp32:esp32:esp32 --upload -p %PORT% firmware\SmartCognitiveGlove >> %LOG% 2>&1
echo upload=%ERRORLEVEL% >> %LOG%
echo finished %DATE% %TIME% >> %LOG%
powershell -NoProfile -ExecutionPolicy Bypass -File tool\serial_capture.ps1 -Port %PORT% -Seconds 8 -Out tool\logs\11_serial_capture.log
