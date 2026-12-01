@echo off
rem Komanda dlya TV Siti Centra. Menyaetsya - vypolnyaetsya odin raz. Versiya: 36
rem v36 (02.12.2026): adb connect k TV ne prohodit - proveryaem set: ping TV, marshruty, AmneziaVPN, brandmauer. Tolko chtenie.
setlocal enabledelayedexpansion
cd /d C:\hoteltv
(
echo city lan-audit %date% %time%
for %%i in (1 2 6 12 19 22 23 58 183 249) do (echo ping 192.168.0.%%i & ping -n 1 -w 700 192.168.0.%%i | findstr /i "TTL Ping")
echo --- ping google dns:
ping -n 1 -w 1000 8.8.8.8 | findstr /i "TTL"
echo --- route:
route print -4
echo --- amnezia / vpn:
tasklist | findstr /i "amnezia wireguard openvpn xray"
echo --- adapters:
ipconfig | findstr /i "adapter IPv4 Mask"
echo --- firewall profile:
netsh advfirewall show currentprofile | findstr /i "State Firewall Inbound Outbound Profile"
echo ===== END
) > nl.txt 2>&1
curl -s --max-time 30 -o nul --data-urlencode "entry.1026545154@nl.txt" "https://docs.google.com/forms/d/e/1FAIpQLSfXzkDXmGLQtI09w-_gq9A0RSOpuXFn2ERCkWprVoqvEYPPQw/formResponse"
endlocal
goto :eof
