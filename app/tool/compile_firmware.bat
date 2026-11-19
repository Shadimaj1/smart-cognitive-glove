@echo off
REM Compiles (does NOT upload) firmware\SmartCognitiveGlove for ESP32 Dev Module
REM with the Arduino CLI bundled in Arduino IDE 2. Log: tool\logs\9_firmware_compile.log
if not "%MINIMIZED%"=="1" (set MINIMIZED=1& start "compile firmware" /min cmd /c "%~f0" %*& exit /b)
cd /d "%~dp0.."
set LOG=tool\logs\9_firmware_compile.log
set CLI=%LOCALAPPDATA%\Programs\Arduino IDE\resources\app\lib\backend\resources\arduino-cli.exe
set CFG=%USERPROFILE%\.arduinoIDE\arduino-cli.yaml
echo started %DATE% %TIME% > %LOG%
if not exist "%CLI%" (
  echo arduino-cli not found at "%CLI%" >> %LOG%
  echo compile=notfound >> %LOG%
  exit /b 1
)
set CFGARG=
if exist "%CFG%" set CFGARG=--config-file "%CFG%"
"%CLI%" %CFGARG% core list >> %LOG% 2>&1
"%CLI%" %CFGARG% compile --fqbn esp32:esp32:esp32 --warnings default firmware\SmartCognitiveGlove >> %LOG% 2>&1
echo compile=%ERRORLEVEL% >> %LOG%
echo finished %DATE% %TIME% >> %LOG%
