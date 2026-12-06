@echo off
rem netq.bat (06.12.2026, Siti): diagnostika bolnyh TV (7, 8, 14, 6) i zdorovyh (5, 13): mdns, poteri ping (100), esli adb zhiv na lyubom portu - BSSID, shlyuz, DNS, vremya, ping 8.8.8.8 s TV. Tolko chtenie.
setlocal enabledelayedexpansion
cd /d C:\hoteltv
set "A=platform-tools\adb.exe"
set "F=https://docs.google.com/forms/d/e/1FAIpQLSfXzkDXmGLQtI09w-_gq9A0RSOpuXFn2ERCkWprVoqvEYPPQw/formResponse"
rem 100 pingov parallelno v fon
for %%i in (26 27 2 12 249 58) do start "" /b cmd /c "ping -n 100 -w 1000 192.168.0.%%i > nq_p%%i.txt"
%A% mdns services > nq_m.txt 2>&1
> nq_o.txt echo Siti,netq,%date% %time%
echo --- mdns tls-connect: >> nq_o.txt
findstr /c:"_adb-tls-connect" nq_m.txt >> nq_o.txt
rem lyuboy adb-port po mdns dlya bolnyh IP
for %%i in (26 27 2 12) do (
 for /f "delims=" %%L in ('findstr /c:"192.168.0.%%i:" nq_m.txt ^| findstr _adb-tls-connect') do (
  set "HP="
  for %%h in (%%L) do set "HP=%%h"
  echo --- ip .%%i adb !HP! >> nq_o.txt
  %A% connect !HP! >> nq_o.txt 2>&1
  del nq_w.txt >nul 2>&1
  start "" /b cmd /c "%A% -s !HP! shell dumpsys wifi > nq_w.txt 2>&1 & %A% -s !HP! shell date > nq_dt.txt 2>&1 & %A% -s !HP! shell getprop net.dns1 > nq_dns.txt 2>&1 & %A% -s !HP! shell ping -c 3 -W 2 8.8.8.8 > nq_pg.txt 2>&1 & %A% -s !HP! shell ip route > nq_rt.txt 2>&1 & echo END> nq_end.txt"
  ping -n 20 127.0.0.1 >nul
  findstr /c:"mWifiInfo" nq_w.txt >> nq_o.txt
  type nq_dt.txt >> nq_o.txt
  type nq_dns.txt >> nq_o.txt
  type nq_rt.txt >> nq_o.txt
  type nq_pg.txt >> nq_o.txt
 )
)
curl -s -o nul -m 30 --data-urlencode "entry.1026545154@nq_o.txt" "%F%"
rem poteri ping: zhdem okonchaniya (~105 s)
ping -n 110 127.0.0.1 >nul
> nq_o2.txt echo Siti,netq2,ping TTL-otvetov iz 100
for %%i in (26 27 2 12 249 58) do (
 set "C=?"
 if exist nq_p%%i.txt for /f "tokens=2 delims=:" %%c in ('find /c "TTL=" nq_p%%i.txt') do set "C=%%c"
 echo .%%i !C! >> nq_o2.txt
)
curl -s -o nul -m 30 --data-urlencode "entry.1026545154@nq_o2.txt" "%F%"
endlocal
goto :eof
