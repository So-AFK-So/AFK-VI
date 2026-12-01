@echo off
REM Opcion 4: igual que la 5 pero FSR "equilibrado" (dibuja a 2258x1270 en vez de 2560x1440)
powershell -ExecutionPolicy Bypass -File "%~dp0ReVIctory_jugar.ps1" -Build release -Nombre equilibrado -Fsr balanced
pause
