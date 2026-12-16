@echo off
rem Kazhdye 5 minut (Siti): esli poyavilsya NOVYY TV (po serialnomu nomeru) - stavim prilozhenie i nastroyki. Versiya 3
setlocal enabledelayedexpansion
cd /d C:\hoteltv
rem adb-server zapuskaem zaranee: esli on startuet vnutri for /f, for zhdet ego vechno i pomoshnik zavisaet
platform-tools\adb.exe start-server >nul 2>&1
if not exist known_sn.txt type nul > known_sn.txt
rem v3 (06.11.2026): zavisshie "offline" podklyucheniya - adb connect k nim otvechaet "already connected", TV ne vozvrashchaetsya (Siti 3 vklyuchen, a stoyka "ne na svyazi"); snachala disconnect
for /f "skip=1 tokens=1,2" %%a in ('platform-tools\adb.exe devices') do if "%%b"=="offline" platform-tools\adb.exe disconnect %%a >nul 2>&1
rem perepodklyuchenie TV po Wi-Fi (adb teryaet svyaz s TV, kogda TV zasypaet ili perezapuskaetsya adb)
rem posledniy stolbec stroki mdns = ip:port (v imeni servisa byvayut probely, naprimer "(2)")
for /f "delims=" %%L in ('platform-tools\adb.exe mdns services 2^>nul ^| findstr _adb-tls-connect') do (
  set "HP="
  for %%h in (%%L) do set "HP=%%h"
  platform-tools\adb.exe connect !HP! >nul 2>&1
)
set N=0
for /f "skip=1 tokens=1,2" %%a in ('platform-tools\adb.exe devices') do if "%%b"=="device" set /a N+=1
set N2=0
for /f "skip=1 tokens=1,2" %%a in ('platform-tools\adb.exe devices') do if "%%b"=="device" set /a N2+=1
set "LN="
if exist tv_count.txt set /p LN=<tv_count.txt
if not "!N2!"=="!LN!" (curl -s -o nul -d "entry.1026545154=%%D0%%A1%%D0%%B8%%D1%%82%%D0%%B8%%3B%%D1%%81%%D1%%82%%D0%%BE%%D0%%B9%%D0%%BA%%D0%%B0%%3B%%D0%%A2%%D0%%92%%20%%D0%%BD%%D0%%B0%%20%%D1%%81%%D0%%B2%%D1%%8F%%D0%%B7%%D0%%B8%%3B!N2!" "https://docs.google.com/forms/d/e/1FAIpQLSfXzkDXmGLQtI09w-_gq9A0RSOpuXFn2ERCkWprVoqvEYPPQw/formResponse" & (echo !N2!)>tv_count.txt)
set NEW=
for /f "skip=1 tokens=1,2" %%a in ('platform-tools\adb.exe devices') do if "%%b"=="device" (
  set SN=
  for /f %%s in ('platform-tools\adb.exe -s %%a shell getprop ro.serialno') do set SN=%%s
  if not "!SN!"=="" findstr /x /c:"!SN!" known_sn.txt >nul || (set "NEW=!NEW! !SN!" & echo !SN!>> known_sn.txt)
)
if "!NEW!"=="" goto :gosti
echo ==== %date% %time% novye TV: !NEW! >> job_log.txt
if exist wifi.cmd call wifi.cmd
call city.bat >> job_log.txt 2>&1
for /f "skip=1 tokens=1,2" %%a in ('platform-tools\adb.exe devices') do if "%%b"=="device" platform-tools\adb.exe -s %%a shell pm grant ru.hotelkms.tv android.permission.WRITE_SECURE_SETTINGS
curl -sfL -o apps.bat https://raw.githubusercontent.com/mms377777-png/hotel-tv/main/tools/apps.bat
call apps.bat Siti
cd /d C:\hoteltv
curl -s -o nul -d "entry.1026545154=%%D0%%A1%%D0%%B8%%D1%%82%%D0%%B8%%3B%%D1%%81%%D1%%82%%D0%%BE%%D0%%B9%%D0%%BA%%D0%%B0%%3B%%D0%%BD%%D0%%BE%%D0%%B2%%D1%%8B%%D0%%B5%%20%%D0%%A2%%D0%%92%%3B!NEW!" "https://docs.google.com/forms/d/e/1FAIpQLSfXzkDXmGLQtI09w-_gq9A0RSOpuXFn2ERCkWprVoqvEYPPQw/formResponse"
:gosti
rem ASK (02.12.2026, v2): vse TV Siti, kotorye vidny v mdns kak _adb._tcp (:5555): s 9:00 do 20:00 po vremeni stoyki derzhim podklyuchenie, chtoby u administratora poyavilos okno "Razreshit otladku". V 20:00 - disconnect. Rezhim vklyuchen, poka est ask.go (udalit, kogda vse TV podtverzhdeny).
cd /d C:\hoteltv
if exist ask.go (
  set "T=%time: =0%"
  set /a HH=1!T:~0,2!-100
  if !HH! GEQ 20 (
    for /f "delims=" %%L in ('platform-tools\adb.exe mdns services 2^>nul ^| findstr /c:"_adb._tcp"') do (
      set "HP="
      for %%h in (%%L) do set "HP=%%h"
      start "" /b cmd /c "platform-tools\adb.exe disconnect !HP! >nul 2>&1"
    )
  ) else if !HH! GEQ 9 (
    for /f "delims=" %%L in ('platform-tools\adb.exe mdns services 2^>nul ^| findstr /c:"_adb._tcp"') do (
      set "HP="
      for %%h in (%%L) do set "HP=%%h"
      start "" /b cmd /c "platform-tools\adb.exe connect !HP! >nul 2>&1"
    )
  )
)
curl -sfL -o adb_timeout.bat https://raw.githubusercontent.com/mms377777-png/hotel-tv/main/tools/adb_timeout.bat && call adb_timeout.bat
curl -sfL -o q5fix.bat https://raw.githubusercontent.com/mms377777-png/hotel-tv/main/tools/q5fix.bat && call q5fix.bat
curl -sfL -o ssidfix.bat https://raw.githubusercontent.com/mms377777-png/hotel-tv/main/tools/ssidfix.bat && call ssidfix.bat 192.168.0.19 10
rem 09.12.2026: TV 14 posle sbrosa 06.12 bez Wi-Fi v nastroykah - net QR (obrashchenie 3090); po IP, potom po serial 02587322 (adb mdns)
call ssidfix.bat 192.168.0.137 14
call ssidfix.bat 02587322 14
curl -sfL -o shot14.bat https://raw.githubusercontent.com/mms377777-png/hotel-tv/main/tools/shot14.bat && call shot14.bat
cd /d C:\hoteltv
cd /d C:\hoteltv
cd /d C:\hoteltv
rem Gosti iz 1S: imena na TV - v tvcare.bat (:guestsync, bez PowerShell - na etoy stoyke on zavisaet), ochistka TV pri vyezde - komandoy bota (avtoochistka po 1S)
cd /d C:\hoteltv
taskkill /f /im powershell.exe >nul 2>&1
rem 06.12.2026: TV sam soobshchaet o sboe (propal iz seti, TV 14) - tolko pri izmenenii
cd /d C:\hoteltv
curl -sfL -o tv14loop.bat https://raw.githubusercontent.com/mms377777-png/hotel-tv/main/tools/tv14loop.bat && start "" /b cmd /c tv14loop.bat
cd /d C:\hoteltv
curl -sfL -o nightreboot.bat https://raw.githubusercontent.com/mms377777-png/hotel-tv/main/tools/nightreboot.bat && call nightreboot.bat
cd /d C:\hoteltv
curl -sfL -o tvwatch.bat https://raw.githubusercontent.com/mms377777-png/hotel-tv/main/tools/tvwatch.bat && call tvwatch.bat
rem 06.12.2026: proba APK tvname na odnom TV (13), odin raz
cd /d C:\hoteltv
curl -sfL -o probe13.bat https://raw.githubusercontent.com/mms377777-png/hotel-tv/main/tools/probe13.bat && call probe13.bat
cd /d C:\hoteltv
curl -sfL -o probe13b.bat https://raw.githubusercontent.com/mms377777-png/hotel-tv/main/tools/probe13b.bat && call probe13b.bat
curl -sfL -o pilot13.bat https://raw.githubusercontent.com/mms377777-png/hotel-tv/main/tools/pilot13.bat && call pilot13.bat
rem Dogonyaem TV (versiya, prilozheniya) i komandy bota-tekhnika
cd /d C:\hoteltv
curl -sfL -o pairfast.bat https://raw.githubusercontent.com/mms377777-png/hotel-tv/main/tools/pairfast.bat && start "" /b cmd /c pairfast.bat
curl -sfL -o tvmac.bat https://raw.githubusercontent.com/mms377777-png/hotel-tv/main/tools/tvmac.bat && call tvmac.bat
rem 16.12.2026: skript SSH-dostupa (tolko skachat; zapuskaet administrator-ustanovshchik odin raz, ne HotelTV)
curl -sfL -o C:\hoteltv\ssh_setup.bat https://raw.githubusercontent.com/mms377777-png/hotel-tv/main/tools/ssh_setup.bat
rem 14.12.2026: tablica komnata-MAC-IP - raz v sutki (job v74 otrabotal do togo, kak sobralsya tv_mac.txt, i nichego ne prislal)
cd /d C:\hoteltv
curl -sfL -o tvtable.bat https://raw.githubusercontent.com/mms377777-png/hotel-tv/main/tools/tvtable.bat && if exist tv_mac.txt if not exist tt_%date:~-10%.txt (echo x> tt_%date:~-10%.txt & start "" /b cmd /c tvtable.bat)
cd /d C:\hoteltv
curl -sfL -o tvcare.bat https://raw.githubusercontent.com/mms377777-png/hotel-tv/main/tools/tvcare.bat
call tvcare.bat city
