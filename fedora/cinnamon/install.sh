# Install Desktop, VNC, and basic utility
set -euo pipefail
dnf update
dnf install https://mirrors.rpmfusion.org/free/fedora/rpmfusion-free-release-$(rpm -E %fedora).noarch.rpm https://mirrors.rpmfusion.org/nonfree/fedora/rpmfusion-nonfree-release-$(rpm -E %fedora).noarch.rpm
dnf config-manager setopt fedora-cisco-openh264.enabled=1
dnf install -y wget curl sudo nano pulseaudio pavucontrol xdg-user-dirs xdg-user-dirs-gtk tigervnc tigervnc-server rpmfusion-free-release-tainted rpmfusion-nonfree-release-tainted
dnf install -y --allowerasing --skip-broken @base-x @cinnamon-desktop-environment f$(rpm -E %fedora)-backgrounds-gnome f$(rpm -E %fedora)-backgrounds-base fedora-release-identity-cinnamon fedora-release-cinnamon
tee /etc/yum.repos.d/mozilla.repo > /dev/null << EOF
[mozilla]
name=Mozilla Packages
baseurl=https://packages.mozilla.org/rpm/firefox
enabled=1
repo_gpgcheck=0
priority=10
gpgkey=https://packages.mozilla.org/rpm/firefox/signing-key.gpg
EOF
dnf makecache --refresh

# Adding user and password
useradd -m fedora-cinnamon && echo 'fedora-cinnamon:123' | chpasswd && echo 'fedora-cinnamon ALL=(ALL:ALL) ALL' > /etc/sudoers.d/user

# Setup VNC server
# Create VNC configuration directory
mkdir -p /home/fedora-cinnamon/.config/tigervnc

# Create VNC password file (default 1234567890)
printf "1234567890" | vncpasswd -f > /home/fedora-cinnamon/.config/tigervnc/passwd
chmod 600 /home/fedora-cinnamon/.config/tigervnc/passwd

# Create script for starting VNC server
echo "#!/bin/sh
export USER=fedora-cinnamon
export HOME=/home/fedora-cinnamon
export DISPLAY=:0
export PULSE_SERVER=127.0.0.1
dbus-launch --exit-with-session cinnamon-session &
Xvnc -rfbauth /home/fedora-cinnamon/.config/tigervnc/passwd -localhost no :0 &
echo 'VNC server address: 127.0.0.1:5900 Password: 1234567890'" > /usr/local/bin/startvnc

# Create script for stopping VNC server
echo '#!/bin/sh
kill -9 $(pgrep -f "Xvnc") 2>/dev/null
kill -9 $(pgrep -f "cinnamon") 2>/dev/null
rm -rf /tmp/.X0-lock
rm -rf /tmp/.X11-unix/X0' > /usr/local/bin/stopvnc

# Create script for restarting VNC server
echo '#!/bin/sh
stopvnc
startvnc' > /usr/local/bin/restartvnc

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
chmod +x /home/fedora-cinnamon/.config/tigervnc/xstartup
