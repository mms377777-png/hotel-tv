@echo off
rem reader_push.bat <city|pushkin|vizit|zavod> (16.12.2026, podchat "Telefon"): otpravka novykh failov Reader (Downloads\reader i \snap) v bota "Pomoshnik" (a=reader).
rem Adres i klyuch - tolko iz lokalnogo C:\hoteltv\guests.cfg (url=, key=), v GitHub ne klast. Bez PowerShell. Povtorno uzhe otpravlennye (imya;data;razmer) ne shlem: reader_pushed.txt.
setlocal enabledelayedexpansion
cd /d C:\hoteltv
set "H=%1"
if "%H%"=="" exit /b
if not exist guests.cfg exit /b
set "URL=" & set "KEY="
for /f "usebackq tokens=1,* delims==" %%a in ("guests.cfg") do (
  if "%%a"=="url" set "URL=%%b"
  if "%%a"=="key" set "KEY=%%b"
)
if not defined URL exit /b
if not defined KEY exit /b
set "KEY=!KEY: =!"
set "URL=!URL: =!"
set "RD=%USERPROFILE%\Downloads\reader"
if not exist "%RD%" exit /b
if not exist reader_pushed.txt type nul > reader_pushed.txt
set "CNT=0"
set "ERR=0"
for %%f in ("%RD%\*.json") do call :one "%%f" "%%~nxf"
for %%f in ("%RD%\snap\*.json") do call :one "%%f" "snap__%%~nxf"
(echo %date% %time% H=%H% sent=!CNT! err=!ERR!)>> reader_push_log.txt
goto :eof

:one
if !CNT! GEQ 60 goto :eof
if !ERR! GEQ 3 goto :eof
findstr /x /c:"%~2;%~t1;%~z1" reader_pushed.txt >nul && goto :eof
if exist reader_resp.txt del reader_resp.txt
set "MM=" & set "TT=%~t1"
for /f "tokens=1-5 delims=.: " %%a in ("!TT!") do (set "HH=0%%d" & set "MM=%%c%%b%%a!HH:~-2!%%e")
curl -sL --max-time 90 -o reader_resp.txt "!URL!" --url-query "a=reader" --url-query "h=!H!" --url-query "k=!KEY!" --url-query "n=%~2" --url-query "m=!MM!" -H "Content-Type: text/plain; charset=utf-8" --data-binary "@%~1"
findstr /c:"\"ok\":true" reader_resp.txt >nul
if errorlevel 1 (set /a ERR+=1 & goto :eof)
(echo %~2;%~t1;%~z1)>> reader_pushed.txt
set /a CNT+=1
goto :eof
