@echo off
systeminfo > Log.txt
ipconfig /all >> Log.txt
whoami >> Log.txt
dir >> Log.txt
netstat -a >> Log.txt
pause