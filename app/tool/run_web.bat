@echo off
REM Serves the app at http://localhost:8080 (debug web build). Close this window to stop.
cd /d "%~dp0.."
title Smart Cognitive Glove - web server (http://localhost:8080)
call flutter run -d web-server --web-port 8080 --web-hostname localhost > tool\logs\7_run_web.log 2>&1
