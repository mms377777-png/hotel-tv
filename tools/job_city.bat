@echo off
rem Komanda dlya TV Siti Centra. Menyaetsya - vypolnyaetsya odin raz. Versiya: 46
rem v46 (02.12.2026): tolko chtenie - status avtorizacii TV (adb devices -l) i seriyniki iz mdns.
setlocal enabledelayedexpansion
cd /d C:\hoteltv
set "A=platform-tools\adb.exe"
(echo city status %date% %time%) > st.txt
start "" /b cmd /c "%A% devices -l > nd.txt 2>&1"
start "" /b cmd /c "%A% mdns services > nm.txt 2>&1"
ping -n 9 127.0.0.1 >nul
echo --- devices: >> st.txt
type nd.txt >> st.txt
echo --- mdns: >> st.txt
type nm.txt >> st.txt
dir /b at_done_*.txt >> st.txt 2>&1
curl -s --max-time 30 -o nul --data-urlencode "entry.1026545154@st.txt" "https://docs.google.com/forms/d/e/1FAIpQLSfXzkDXmGLQtI09w-_gq9A0RSOpuXFn2ERCkWprVoqvEYPPQw/formResponse"
endlocal
goto :eof
