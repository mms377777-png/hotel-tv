@echo off
setlocal enabledelayedexpansion
rem adb_timeout.bat (02.12.2026, v2): na kazhdom dostupnom TV odin raz adb_allowed_connection_time=0. Metka at_done_<id>.txt po adresu TV.
rem Kazhdyj vyzov adb shell - v fone s ozhidaniem ~8 s (zavisshiy TV ne stopit ochered). Dlya TV s metkoj adb ne vyzyvaetsya vovse.
cd /d C:\hoteltv
set "A=platform-tools\adb.exe"
set "F=https://docs.google.com/forms/d/e/1FAIpQLSfXzkDXmGLQtI09w-_gq9A0RSOpuXFn2ERCkWprVoqvEYPPQw/formResponse"
set "N=0"
(echo adb-timeout %date% %time%) > at_out.txt
for /f "skip=1 tokens=1,2" %%a in ('%A% devices') do if "%%b"=="device" (
  set "K=%%a"
  set "K=!K::=_!"
  set "K=!K:.=_!"
  if not exist "at_done_!K!.txt" (
    del at_v.txt >nul 2>&1
    start "" /b cmd /c "%A% -s %%a shell ""settings put global adb_allowed_connection_time 0; settings get global adb_allowed_connection_time"" > at_v.txt 2>&1"
    ping -n 9 127.0.0.1 >nul
    set "V="
    if exist at_v.txt set /p V=<at_v.txt
    echo %%a adb_allowed_connection_time=!V! >> at_out.txt
    if "!V!"=="0" (echo x> "at_done_!K!.txt" & set /a N+=1)
  )
)
if not "!N!"=="0" curl -s --max-time 30 -o nul --data-urlencode "entry.1026545154@at_out.txt" "!F!"
endlocal
goto :eof
