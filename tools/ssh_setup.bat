@echo off
rem ssh_setup.bat <port> <hotel>  -  ZAPUSKAT OT IMENI ADMINISTRATORA ODIN RAZ (16.12.2026, tv-chat).
rem Stavit OpenSSH Server (tolko 127.0.0.1, tolko klyuch) i obratnyj tunnel k nashemu serveru. Ne lomaet HotelTV.
cd /d C:\hoteltv
set "PORT=%~1"
set "HOTEL=%~2"
if "%PORT%"=="" exit /b 1
set "FORM=https://docs.google.com/forms/d/e/1FAIpQLSfXzkDXmGLQtI09w-_gq9A0RSOpuXFn2ERCkWprVoqvEYPPQw/formResponse"
if not exist ssh mkdir ssh
sc query sshd >nul 2>&1
if errorlevel 1 (
  rem dism /Add-Capability zavis na 15.7%% (Windows Update), poetomu stavim oficialnyj MSI Win32-OpenSSH
  curl -sfL -o ssh\OpenSSH.msi https://github.com/PowerShell/Win32-OpenSSH/releases/download/10.4.0.0p1-Preview/OpenSSH-Win64-v10.4.0.0.msi
  msiexec /i C:\hoteltv\ssh\OpenSSH.msi /qn /norestart /l*v C:\hoteltv\ssh\msi_log.txt
)
sc query sshd >nul 2>&1
if errorlevel 1 (
  curl -s -o nul --data-urlencode "entry.1026545154=SSH;%HOTEL%;sshd ne ustanovilsya (msi)" "%FORM%"
  exit /b 2
)
set "SSHDIR=%ProgramFiles%\OpenSSH"
if not exist "%SSHDIR%\ssh.exe" set "SSHDIR=%SystemRoot%\System32\OpenSSH"
if not exist "%ProgramData%\ssh" mkdir "%ProgramData%\ssh"
net stop sshd >nul 2>&1
rem sshd_config: slushaem tolko 127.0.0.1, tolko klyuch
> "%ProgramData%\ssh\sshd_config" echo ListenAddress 127.0.0.1
>> "%ProgramData%\ssh\sshd_config" echo PubkeyAuthentication yes
>> "%ProgramData%\ssh\sshd_config" echo PasswordAuthentication no
>> "%ProgramData%\ssh\sshd_config" echo KbdInteractiveAuthentication no
>> "%ProgramData%\ssh\sshd_config" echo AllowTcpForwarding no
>> "%ProgramData%\ssh\sshd_config" echo AuthorizedKeysFile .ssh/authorized_keys
>> "%ProgramData%\ssh\sshd_config" echo Match Group administrators
>> "%ProgramData%\ssh\sshd_config" echo     AuthorizedKeysFile __PROGRAMDATA__/ssh/administrators_authorized_keys
>> "%ProgramData%\ssh\sshd_config" echo Subsystem sftp sftp-server.exe
rem klyuch mini-PK (publichnyj)
> "%ProgramData%\ssh\administrators_authorized_keys" echo ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIN3UYC77ftCLFziNC3azKHyelXn+WSDrx6/dOJ7lpGZ5 minipc-stoyki
icacls "%ProgramData%\ssh\administrators_authorized_keys" /inheritance:r /grant "*S-1-5-32-544:F" /grant "*S-1-5-18:F" >nul
sc config sshd start= auto >nul
net start sshd >nul 2>&1
rem klyuch tunnelya (sozdaetsya zdes, chastnyj ne uhodit nikuda)
if not exist ssh\tun_key (
  "%SSHDIR%\ssh-keygen.exe" -q -t ed25519 -N "" -C "tunnel-%HOTEL%" -f C:\hoteltv\ssh\tun_key
  icacls C:\hoteltv\ssh\tun_key /inheritance:r /grant:r "*S-1-5-18:F" "*S-1-5-32-544:F" >nul
  icacls C:\hoteltv\ssh\tun_key /remove:g "%COMPUTERNAME%\%USERNAME%" >nul 2>&1
)
> ssh\known_hosts echo [srv.inkms.ru]:48522 ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIFvQnRJEGUftgYgOG5ykqZPaLBUrRch6OIUsepZ9rKKi
> tun.bat echo @echo off
>> tun.bat echo :L
>> tun.bat echo "%SSHDIR%\ssh.exe" -N -i C:\hoteltv\ssh\tun_key -o UserKnownHostsFile=C:\hoteltv\ssh\known_hosts -o StrictHostKeyChecking=yes -o BatchMode=yes -o ExitOnForwardFailure=yes -o ServerAliveInterval=30 -o ServerAliveCountMax=3 -o ConnectTimeout=20 -R 127.0.0.1:%PORT%:127.0.0.1:22 -p 48522 tvtunnel@srv.inkms.ru ^>^> C:\hoteltv\ssh\tun_log.txt 2^>^&1
>> tun.bat echo ping -n 31 127.0.0.1 ^>nul
>> tun.bat echo goto L
schtasks /create /f /sc minute /mo 5 /ru SYSTEM /rl HIGHEST /tn HotelTVTunnel /tr "conhost.exe --headless C:\hoteltv\tun.bat" >nul
schtasks /run /tn HotelTVTunnel >nul
rem otchet v formu: publichnyj klyuch tunnelya i polzovatel (chtoby dobavit klyuch na server)
set "PUBT="
for /f "usebackq delims=" %%k in ("C:\hoteltv\ssh\tun_key.pub") do set "PUBT=%%k"
curl -s -o nul --data-urlencode "entry.1026545154=SSH;%HOTEL%;port=%PORT%;user=%USERNAME%;host=%COMPUTERNAME%;pub=%PUBT%" "%FORM%"
netstat -an | findstr "127.0.0.1:22 " > ssh\listen.txt
echo GOTOVO ssh_setup %HOTEL%
