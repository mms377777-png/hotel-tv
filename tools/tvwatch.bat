@echo off
rem tvwatch.bat (06.12.2026): TV sam o sebe soobshchaet v zhurnal (~p posle nomera = IP TV otvechaet na ping, a v mdns ego net - adb zavis): kakie TV propali iz seti (net v mdns) i kogda vernulis; otdelno TV 14 (.2): ping i port 5555, pri poyavlenii porta - adb connect. Pishet tolko pri IZMENENII. Bez PowerShell (na stoyke on zavisaet).
setlocal enabledelayedexpansion
cd /d C:\hoteltv
if not "%~1"=="" if not exist known_sn.txt type nul > known_sn.txt
if not exist known_sn.txt goto :eof
set "A=platform-tools\adb.exe"
set "F=https://docs.google.com/forms/d/e/1FAIpQLSfXzkDXmGLQtI09w-_gq9A0RSOpuXFn2ERCkWprVoqvEYPPQw/formResponse"
set "PFX=%%D0%%A1%%D0%%B8%%D1%%82%%D0%%B8%%3B%%D1%%81%%D1%%82%%D0%%BE%%D0%%B9%%D0%%BA%%D0%%B0%%3B"
set "LEARN="
if not "%~1"=="" (set "PFX=%~1" & set "LEARN=1")
if not exist tv_rooms.txt if "%~1"=="" (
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
if not exist tv_rooms.txt type nul > tv_rooms.txt
%A% mdns services > tw_m.txt 2>&1
type nul > tw_seen.txt
for /f "tokens=1" %%n in ('findstr /c:"_adb" tw_m.txt') do for /f "tokens=2 delims=-" %%s in ("%%n") do (set "Q=%%s" & echo !Q:~-8!>>tw_seen.txt)
rem zapominaem IP kazhdogo TV (iz mdns), chtoby potom proveryat ping, kogda TV propal iz mdns (ping est, adb net = TV zavis/otladka upala)
if not exist tw_ip.txt type nul > tw_ip.txt
for /f "delims=" %%L in ('findstr /c:"_adb-tls-connect" tw_m.txt') do (
 set "NM="
 set "HP="
 for %%h in (%%L) do (
  if not defined NM set "NM=%%h"
  set "HP=%%h"
 )
 for /f "tokens=2 delims=-" %%s in ("!NM!") do set "Q=%%s"
 for /f "delims=:" %%i in ("!HP!") do set "IPN=%%i"
 set "QK=!Q:~-8!"
 findstr /x /c:"!QK!=!IPN!" tw_ip.txt >nul || echo !QK!=!IPN!>> tw_ip.txt
)
if defined LEARN for /f %%s in (tw_seen.txt) do findstr /c:"%%s" known_sn.txt >nul || echo %%s>> known_sn.txt
rem esli mdns pust (stoyka sama ne vidit ni odnogo TV) - eto sboy skanirovaniya, a ne propazha vsekh TV: spisok ne publikuem
for %%z in (tw_seen.txt) do if %%~zz LSS 30 goto :chkapp
set "MISS="
set "NSEEN=0"
for /f %%k in (known_sn.txt) do (
 set "K=%%k"
 set "K8=!K:~-8!"
 findstr /c:"!K8!" tw_seen.txt >nul
 if errorlevel 1 (
  set "R=!K8!"
  findstr /b /c:"!K8!=" tv_rooms.txt > tw_r.txt
  for /f "tokens=2 delims==" %%r in (tw_r.txt) do set "R=%%r"
  set "PP="
  findstr /b /c:"!K8!=" tw_ip.txt > tw_i.txt 2>nul
  set "IPX="
  for /f "tokens=2 delims==" %%i in (tw_i.txt) do set "IPX=%%i"
  if defined IPX ping -n 1 -w 700 !IPX! | find "TTL=" >nul && set "PP=~p"
  set "MISS=!MISS!!R!!PP!+"
 )
)
set "PREV=?"
if exist tw_prev.txt set /p PREV=<tw_prev.txt
if "!MISS!"=="" set "MISS=none+"
rem filtr shuma (06.12.2026): pishem tolko dnem (9-22 po vremeni stoyki) i esli spisok ne menyalsya 2 tsikla podryad (TV na noch zasypayut)
set "T=%time: =0%"
set /a HH=1!T:~0,2!-100
set "OKH="
if !HH! GEQ 9 if !HH! LSS 22 set "OKH=1"
set "CAND=?"
if exist tw_cand.txt set /p CAND=<tw_cand.txt
(echo !MISS!)>tw_cand.txt
if defined OKH if "!MISS!"=="!CAND!" if not "!MISS!"=="!PREV!" (
 curl -s -o nul -m 20 -d "entry.1026545154=!PFX!TV+net+v+seti%%3B!MISS!" "%F%" && (echo !MISS!)>tw_prev.txt
)
:chkapp
rem prilozhenie ne zapushcheno / adb zavis: dlya TV v sostoyanii device (pidof v fone, marker END = adb otvetil)
set "NOAPP="
set "HUNG="
set "IDX=0"
for /f "skip=1 tokens=1,2" %%a in ('%A% devices') do if "%%b"=="device" (
 set /a IDX+=1
 del tw_p_!IDX!.txt >nul 2>&1
 start "" /b cmd /c "%A% -s %%a shell pidof ru.hotelkms.tv > tw_p_!IDX!.txt 2>&1 & echo END>> tw_p_!IDX!.txt"
 set "ID_!IDX!=%%a"
)
ping -n 7 127.0.0.1 >nul
for /l %%i in (1,1,!IDX!) do (
 set "PID="
 if exist tw_p_%%i.txt (
  findstr /c:"END" tw_p_%%i.txt >nul
  if errorlevel 1 (set "HUNG=!HUNG!!ID_%%i!+") else (
   findstr /r /c:"^[0-9]" tw_p_%%i.txt >nul
   if errorlevel 1 set "NOAPP=!NOAPP!!ID_%%i!+"
  )
 ) else set "HUNG=!HUNG!!ID_%%i!+"
)
set "AS=!NOAPP!/!HUNG!"
set "PA=?"
if exist tw_pa.txt set /p PA=<tw_pa.txt
set "CA=?"
if exist tw_ca.txt set /p CA=<tw_ca.txt
(echo !AS!)>tw_ca.txt
if defined OKH if "!AS!"=="!CA!" if not "!AS!"=="!PA!" (
 set "AM=!AS: =!"
 set "AM=!AM::=_!"
 curl -s -o nul -m 20 -d "entry.1026545154=!PFX!TV+app+ne+zapushcheno+%%2F+adb+zavis%%3B!AM!" "%F%" && (echo !AS!)>tw_pa.txt
)
if not "%~1"=="" goto :tvend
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
:tvend
endlocal
goto :eof
