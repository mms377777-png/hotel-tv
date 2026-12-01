@echo off
rem Komanda dlya TV Siti Centra. Menyaetsya - vypolnyaetsya odin raz. Versiya: 37
rem v37 (02.12.2026): audit LAN po chastyam - kazhdaya chast otpravlyaetsya sama (v36 ne prislal nichego).
setlocal enabledelayedexpansion
cd /d C:\hoteltv
set "F=https://docs.google.com/forms/d/e/1FAIpQLSfXzkDXmGLQtI09w-_gq9A0RSOpuXFn2ERCkWprVoqvEYPPQw/formResponse"
(echo city lan1 pings %date% %time%) > p1.txt
for %%i in (1 6 12 19 22 23 58 183 249) do (echo ping 192.168.0.%%i >> p1.txt & ping -n 1 -w 700 192.168.0.%%i | findstr /i "TTL" >> p1.txt)
echo ping 8.8.8.8 >> p1.txt
ping -n 1 -w 1000 8.8.8.8 | findstr /i "TTL" >> p1.txt
curl -s --max-time 30 -o nul --data-urlencode "entry.1026545154@p1.txt" "%F%"
(echo city lan2 adapters/vpn %date% %time%) > p2.txt
ipconfig | findstr /i "adapter IPv4 Mask" >> p2.txt
tasklist | findstr /i "amnezia wireguard openvpn xray" >> p2.txt
curl -s --max-time 30 -o nul --data-urlencode "entry.1026545154@p2.txt" "%F%"
(echo city lan3 route %date% %time%) > p3.txt
route print -4 >> p3.txt 2>&1
curl -s --max-time 30 -o nul --data-urlencode "entry.1026545154@p3.txt" "%F%"
endlocal
goto :eof
