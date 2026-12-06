@echo off
rem Komanda dlya TV Siti Centra. Menyaetsya - vypolnyaetsya odin raz. Versiya: 67
rem v67 (06.12.2026): model/proshivka TV (CHiQ) dlya instrukcii sbrosa TV 14. Tolko chtenie.
setlocal enabledelayedexpansion
cd /d C:\hoteltv
set "A=platform-tools\adb.exe"
set "F=https://docs.google.com/forms/d/e/1FAIpQLSfXzkDXmGLQtI09w-_gq9A0RSOpuXFn2ERCkWprVoqvEYPPQw/formResponse"
echo city model %date% %time% > md.txt
set "N=0"
for /f "skip=1 tokens=1,2" %%a in ('%A% devices') do if "%%b"=="device" if !N! LSS 3 (
 set /a N+=1
 start "" /b cmd /c "%A% -s %%a shell getprop ro.product.brand > md_!N!a.txt & %A% -s %%a shell getprop ro.product.model >> md_!N!a.txt & %A% -s %%a shell getprop ro.product.name >> md_!N!a.txt & %A% -s %%a shell getprop ro.build.display.id >> md_!N!a.txt & %A% -s %%a shell getprop ro.build.version.release >> md_!N!a.txt & %A% -s %%a shell getprop ro.product.manufacturer >> md_!N!a.txt & %A% -s %%a shell getprop ro.build.fingerprint >> md_!N!a.txt"
)
ping -n 12 127.0.0.1 >nul
for /l %%i in (1,1,3) do if exist md_%%ia.txt (echo --- %%i >> md.txt & type md_%%ia.txt >> md.txt)
curl -s --max-time 30 -o nul --data-urlencode "entry.1026545154@md.txt" "%F%"
endlocal
goto :eof
