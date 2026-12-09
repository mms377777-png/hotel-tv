@echo off
setlocal
rem shot14.bat (09.12.2026): TV 14 Siti - snimok ekrana (C:\hoteltv\tv14_shot.png) + proverka, est li na ekrane QR (wifiQr) po uiautomator dump. Parol ne pechataetsya. Odin raz (metka s14_done.txt).
cd /d C:\hoteltv
if exist s14_done.txt goto :eof
set "A=platform-tools\adb.exe"
set "F=https://docs.google.com/forms/d/e/1FAIpQLSfXzkDXmGLQtI09w-_gq9A0RSOpuXFn2ERCkWprVoqvEYPPQw/formResponse"
%A% devices > s14_dv.txt 2>&1
set "ID="
for /f "tokens=1,2" %%a in ('findstr /c:"192.168.0.137" s14_dv.txt') do if "%%b"=="device" set "ID=%%a"
if not defined ID for /f "tokens=1,2" %%a in ('findstr /c:"02587322" s14_dv.txt') do if "%%b"=="device" set "ID=%%a"
if not defined ID goto :eof
del s14_u.xml s14_o.txt s14_o2.txt tv14_shot.png >nul 2>&1
start "" /b cmd /c "%A% -s %ID% shell uiautomator dump /sdcard/s14.xml > s14_o.txt 2>&1"
ping -n 15 127.0.0.1 >nul
%A% -s %ID% pull /sdcard/s14.xml s14_u.xml >nul 2>&1
start "" /b cmd /c "%A% -s %ID% shell screencap -p /sdcard/s14.png > s14_o2.txt 2>&1"
ping -n 8 127.0.0.1 >nul
%A% -s %ID% pull /sdcard/s14.png tv14_shot.png >nul 2>&1
echo city shot14 %date% %time% > s14_out.txt
if exist s14_u.xml (echo dump=ok >> s14_out.txt) else (echo dump=NET >> s14_out.txt)
if exist tv14_shot.png (echo png=ok >> s14_out.txt) else (echo png=NET >> s14_out.txt)
if exist s14_u.xml findstr /c:"ru.hotelkms.tv" s14_u.xml >nul 2>&1 && echo nashe_prilozhenie_na_ekrane=DA >> s14_out.txt
if exist s14_u.xml findstr /c:"ru.hotelkms.tv" s14_u.xml >nul 2>&1 || echo nashe_prilozhenie_na_ekrane=NET >> s14_out.txt
if exist s14_u.xml findstr /c:"id/wifiQr" s14_u.xml >nul 2>&1 && echo QR_na_ekrane=DA >> s14_out.txt
if exist s14_u.xml findstr /c:"id/wifiQr" s14_u.xml >nul 2>&1 || echo QR_na_ekrane=NET >> s14_out.txt
type s14_o.txt >> s14_out.txt 2>&1
if exist s14_u.xml echo x> s14_done.txt
%A% -s %ID% shell rm /sdcard/s14.xml /sdcard/s14.png >nul 2>&1
curl -s --max-time 30 -o nul --data-urlencode "entry.1026545154@s14_out.txt" "%F%"
endlocal
goto :eof
