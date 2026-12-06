@echo off
rem tv14loop.bat (06.12.2026, Siti): TV 14 (192.168.0.2) - proverka raz v minutu (4 raza za zapusk every_city). Pri otkrytom porte 5555 odin zahod na okno: adb connect -> diagnostika v zhurnal -> myagkoe lechenie (perezapusk prilozheniya, esli net seti - adb reboot). Zavodskoy sbros NE delaem. Bez PowerShell.
setlocal enabledelayedexpansion
cd /d C:\hoteltv
set "A=platform-tools\adb.exe"
set "F=https://docs.google.com/forms/d/e/1FAIpQLSfXzkDXmGLQtI09w-_gq9A0RSOpuXFn2ERCkWprVoqvEYPPQw/formResponse"
set "PFX=%%D0%%A1%%D0%%B8%%D1%%82%%D0%%B8%%3B%%D1%%81%%D1%%82%%D0%%BE%%D0%%B9%%D0%%BA%%D0%%B0%%3B"
set "D=192.168.0.2:5555"
for /l %%n in (1,1,4) do (
 call :tick
 ping -n 60 127.0.0.1 >nul
)
endlocal
goto :eof

:tick
set "PG=0"
ping -n 1 -w 800 192.168.0.2 | find "TTL=" >nul && set "PG=1"
if "!PG!"=="0" (del tv14_healed.txt >nul 2>&1 & goto :eof)
curl -s -o nul -m 3 --connect-timeout 2 -w "%%{time_connect}" telnet://192.168.0.2:5555 < nul > t14_t.txt 2>nul
findstr /b /c:"0.000000" t14_t.txt >nul
if not errorlevel 1 (del tv14_healed.txt >nul 2>&1 & goto :eof)
if exist tv14_healed.txt goto :eof
rem limit: ne bolee 4 zahodov v sutki
set "TD=%date%"
set "CNT=0"
if exist tv14_cnt.txt for /f "tokens=1,2" %%a in (tv14_cnt.txt) do if "%%a"=="!TD!" set "CNT=%%b"
if !CNT! GEQ 4 goto :eof
set /a CNT+=1
(echo !TD! !CNT!)>tv14_cnt.txt
(echo x)>tv14_healed.txt
%A% connect !D! > t14_c.txt 2>&1
ping -n 5 127.0.0.1 >nul
%A% devices > t14_dv.txt
set "ST=net"
for /f "tokens=1,2" %%a in ('findstr /b /c:"192.168.0.2:5555" t14_dv.txt') do set "ST=%%b"
if not "!ST!"=="device" (
 curl -s -o nul -m 20 -d "entry.1026545154=!PFX!TV14+connect+!ST!" "%F%"
 goto :eof
)
for %%f in (up mem wifi conn ps log png) do del t14_%%f.txt >nul 2>&1
start "" /b cmd /c "%A% -s %D% shell uptime > t14_up.txt 2>&1 & echo END>> t14_up.txt"
start "" /b cmd /c "%A% -s %D% shell cat /proc/meminfo > t14_mem.txt 2>&1 & echo END>> t14_mem.txt"
start "" /b cmd /c "%A% -s %D% shell dumpsys wifi > t14_wifi.txt 2>&1 & echo END>> t14_wifi.txt"
start "" /b cmd /c "%A% -s %D% shell dumpsys connectivity > t14_conn.txt 2>&1 & echo END>> t14_conn.txt"
start "" /b cmd /c "%A% -s %D% shell ps -A > t14_ps.txt 2>&1 & echo END>> t14_ps.txt"
start "" /b cmd /c "%A% -s %D% shell logcat -d -t 1500 > t14_log.txt 2>&1 & echo END>> t14_log.txt"
start "" /b cmd /c "%A% -s %D% shell ping -c 3 -W 2 8.8.8.8 > t14_png.txt 2>&1 & echo END>> t14_png.txt"
ping -n 25 127.0.0.1 >nul
set "BEF=net-ne-otvechaet"
findstr /c:"bytes from" t14_png.txt >nul && set "BEF=set-est"
> t14_rep.txt echo Siti;stoyka;TV14 diag;before=!BEF!
>> t14_rep.txt echo --- uptime
type t14_up.txt >> t14_rep.txt
>> t14_rep.txt echo --- memory
findstr /b /c:"MemTotal" /c:"MemFree" /c:"MemAvailable" /c:"SwapFree" t14_mem.txt >> t14_rep.txt
>> t14_rep.txt echo --- processes
find /c /v "" t14_ps.txt >> t14_rep.txt
>> t14_rep.txt echo --- ping s TV
findstr /i /c:"bytes from" /c:"packet loss" /c:"unreachable" /c:"unknown host" /c:"Network is" t14_png.txt >> t14_rep.txt
>> t14_rep.txt echo --- wifi
set "N=0"
for /f "delims=" %%l in ('findstr /i /c:"Wi-Fi is" /c:"mWifiInfo" /c:"WifiState" /c:"Latest scan" t14_wifi.txt') do if !N! LSS 6 (set /a N+=1 & echo %%l>> t14_rep.txt)
>> t14_rep.txt echo --- connectivity
set "N=0"
for /f "delims=" %%l in ('findstr /i /c:"VALIDATED" /c:"NOT_VALIDATED" /c:"Active default" /c:"CAPTIVE" t14_conn.txt') do if !N! LSS 8 (set /a N+=1 & echo %%l>> t14_rep.txt)
>> t14_rep.txt echo --- log
set "N=0"
for /f "delims=" %%l in ('findstr /i /c:"lowmemory" /c:"lmkd" /c:"OutOfMemory" /c:"ANR in" /c:"DhcpClient" /c:"NetworkMonitor" /c:"wifi_supplicant" /c:"disconnect" t14_log.txt') do if !N! LSS 25 (set /a N+=1 & echo %%l>> t14_rep.txt)
curl -s -o nul -m 40 --data-urlencode "entry.1026545154@t14_rep.txt" "%F%"
rem lechenie 1: perezapusk prilozheniya
%A% -s %D% shell am force-stop ru.hotelkms.tv >nul 2>&1
ping -n 3 127.0.0.1 >nul
%A% -s %D% shell am start -n ru.hotelkms.tv/.MainActivity >nul 2>&1
ping -n 30 127.0.0.1 >nul
del t14_png2.txt >nul 2>&1
start "" /b cmd /c "%A% -s %D% shell ping -c 3 -W 2 8.8.8.8 > t14_png2.txt 2>&1 & echo END>> t14_png2.txt"
ping -n 12 127.0.0.1 >nul
set "AFT=net-ne-otvechaet"
findstr /c:"bytes from" t14_png2.txt >nul && set "AFT=set-est"
set "ACT=app-restart"
if "!AFT!"=="net-ne-otvechaet" (
 set "ACT=app-restart+adb-reboot"
 start "" /b cmd /c "%A% -s %D% reboot"
)
curl -s -o nul -m 20 -d "entry.1026545154=!PFX!TV14+heal%%3Bbefore+!BEF!%%3Bafter+!AFT!%%3B!ACT!" "%F%"
goto :eof
