#!/usr/bin/env bash
set -euo pipefail

# Update and upgrade system
apt update && apt upgrade -y && apt autoremove -y

# Install Desktop, VNC, and basic utility
apt install xfce4 xfce4-terminal dbus-x11 pulseaudio nano wget curl sudo adduser xdg-user-dirs xdg-user-dirs-gtk xfce4-whiskermenu-plugin pavucontrol tigervnc-standalone-server trisquel-wallpapers -y && apt clean

# Adding user and password
sudo adduser --disabled-password --gecos "trisquel-xfce" trisquel-xfce && echo 'trisquel-xfce:123' | chpasswd && echo 'trisquel-xfce ALL=(ALL:ALL) ALL' > /etc/sudoers.d/user

# Setup VNC server
# Create VNC configuration directory
mkdir -p /home/trisquel-xfce/.config/tigervnc

# Create VNC password file (default 1234567890)
printf "1234567890" | vncpasswd -f > /home/trisquel-xfce/.config/tigervnc/passwd
chmod 600 /home/trisquel-xfce/.config/tigervnc/passwd

# Create VNC startup script
echo '#!/bin/sh
xrdb $HOME/.Xresources
export PULSE_SERVER=127.0.0.1
export DISPLAY=:0
dbus-launch --exit-with-session startxfce4' > /home/trisquel-xfce/.config/tigervnc/xstartup

# Create script for starting VNC server
echo "#!/bin/sh
export USER=trisquel-xfce
export HOME=/home/trisquel-xfce
vncserver -name remote-desktop -localhost no :0
echo 'VNC server address: 127.0.0.1:5900 Password: 1234567890'" > /usr/local/bin/startvnc

# Create script for stopping VNC server
echo '#!/bin/sh
export USER=trisquel-xfce
export HOME=/home/trisquel-xfce
vncserver -kill :0
rm -rf /home/trisquel-xfce/.config/tigervnc/localhost:0.pid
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
chmod +x /home/trisquel-xfce/.config/tigervnc/xstartup





