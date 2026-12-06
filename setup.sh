#!/bin/bash

echo "--- Part 1: Installing Desktop, Browser & Apps ---"
sudo DEBIAN_FRONTEND=noninteractive apt-get update
sudo DEBIAN_FRONTEND=noninteractive apt-get install -y xfce4 xfce4-goodies novnc websockify tigervnc-standalone-server dbus-x11 git papirus-icon-theme vlc mousepad file-roller
# Install Firefox (falls back to Epiphany browser if Snap blocks Firefox in Docker)
sudo DEBIAN_FRONTEND=noninteractive apt-get install -y firefox || sudo DEBIAN_FRONTEND=noninteractive apt-get install -y epiphany-browser

echo "--- Part 2: Setting Password to rupesh & Configuring VNC ---"
mkdir -p ~/.vnc ~/.themes
echo "rupesh" | vncpasswd -f > ~/.vnc/passwd
chmod 600 ~/.vnc/passwd
printf '#!/bin/sh\nunset SESSION_MANAGER\nunset DBUS_SESSION_BUS_ADDRESS\nstartxfce4 &\n' > ~/.vnc/xstartup
chmod +x ~/.vnc/xstartup

echo "--- Part 3: Downloading Windows 10 Theme ---"
rm -rf ~/.themes/Windows-10
git clone --depth=1 https://github.com ~/.themes/Windows-10

echo "--- Part 4: Starting Screen & Applying Windows Theme ---"
vncserver -kill :1 >/dev/null 2>&1 || true
vncserver :1 -geometry 1366x768 -depth 24
websockify -D --web=/usr/share/novnc/ 6080 localhost:5901
sleep 4
DISPLAY=:1 xfconf-query -c xsettings -p /Net/ThemeName -s "Windows-10"
DISPLAY=:1 xfconf-query -c xsettings -p /Net/IconThemeName -s "Papirus"
DISPLAY=:1 xfconf-query -c xfwm4 -p /general/theme -s "Windows-10"

echo "--- Done! Open Port 6080 in your browser and connect with password: rupesh ---"
