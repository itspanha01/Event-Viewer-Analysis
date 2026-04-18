@echo off
whoami > info.txt
ipconfig /all >> info.txt
netstat -an >> info.txt
systeminfo >> info.txt