#!/usr/bin/env bash
set -euo pipefail
# Update and upgrade system
apk -U upgrade

# Install Desktop, VNC, and basic utility
apk add plasma-desktop-meta konsole dbus-x11 pulseaudio nano wget curl sudo adduser xdg-user-dirs tigervnc xorg pavucontrol-qt -y
kwriteconfig5 --file kscreensaverrc --group Daemon --key Autolock false
kwriteconfig5 --file kscreensaverrc --group Daemon --key Lock false
kwriteconfig5 --file kscreenlockerrc --group Daemon --key Autolock false

# Adding user and password
sudo adduser --disabled-password --gecos "alpine-kde" alpine-kde && echo 'alpine-kde:123' | chpasswd && echo 'alpine-kde ALL=(ALL:ALL) ALL' > /etc/sudoers.d/user

# Setup VNC server
# Create VNC configuration directory
mkdir -p /home/alpine-kde/.config/tigervnc

# Create VNC password file (default 1234567890)
printf "1234567890" | vncpasswd -f > /home/alpine-kde/.config/tigervnc/passwd
chmod 600 /home/alpine-kde/.config/tigervnc/passwd

# Create script for starting VNC server
echo "#!/bin/sh
export USER=alpine-kde
export HOME=/home/alpine-kde
export DISPLAY=:0
export PULSE_SERVER=127.0.0.1
dbus-launch --exit-with-session startplasma-x11 &
Xvnc -rfbauth /home/alpine-kde/.config/tigervnc/passwd -localhost no :0 &
echo 'VNC server address: 127.0.0.1:5900 Password: 1234567890'" > /usr/local/bin/startvnc

# Create script for stopping VNC server
echo '#!/bin/sh
kill -9 $(pgrep -f "Xvnc") 2>/dev/null
kill -9 $(pgrep -f "plasma") 2>/dev/null
kill -9 $(pgrep -f "kde") 2>/dev/null
rm -rf /tmp/.X0-lock
rm -rf /tmp/.X11-unix/X0' > /usr/local/bin/stopvnc

# Create script for restarting VNC server
echo '#!/bin/sh
stopvnc
startvnc' > /usr/local/bin/restartvnc

# Make it executable
cd /usr/local/bin
chmod +x startvnc
chmod +x stopvnc
chmod +x restartvnc
cd
chmod +x /home/alpine-kde/.config/tigervnc/xstartup
