@echo off
rem Komanda dlya TV Siti Centra. Menyaetsya - vypolnyaetsya odin raz. Versiya: 32
rem v32 (02.12.2026): PROBA imeni gostya po lichnomu klyuchu: 1) servernye testy (bez klyucha/chuzhoy klyuch/svoy klyuch - tolko razmery otvetov, klyuchi i imena ne pechataem); 2) odin SVOBODNYJ TV: ustanovka probnogo APK (ne latest), klyuch v files/tv_key.txt.
setlocal enabledelayedexpansion
cd /d C:\hoteltv
set "A=platform-tools\adb.exe"
set "URL=" & set "KEY="
for /f "usebackq tokens=1,* delims==" %%a in ("guests.cfg") do (
  if "%%a"=="url" set "URL=%%b"
  if "%%a"=="key" set "KEY=%%b"
)
set "KEY=!KEY: =!"
set "FREE=" & set "FS=" & set "OCC="
(
echo city tvname-proba %date% %time%
for /f "usebackq tokens=1-4 delims=	" %%r in ("tvmap.txt") do (
  if "%%u"=="0" if not defined FREE (
    curl -sL --max-time 20 -G -o fr.txt "!URL!" --data-urlencode "a=tvguest" --data-urlencode "h=city" --data-urlencode "k=hk1" --data-urlencode "r=%%r"
    set "ANS="
    set /p ANS=<fr.txt
    if "!ANS!"=="-" (set "FREE=%%r" & set "FS=%%s")
  )
  if "%%u"=="1" if not defined OCC set "OCC=%%r"
)
echo svobodnyj TV: !FREE! ustrojstvo: !FS!  zanyatyj nomer dlya testov: !OCC!
if defined OCC (
  curl -sL --max-time 20 -G -o ko.txt "!URL!" --data-urlencode "a=tvkey" --data-urlencode "h=city" --data-urlencode "r=!OCC!" --data-urlencode "k=!KEY!"
  for %%f in (ko.txt) do echo T0 klyuch zanyatogo nomera: razmer %%~zf
  set "KO="
  set /p KO=<ko.txt
  curl -sL --max-time 20 -G -o t1.txt "!URL!" --data-urlencode "a=tvname" --data-urlencode "h=city" --data-urlencode "r=!OCC!" --data-urlencode "k="
  for %%f in (t1.txt) do echo T1 bez klyucha: razmer %%~zf
  curl -sL --max-time 20 -G -o t2.txt "!URL!" --data-urlencode "a=tvname" --data-urlencode "h=city" --data-urlencode "r=!OCC!" --data-urlencode "k=000000000000000000000000"
  for %%f in (t2.txt) do echo T2 neverny klyuch: razmer %%~zf
  curl -sL --max-time 20 -G -o t3.txt "!URL!" --data-urlencode "a=tvname" --data-urlencode "h=city" --data-urlencode "r=!OCC!" --data-urlencode "k=!KO!"
  for %%f in (t3.txt) do echo T3 svoy klyuch: razmer %%~zf
  if defined FREE (
    curl -sL --max-time 20 -G -o t4.txt "!URL!" --data-urlencode "a=tvname" --data-urlencode "h=city" --data-urlencode "r=!FREE!" --data-urlencode "k=!KO!"
    for %%f in (t4.txt) do echo T4 klyuch zanyatogo nomera k svobodnomu: razmer %%~zf
    curl -sL --max-time 20 -G -o t5.txt "!URL!" --data-urlencode "a=tvname" --data-urlencode "h=city" --data-urlencode "r=!OCC!" --data-urlencode "k=!KEY!"
    for %%f in (t5.txt) do echo T5 obshchiy GUESTS_KEY vmesto klyucha TV: razmer %%~zf
  )
)
if defined FREE if defined FS (
  curl -sL --max-time 20 -G -o tvk.txt "!URL!" --data-urlencode "a=tvkey" --data-urlencode "h=city" --data-urlencode "r=!FREE!" --data-urlencode "k=!KEY!"
  for %%f in (tvk.txt) do echo klyuch svobodnogo TV: razmer %%~zf
  curl -sfL --max-time 60 -o probe.apk https://github.com/mms377777-png/hotel-tv/releases/download/probe/hotel-tv.apk
  for %%f in (probe.apk) do echo probe.apk razmer %%~zf
  %A% -s !FS! install -r probe.apk
  %A% -s !FS! push tvk.txt /data/local/tmp/tv_key.txt
  %A% -s !FS! shell "run-as ru.hotelkms.tv cp /data/local/tmp/tv_key.txt files/tv_key.txt; rm /data/local/tmp/tv_key.txt; ls -l files/tv_key.txt | cut -c1-40"
  %A% -s !FS! shell "dumpsys package ru.hotelkms.tv | grep versionName"
  %A% -s !FS! shell "dumpsys window | grep -E 'mCurrentFocus' | head -1"
)
echo ===== END
) > tp.txt 2>&1
curl -s -o nul --data-urlencode "entry.1026545154@tp.txt" "https://docs.google.com/forms/d/e/1FAIpQLSfXzkDXmGLQtI09w-_gq9A0RSOpuXFn2ERCkWprVoqvEYPPQw/formResponse"
del tvk.txt ko.txt 2>nul
endlocal
goto :eof
