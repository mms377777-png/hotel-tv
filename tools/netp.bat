@echo off
rem netp.bat (06.12.2026, Siti): proverka svyazi s TV 6,7,8 i 14 (ping, port 5555, arp, poslednij IP iz tw_ip.txt). Tolko chtenie.
cd /d C:\hoteltv
> np_o.txt echo Siti,netp,%date% %time%
call :one 6 02475074 192.168.0.12
call :one 7 02592489 192.168.0.26
call :one 8 02589545 192.168.0.27
call :one 14 02587322 192.168.0.2
curl -s -o nul -m 30 --data-urlencode "entry.1026545154@np_o.txt" "https://docs.google.com/forms/d/e/1FAIpQLSfXzkDXmGLQtI09w-_gq9A0RSOpuXFn2ERCkWprVoqvEYPPQw/formResponse"
goto :eof

:one
set "IPK=%3"
if exist tw_ip.txt findstr /b /c:"%2=" tw_ip.txt > np_i.txt 2>nul
if exist np_i.txt for /f "tokens=2 delims==" %%z in (np_i.txt) do set "IPK=%%z"
set "PG=net"
ping -n 3 -w 800 %IPK% | find "TTL=" >nul && set "PG=est"
set "TC="
for /f %%t in ('curl -s -m 4 -o nul -w "%%{time_connect}" telnet://%IPK%:5555 2^>nul') do set "TC=%%t"
set "AR=net"
arp -a | find "%IPK% " >nul && set "AR=est"
>> np_o.txt echo tv%1 ip=%IPK% ping=%PG% port5555_time=%TC% arp=%AR%
del np_i.txt >nul 2>&1
goto :eof
