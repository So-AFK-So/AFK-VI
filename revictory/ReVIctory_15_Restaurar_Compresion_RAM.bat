@echo off
rem Turns Windows memory compression back on (as it came). Needs admin; takes effect after a restart.
powershell -NoProfile -Command "Start-Process powershell -Verb RunAs -ArgumentList '-NoProfile -Command Enable-MMAgent -MemoryCompression; Get-MMAgent | Select MemoryCompression; Start-Sleep -Seconds 10'"
