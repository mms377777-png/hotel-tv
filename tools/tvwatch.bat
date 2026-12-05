@echo off
rem tvwatch.bat (06.12.2026, Siti): TV sam o sebe soobshchaet v zhurnal: kakie TV propali iz seti (net v mdns) i kogda vernulis; otdelno TV 14 (.2): ping i port 5555, pri poyavlenii porta - adb connect. Pishet tolko pri IZMENENII. Bez PowerShell (na stoyke on zavisaet).
setlocal enabledelayedexpansion
cd /d C:\hoteltv
if not exist known_sn.txt goto :eof
set "A=platform-tools\adb.exe"
set "F=https://docs.google.com/forms/d/e/1FAIpQLSfXzkDXmGLQtI09w-_gq9A0RSOpuXFn2ERCkWprVoqvEYPPQw/formResponse"
set "PFX=%%D0%%A1%%D0%%B8%%D1%%82%%D0%%B8%%3B%%D1%%81%%D1%%82%%D0%%BE%%D0%%B9%%D0%%BA%%D0%%B0%%3B"
if not exist tv_rooms.txt (
 > tv_rooms.txt echo 02589605=1
 >> tv_rooms.txt echo 02475182=2
 >> tv_rooms.txt echo 02470755=3
 >> tv_rooms.txt echo 02591374=4
 >> tv_rooms.txt echo 02476105=5
 >> tv_rooms.txt echo 02475074=6
 >> tv_rooms.txt echo 02592489=7
 >> tv_rooms.txt echo 02589545=8
 >> tv_rooms.txt echo 02586289=9
 >> tv_rooms.txt echo 02474928=10
 >> tv_rooms.txt echo 02590411=11
 >> tv_rooms.txt echo 02589137=12
 >> tv_rooms.txt echo 02584021=13
 >> tv_rooms.txt echo 02587322=14
 >> tv_rooms.txt echo 02471426=REC
)
%A% mdns services > tw_m.txt 2>&1
type nul > tw_seen.txt
for /f "tokens=1" %%n in ('findstr /c:"_adb" tw_m.txt') do for /f "tokens=2 delims=-" %%s in ("%%n") do (set "Q=%%s" & echo !Q:~-8!>>tw_seen.txt)
set "MISS="
set "NSEEN=0"
for /f %%k in (known_sn.txt) do (
 set "K=%%k"
 set "K8=!K:~-8!"
 findstr /c:"!K8!" tw_seen.txt >nul
 if errorlevel 1 (
  set "R=!K8!"
  findstr /b /c:"!K8!=" tv_rooms.txt > tw_r.txt
  set "RL="
  set /p RL=<tw_r.txt
  if defined RL set "R=!RL:*==!"
  set "MISS=!MISS!!R!+"
 )
)
set "PREV=?"
if exist tw_prev.txt set /p PREV=<tw_prev.txt
if "!MISS!"=="" set "MISS=none+"
if not "!MISS!"=="!PREV!" (
 curl -s -o nul -m 20 -d "entry.1026545154=!PFX!TV+net+v+seti%%3B!MISS!" "%F%" && (echo !MISS!)>tw_prev.txt
)
rem TV 14 (.2)
set "S14=ping0"
ping -n 2 -w 800 192.168.0.2 | find "TTL=" >nul && set "S14=ping1"
set "T14=port0"
if "!S14!"=="ping1" (
 curl -s -o nul -m 3 --connect-timeout 2 -w "%%{time_connect}" telnet://192.168.0.2:5555 < nul > tw_t.txt 2>nul
 findstr /b /c:"0.000000" tw_t.txt >nul
 if errorlevel 1 set "T14=port1"
)
set "ST14=!S14!_!T14!"
set "P14=?"
if exist tw14_prev.txt set /p P14=<tw14_prev.txt
if not "!ST14!"=="!P14!" (
 curl -s -o nul -m 20 -d "entry.1026545154=!PFX!TV14+!ST14!" "%F%" && (echo !ST14!)>tw14_prev.txt
 if "!T14!"=="port1" start "" /b cmd /c "%A% connect 192.168.0.2:5555 > tw_c14.txt 2>&1"
)
endlocal
goto :eof
