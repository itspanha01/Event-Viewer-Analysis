@echo off
cls
echo ====== INFORMATION ========
netstat -an | findstr LISTENING | findstr :80 | findstr :22
ipconfig /all | findstr IPv4
echo [!] Scan finished.
pause