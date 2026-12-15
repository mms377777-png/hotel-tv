@echo off
rem Komanda dlya stoyki Pushkina. Menyaetsya - vypolnyaetsya odin raz. Versiya: 54
rem v54 (15.12.2026, podchat "Zamki"): diagnostika enkodera posle oshibki 100 (tolko chtenie). Zhurnal "Pushkin;zamki_diag2".
cd /d C:\hoteltv
curl -sfL -o zamki_diag2.ps1 https://raw.githubusercontent.com/mms377777-png/hotel-tv/main/tools/zamki_diag2.ps1
powershell -NoProfile -ExecutionPolicy Bypass -File C:\hoteltv\zamki_diag2.ps1 Pushkin
goto :eof
