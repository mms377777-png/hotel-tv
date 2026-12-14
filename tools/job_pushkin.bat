@echo off
rem Komanda dlya stoyki Pushkina. Menyaetsya - vypolnyaetsya odin raz. Versiya: 52
rem v52 (15.12.2026, podchat "Zamki"): diagnostika enkodera (oshibka 100 v 1S 09:06): processy LC/mstsc, COM-porty. Tolko chtenie. Zhurnal "Pushkin;zamki_diag2". TV ne trogaet.
cd /d C:\hoteltv
curl -sfL -o zamki_diag2.ps1 https://raw.githubusercontent.com/mms377777-png/hotel-tv/main/tools/zamki_diag2.ps1
powershell -NoProfile -ExecutionPolicy Bypass -File C:\hoteltv\zamki_diag2.ps1 Pushkin
goto :eof
