#!/usr/bin/env bash
set -euo pipefail

# Install Desktop, VNC, and basic utility
pacman -Syu --noconfirm
pacman -S --needed --noconfirm plasma-desktop dbus tigervnc wget curl sudo nano pulseaudio pavucontrol-qt xdg-user-dirs plasma-x11-session
kwriteconfig5 --file kscreensaverrc --group Daemon --key Autolock false
kwriteconfig5 --file kscreensaverrc --group Daemon --key Lock false
kwriteconfig5 --file kscreenlockerrc --group Daemon --key Autolock false

# Generate dbus machine id
dbus-uuidgen --ensure

# Adding user and password
sudo useradd -m arch-kde && echo 'arch-kde:123' | chpasswd && echo 'arch-kde ALL=(ALL:ALL) ALL' > /etc/sudoers.d/user

# Setup VNC server
# Create VNC configuration directory
mkdir -p /home/arch-kde/.config/tigervnc

# Create VNC password file (default 1234567890)
printf "1234567890" | vncpasswd -f > /home/arch-kde/.config/tigervnc/passwd
chmod 600 /home/arch-kde/.config/tigervnc/passwd

# Create script for starting VNC server
echo "#!/bin/sh
export USER=arch-kde
export HOME=/home/arch-kde
export DISPLAY=:0
export PULSE_SERVER=127.0.0.1
dbus-launch --exit-with-session startplasma-x11 &
Xvnc -rfbauth /home/arch-kde/.config/tigervnc/passwd -localhost no :0 &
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
chmod +x /home/arch-kde/.config/tigervnc/xstartup
