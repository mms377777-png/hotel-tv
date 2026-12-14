@echo off
rem Komanda dlya stoyki Pushkina. Menyaetsya - vypolnyaetsya odin raz. Versiya: 47
rem v47 (14.12.2026, podchat "Zamki"): v Desktop\1c.rdp vklyuchit' redirectcomports:i:1 (kopiya 1c.rdp.bak_zamki) -> zhurnal "Pushkin;zamki_rdpcom".
rem Tekushchee podklyuchenie ne trogaet, srabotaet pri sleduyushchem vhode. TV ne trogaet.
cd /d C:\hoteltv
curl -sfL -o zamki_rdpcom.ps1 https://raw.githubusercontent.com/mms377777-png/hotel-tv/main/tools/zamki_rdpcom.ps1
start "hoteltv-zamki" /min powershell -NoProfile -NonInteractive -ExecutionPolicy Bypass -File C:\hoteltv\zamki_rdpcom.ps1 Pushkin
goto :eof
