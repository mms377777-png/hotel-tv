@echo off
rem Komanda dlya stoyki Pushkina. Menyaetsya - vypolnyaetsya odin raz. Versiya: 46
rem v46 (14.12.2026, podchat "Zamki"): kak stoyka vhodit na server 1S (fayly .rdp, politiki), svoboden li COM3 enkodera. Tolko chtenie.
rem v45: baza Lock Commander; v44: opis' programmy zamkov. TV ne trogaet.
cd /d C:\hoteltv
curl -sfL -o zamki_rdp.ps1 https://raw.githubusercontent.com/mms377777-png/hotel-tv/main/tools/zamki_rdp.ps1
start "hoteltv-zamki" /min powershell -NoProfile -NonInteractive -ExecutionPolicy Bypass -File C:\hoteltv\zamki_rdp.ps1 Pushkin
goto :eof
