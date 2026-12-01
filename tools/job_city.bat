@echo off
rem Komanda dlya TV Siti Centra. Menyaetsya - vypolnyaetsya odin raz. Versiya: 41
rem v41 (02.12.2026): tolko chtenie - sootvetstvie nomer komnaty <-> serijnik TV iz starogo job_log.txt (stroki ROOM/DUP/SKIP), known_sn.txt, rooms_sn.txt.
setlocal enabledelayedexpansion
cd /d C:\hoteltv
(echo city rooms-map %date% %time% & echo --- ROOM/DUP/SKIP iz job_log: & findstr /b /c:"---- ROOM" /c:"DUP" /c:"SKIP" job_log.txt & echo --- rooms_sn: & type rooms_sn.txt & echo --- known_sn: & type known_sn.txt) > rm.txt 2>&1
curl -s --max-time 30 -o nul --data-urlencode "entry.1026545154@rm.txt" "https://docs.google.com/forms/d/e/1FAIpQLSfXzkDXmGLQtI09w-_gq9A0RSOpuXFn2ERCkWprVoqvEYPPQw/formResponse"
endlocal
goto :eof
