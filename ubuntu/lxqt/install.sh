#!/usr/bin/env bash
set -euo pipefail
# Update and upgrade system
apt update && apt upgrade -y && apt autoremove -y
apt install sudo software-properties-common -y

echo 'Adding Mozilla Repository...'
wget -q https://packages.mozilla.org/apt/repo-signing-key.gpg -O- | sudo tee /etc/apt/keyrings/packages.mozilla.org.asc > /dev/null
sudo echo 'deb [signed-by=/etc/apt/keyrings/packages.mozilla.org.asc] https://packages.mozilla.org/apt mozilla main' > /etc/apt/sources.list.d/mozilla.list
sudo echo 'deb [signed-by=/etc/apt/keyrings/packages.mozilla.org.asc] https://packages.mozilla.org/apt thunderbird-deb main' > /etc/apt/sources.list.d/mozilla.list

echo 'Configuring APT Pinning...'
sudo cat <<EOF > /etc/apt/preferences.d/nativeapt
Package: *
Pin: release o=LP-PPA-mozillateam
Pin-Priority: 800

Package: *
Pin: origin packages.mozilla.org
Pin-Priority: 1001

Package: firefox
Pin: release o=Ubuntu
Pin-Priority: -1

Package: thunderbird
Pin: release o=Ubuntu
Pin-Priority: -1

Package: chromium-browser
Pin: release o=Ubuntu
Pin-Priority: -1
EOF

# Install Desktop, VNC, and basic utility
apt update && apt upgrade -y && apt install apt-transport-https gnupg lubuntu-desktop-minimal lxqt-core lxqt-config qterminal lubuntu-artwork sddm-theme-lubuntu lubuntu-default-settings dbus-x11 pulseaudio nano wget curl sudo adduser pavucontrol-qt tigervnc-standalone-server -y && apt clean

# Adding user and password
sudo adduser --disabled-password --gecos "ubuntu-lxqt" ubuntu-lxqt && echo 'ubuntu-lxqt:123' | chpasswd && echo 'ubuntu-lxqt ALL=(ALL:ALL) ALL' > /etc/sudoers.d/user

# Setup VNC server
# Create VNC configuration directory
mkdir -p /home/ubuntu-lxqt/.config/tigervnc

# Create VNC password file (default 1234567890)
printf "1234567890" | vncpasswd -f > /home/ubuntu-lxqt/.config/tigervnc/passwd
chmod 600 /home/ubuntu-lxqt/.config/tigervnc/passwd

# Create VNC startup script
echo '#!/bin/sh
xrdb $HOME/.Xresources
export PULSE_SERVER=127.0.0.1
export DISPLAY=:0
dbus-launch --exit-with-session startlxqt' > /home/ubuntu-lxqt/.config/tigervnc/xstartup

# Create script for starting VNC server
echo "#!/bin/sh
export USER=ubuntu-lxqt
export HOME=/home/ubuntu-lxqt
vncserver -name remote-desktop -localhost no :0
echo 'VNC server address: 127.0.0.1:5900 Password: 1234567890'" > /usr/local/bin/startvnc

# Create script for stopping VNC server
echo '#!/bin/sh
export USER=ubuntu-lxqt
export HOME=/home/ubuntu-lxqt
vncserver -kill :0
rm -rf /home/ubuntu-lxqt/.config/tigervnc/localhost:0.pid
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
chmod +x /home/ubuntu-lxqt/.config/tigervnc/xstartup



