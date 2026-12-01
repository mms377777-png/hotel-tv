@echo off
rem Komanda dlya TV Siti Centra. Menyaetsya - vypolnyaetsya odin raz. Versiya: 31
rem v31 (02.12.2026): tolko chtenie - kakie TV sejchas vidny stoyke, kogda im poslan spisok gostey (guests_state), tvmap. Zadacha: imya gostya ne vidno na TV 1, 10, 14.
setlocal enabledelayedexpansion
cd /d C:\hoteltv
set "A=platform-tools\adb.exe"
(
echo city guests-audit %date% %time%
%A% devices
echo --- rooms_sn:
if exist rooms_sn.txt type rooms_sn.txt
echo --- tvmap:
if exist tvmap.txt type tvmap.txt
echo --- guests_state:
if exist guests_state dir /tw /o-d guests_state
echo ===== END
) > ga.txt 2>&1
curl -s -o nul --data-urlencode "entry.1026545154@ga.txt" "https://docs.google.com/forms/d/e/1FAIpQLSfXzkDXmGLQtI09w-_gq9A0RSOpuXFn2ERCkWprVoqvEYPPQw/formResponse"
endlocal
goto :eof
