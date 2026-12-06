@echo off
rem netdiag.bat (06.12.2026, Siti): razovyj snimok seti - arp, ping, po kazhdomu TV iz adb devices: signal/BSSID/IP/chastota (dumpsys wifi). Tolko chtenie.
setlocal enabledelayedexpansion
cd /d C:\hoteltv
set "A=platform-tools\adb.exe"
set "F=https://docs.google.com/forms/d/e/1FAIpQLSfXzkDXmGLQtI09w-_gq9A0RSOpuXFn2ERCkWprVoqvEYPPQw/formResponse"
arp -a > nd_arp.txt 2>&1
set "NA=0"
for /f %%x in ('findstr /c:"dynamic" nd_arp.txt') do set /a NA+=1
> nd_o.txt echo Siti,netdiag,arp dynamic=!NA!
for /f "tokens=1,2" %%a in ('findstr /c:"192.168.0." nd_arp.txt') do >> nd_o.txt echo %%a %%b
curl -s -o nul -m 30 --data-urlencode "entry.1026545154@nd_o.txt" "%F%"
%A% devices > nd_d.txt 2>&1
for /f "skip=1 tokens=1,2" %%a in (nd_d.txt) do if "%%b"=="device" (
 del nd_w.txt >nul 2>&1
 start "" /b cmd /c "%A% -s %%a shell ""dumpsys wifi | grep -m1 mWifiInfo; ip -o addr show wlan0; getprop ro.serialno"" > nd_w.txt 2>&1 & echo END>> nd_w.txt"
 ping -n 12 127.0.0.1 >nul
 > nd_o.txt echo Siti,netdiag,%%a
 type nd_w.txt >> nd_o.txt
 curl -s -o nul -m 30 --data-urlencode "entry.1026545154@nd_o.txt" "%F%"
)
endlocal
goto :eof
