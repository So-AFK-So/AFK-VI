@echo off
rem Turns off Windows memory compression (the part that failed in the 0x154 blue screens). Needs admin; takes effect after a restart.
powershell -NoProfile -Command "Start-Process powershell -Verb RunAs -ArgumentList '-NoProfile -Command Disable-MMAgent -MemoryCompression; Get-MMAgent | Select MemoryCompression; Start-Sleep -Seconds 10'"
