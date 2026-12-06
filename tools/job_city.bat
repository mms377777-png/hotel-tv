@echo off
rem Komanda dlya TV Siti Centra. Menyaetsya - vypolnyaetsya odin raz. Versiya: 71
rem v68 (06.12.2026): spisok nochnoy perezagruzki nr_list.txt - pilot, odin TV (12, serijnik ...02589137). Perezagruzka stoyki: 04:00-04:59, raz v sutki, tolko esli ekran ne goritsya (nightreboot.bat).
cd /d C:\hoteltv
curl -sfL -o netspeed.bat https://raw.githubusercontent.com/mms377777-png/hotel-tv/main/tools/netspeed.bat && start "" /b cmd /c netspeed.bat
> nr_list.txt echo 02589137
curl -s --max-time 30 -o nul -d "entry.1026545154=%%D0%%A1%%D0%%B8%%D1%%82%%D0%%B8%%3B%%D1%%81%%D1%%82%%D0%%BE%%D0%%B9%%D0%%BA%%D0%%B0%%3Bnr_list+pilot+12" "https://docs.google.com/forms/d/e/1FAIpQLSfXzkDXmGLQtI09w-_gq9A0RSOpuXFn2ERCkWprVoqvEYPPQw/formResponse"
goto :eof
