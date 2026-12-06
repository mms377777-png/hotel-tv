@echo off
rem nightreboot.bat (06.12.2026, Siti): nochnaya perezagruzka TV iz spiska nr_list.txt (poslednie 8 znakov serijnika, po odnomu v stroke) v 04:00-04:59 po vremeni stoyki, raz v sutki, tolko esli ekran ne goritsya (mWakefulness != Awake). Rebootit ne bolee odnogo TV za zapusk. Bez PowerShell.
setlocal enabledelayedexpansion
cd /d C:\hoteltv
if not exist nr_list.txt goto :eof
set "T=%time: =0%"
if not "!T:~0,2!"=="04" goto :eof
set "A=platform-tools\adb.exe"
set "F=https://docs.google.com/forms/d/e/1FAIpQLSfXzkDXmGLQtI09w-_gq9A0RSOpuXFn2ERCkWprVoqvEYPPQw/formResponse"
set "PFX=%%D0%%A1%%D0%%B8%%D1%%82%%D0%%B8%%3B%%D1%%81%%D1%%82%%D0%%BE%%D0%%B9%%D0%%BA%%D0%%B0%%3B"
set "TD=%date%"
for /f "skip=1 tokens=1,2" %%a in ('%A% devices') do if "%%b"=="device" (
 for /f %%k in (nr_list.txt) do (
  echo %%a| findstr /c:"%%k" >nul
  if not errorlevel 1 (
   set "MK=nr_%%k.txt"
   set "DONE="
   if exist !MK! set /p DONE=<!MK!
   if not "!DONE!"=="!TD!" (
    del nr_w.txt >nul 2>&1
    start "" /b cmd /c "%A% -s %%a shell dumpsys power > nr_w.txt 2>&1 & echo END>> nr_w.txt"
    ping -n 9 127.0.0.1 >nul
    findstr /c:"END" nr_w.txt >nul
    if not errorlevel 1 (
     findstr /c:"mWakefulness=Awake" nr_w.txt >nul
     if errorlevel 1 (
      (echo !TD!)>!MK!
      start "" /b cmd /c "%A% -s %%a reboot"
      curl -s -o nul -m 20 -d "entry.1026545154=!PFX!nochnaya+perezagruzka%%3B%%k" "%F%"
      goto :done
     )
    )
   )
  )
 )
)
:done
endlocal
goto :eof
