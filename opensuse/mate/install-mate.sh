#!/usr/bin/env bash
set -euo pipefail

# Install Desktop, VNC, and basic utility
zypper refresh
zypper -n dup
zypper -n in -t pattern mate
zypper -n in dbus-1 xorg-x11-Xvnc xdg-user-dirs xdg-user-dirs-gtk dbus-1-daemon pulseaudio mate-media pavucontrol tigervnc wget nano curl sudo mate-terminal
rpm --import https://packages.mozilla.org/rpm/firefox/signing-key.gpg
zypper ar -G -p 1 https://packages.mozilla.org/rpm/firefox mozilla
zypper refresh

# Generate dbus machine id
dbus-uuidgen --ensure

# Adding user and password
sudo useradd -m opensuse-mate && echo 'opensuse-mate:123' | chpasswd && echo 'opensuse-mate ALL=(ALL:ALL) ALL' > /etc/sudoers.d/user

# Setup VNC server
# Create VNC configuration directory
mkdir -p /home/opensuse-mate/.config/tigervnc

# Create VNC password file (default 1234567890)
printf "1234567890" | vncpasswd -f > /home/opensuse-mate/.config/tigervnc/passwd
chmod 600 /home/opensuse-mate/.config/tigervnc/passwd

# Create script for starting VNC server
echo "#!/bin/sh
export USER=opensuse-lxqt
export HOME=/home/opensuse-mate
export DISPLAY=:0
export PULSE_SERVER=127.0.0.1
Xvnc -rfbauth /home/opensuse-mate/.config/tigervnc/passwd -localhost no :0 &
dbus-launch --exit-with-session mate-session &
echo 'VNC server address: 127.0.0.1:5900 Password: 1234567890'" > /usr/local/bin/startvnc

# Create script for stopping VNC server
echo '#!/bin/sh
kill -9 $(pgrep -f "Xvnc") 2>/dev/null
kill -9 $(pgrep -f "mate") 2>/dev/null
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
# chmod +x /home/opensuse-mate/.config/tigervnc/xstartup
