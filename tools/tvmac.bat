@echo off
rem tvmac.bat (06.12.2026, Siti): uchit MAC-adres kazhdogo TV (po serijniku iz tv_rooms.txt) - fajl tv_mac.txt "nomer=MAC". Kazhdyj TV uznaem odin raz, kogda on viden v adb. Tolko chtenie.
setlocal enabledelayedexpansion
cd /d C:\hoteltv
if not exist tv_rooms.txt (echo Siti,tv_mac,NET tv_rooms.txt> tm_dbg.txt)
if not exist tv_rooms.txt goto :dbgup
if not exist tv_mac.txt type nul > tv_mac.txt
set "A=platform-tools\adb.exe"
set "DONE=0"
del tm_dbg.txt >nul 2>&1
for /f "skip=1 tokens=1,2" %%a in ('%A% devices') do if "%%b"=="device" if !DONE! LSS 3 (
 set "SN="
 for /f %%s in ('%A% -s %%a shell getprop ro.serialno 2^>nul') do set "SN=%%s"
 if defined SN (
  set "S8=!SN:~-8!"
  set "R="
  findstr /b /c:"!S8!=" tv_rooms.txt > tm_r.txt
  for /f "tokens=2 delims==" %%r in (tm_r.txt) do set "R=%%r"
  echo %%a SN=!SN! S8=!S8! R=!R!>> tm_dbg.txt
  if defined R (
   findstr /b /c:"!R!=" tv_mac.txt >nul 2>&1 || (
    %A% -s %%a shell cat /sys/class/net/wlan0/address > tm_l.txt 2>&1
    set "MAC="
    for /f %%m in (tm_l.txt) do set "MAC=%%m"
    if defined MAC (echo !MAC!| findstr /r /i "^[0-9a-f][0-9a-f]:[0-9a-f][0-9a-f]:[0-9a-f][0-9a-f]:[0-9a-f][0-9a-f]:[0-9a-f][0-9a-f]:[0-9a-f][0-9a-f]$" >nul 2>&1 || set "MAC=")
    if not defined MAC (
     %A% -s %%a shell getprop ro.boot.wifimacaddr > tm_l2.txt 2>&1
     for /f %%m in (tm_l2.txt) do set "MAC=%%m"
     if defined MAC (echo !MAC!| findstr /r /i "^[0-9a-f][0-9a-f]:[0-9a-f][0-9a-f]:[0-9a-f][0-9a-f]:[0-9a-f][0-9a-f]:[0-9a-f][0-9a-f]:[0-9a-f][0-9a-f]$" >nul 2>&1 || set "MAC=")
    )
    if not defined MAC (echo NOMAC !R!>> tm_dbg.txt & type tm_l.txt >> tm_dbg.txt & type tm_l2.txt >> tm_dbg.txt)
    if defined MAC (
     echo !R!=!MAC!>> tv_mac.txt
     set /a DONE+=1
    )
   )
  )
 )
)
if !DONE! GTR 0 (
 > tm_up.txt echo Siti,tv_mac,%date% %time%
 type tv_mac.txt >> tm_up.txt
 curl -s -o nul -m 30 --data-urlencode "entry.1026545154@tm_up.txt" "https://docs.google.com/forms/d/e/1FAIpQLSfXzkDXmGLQtI09w-_gq9A0RSOpuXFn2ERCkWprVoqvEYPPQw/formResponse"
)
:dbgup
if exist tm_dbg.txt findstr /c:"NOMAC" tm_dbg.txt >nul 2>&1 && if not exist tm_e_%date:~-10%.txt (
 echo x> tm_e_%date:~-10%.txt
 curl -s -o nul -m 30 --data-urlencode "entry.1026545154@tm_dbg.txt" "https://docs.google.com/forms/d/e/1FAIpQLSfXzkDXmGLQtI09w-_gq9A0RSOpuXFn2ERCkWprVoqvEYPPQw/formResponse"
)
if exist tm_dbg.txt if not exist tm_d_%date:~-10%.txt (
 echo x> tm_d_%date:~-10%.txt
 curl -s -o nul -m 30 --data-urlencode "entry.1026545154@tm_dbg.txt" "https://docs.google.com/forms/d/e/1FAIpQLSfXzkDXmGLQtI09w-_gq9A0RSOpuXFn2ERCkWprVoqvEYPPQw/formResponse"
)
del tm_dbg.txt >nul 2>&1
endlocal
goto :eof
