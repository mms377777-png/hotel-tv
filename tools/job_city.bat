@echo off
rem Komanda dlya stoyki Siti Centra. Menyaetsya - vypolnyaetsya odin raz. Versiya: 75
rem v75 (14.12.2026, podchat "Zamki"): opis' ostatkov kitayskoy programmy zamkov i enkodera, bazy, RDP (tolko chtenie) -> zhurnal "City;zamki*".
rem TV ne trogaet. Predydushchaya komanda TV - v74 (tvtable, 06.12), ona uzhe vypolnena.
cd /d C:\hoteltv
curl -sfL -o zamki_inv.ps1 https://raw.githubusercontent.com/mms377777-png/hotel-tv/main/tools/zamki_inv.ps1
curl -sfL -o zamki_db.ps1 https://raw.githubusercontent.com/mms377777-png/hotel-tv/main/tools/zamki_db.ps1
curl -sfL -o zamki_rdp.ps1 https://raw.githubusercontent.com/mms377777-png/hotel-tv/main/tools/zamki_rdp.ps1
start "hoteltv-zamki" /min cmd /c "powershell -NoProfile -NonInteractive -ExecutionPolicy Bypass -File C:\hoteltv\zamki_inv.ps1 City & powershell -NoProfile -NonInteractive -ExecutionPolicy Bypass -File C:\hoteltv\zamki_db.ps1 City & powershell -NoProfile -NonInteractive -ExecutionPolicy Bypass -File C:\hoteltv\zamki_rdp.ps1 City"
goto :eof
