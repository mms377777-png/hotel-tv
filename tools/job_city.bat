@echo off
rem Komanda dlya TV Siti Centra. Menyaetsya - vypolnyaetsya odin raz. Versiya: 42
rem v42 (02.12.2026): vklyuchaem rezhim ASK: every_city s 9:00 do 20:00 derzhit podklyuchenie tolko k TV 1, 14, 10 (.24 .2 .19), chtoby u administratora poyavilos okno "Razreshit otladku". V 20:00 snimaetsya samo.
cd /d C:\hoteltv
echo x> ask.go
(echo city ask-mode ON %date% %time% & dir /b ask.go) > ak.txt 2>&1
curl -s --max-time 30 -o nul --data-urlencode "entry.1026545154@ak.txt" "https://docs.google.com/forms/d/e/1FAIpQLSfXzkDXmGLQtI09w-_gq9A0RSOpuXFn2ERCkWprVoqvEYPPQw/formResponse"
goto :eof
