@echo off
rem Komanda dlya TV Pushkina. Menyaetsya - vypolnyaetsya odin raz. Versiya: 43
rem v43 (02.12.2026): profilaktika - na kazhdom dostupnom TV adb_allowed_connection_time=0 (ne otzyvat avtorizaciyu stoyki cherez 7 dney). Bol'she nichego ne menyaet.
setlocal enabledelayedexpansion
cd /d C:\hoteltv
set "A=platform-tools\adb.exe"
set "OK=0" & set "ALL=0"
(
echo pushkin adb-timeout %date% %time%
for /f "skip=1 tokens=1,2" %%a in ('%A% devices') do (
  set /a ALL+=1
  if "%%b"=="device" (
    set "V="
    for /f %%s in ('%A% -s %%a shell getprop ro.serialno') do set "PSN=%%s"
    %A% -s %%a shell settings put global adb_allowed_connection_time 0
    for /f %%v in ('%A% -s %%a shell settings get global adb_allowed_connection_time') do set "V=%%v"
    echo !PSN! adb_allowed_connection_time=!V!
    if "!V!"=="0" set /a OK+=1
  ) else echo %%a %%b
)
echo ITOG: ustanovleno OK=!OK! iz ustroystv v spiske=!ALL!
) > at.txt 2>&1
curl -s --max-time 30 -o nul --data-urlencode "entry.1026545154@at.txt" "https://docs.google.com/forms/d/e/1FAIpQLSfXzkDXmGLQtI09w-_gq9A0RSOpuXFn2ERCkWprVoqvEYPPQw/formResponse"
endlocal
goto :eof
