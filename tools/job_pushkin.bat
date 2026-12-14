@echo off
rem Komanda dlya stoyki Pushkina. Menyaetsya - vypolnyaetsya odin raz. Versiya: 45
rem v45 (14.12.2026, podchat "Zamki"): chtenie bazy Lock Commander (kopiya, tolko chtenie) -> zhurnal "Pushkin;zamki_db".
rem v44: opis' programmy zamkov (zamki_inv.ps1). TV ne trogaet.
cd /d C:\hoteltv
curl -sfL -o zamki_db.ps1 https://raw.githubusercontent.com/mms377777-png/hotel-tv/main/tools/zamki_db.ps1
start "hoteltv-zamki" /min powershell -NoProfile -NonInteractive -ExecutionPolicy Bypass -File C:\hoteltv\zamki_db.ps1 Pushkin
goto :eof
