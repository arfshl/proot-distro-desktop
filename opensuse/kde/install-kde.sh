#!/usr/bin/env bash
set -euo pipefail

# Install Desktop, VNC, and basic utility
zypper refresh
zypper -n dup
zypper -n in -t pattern kde
zypper -n in dbus-1 xorg-x11-Xvnc xdg-user-dirs dbus-1-daemon pulseaudio pavucontrol-qt tigervnc wget nano curl sudo konsole
rpm --import https://packages.mozilla.org/rpm/firefox/signing-key.gpg
zypper ar -G -p 1 https://packages.mozilla.org/rpm/firefox mozilla
zypper refresh
kwriteconfig5 --file kscreensaverrc --group Daemon --key Autolock false
kwriteconfig5 --file kscreensaverrc --group Daemon --key Lock false
kwriteconfig5 --file kscreenlockerrc --group Daemon --key Autolock false

# Generate dbus machine id
dbus-uuidgen --ensure

# Adding user and password
sudo useradd -m opensuse-kde && echo 'opensuse-kde:123' | chpasswd && echo 'opensuse-kde ALL=(ALL:ALL) ALL' > /etc/sudoers.d/user


# Setup VNC server
# Create VNC configuration directory
mkdir -p /home/opensuse-kde/.config/tigervnc

# Create VNC password file (default 1234567890)
printf "1234567890" | vncpasswd -f > /home/opensuse-kde/.config/tigervnc/passwd
chmod 600 /home/opensuse-kde/.config/tigervnc/passwd

# Create script for starting VNC server
echo "#!/bin/sh
export USER=opensuse-kde
export HOME=/home/opensuse-kde
export DISPLAY=:0
export PULSE_SERVER=127.0.0.1
dbus-launch --exit-with-session startplasma-x11 &
Xvnc -rfbauth /home/opensuse-kde/.config/tigervnc/passwd -localhost no :0 &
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
# chmod +x /home/opensuse-kde/.config/tigervnc/xstartup
