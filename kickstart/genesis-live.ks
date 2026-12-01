# Experimental Live composition. Requires local reviewed RPM repo.
# No unattended disk partitioning or install-to-disk operations.
lang es_CO.UTF-8
keyboard us
timezone America/Bogota --utc
rootpw --lock
selinux --enforcing
firewall --enabled
services --enabled=NetworkManager
repo --name=fedora --metalink=https://mirrors.fedoraproject.org/metalink?repo=fedora-45&arch=x86_64
repo --name=updates --metalink=https://mirrors.fedoraproject.org/metalink?repo=updates-released-f45&arch=x86_64
repo --name=lucasta-reviewed --baseurl=file:///reviewed-rpms
%packages
@core
kernel
dracut-live
systemd
NetworkManager
linux-firmware
mesa-dri-drivers
mesa-vulkan-drivers
pipewire
pipewire-pulseaudio
wireplumber
dbus
polkit
sddm
hyprland
hyprland-guiutils
xdg-desktop-portal-gtk
quickshell
xdg-desktop-portal-hyprland
xdg-desktop-portal
lucasta-desktop
kitty
dolphin
qt6-qtwayland
qt6-qtdeclarative
qt6-qtshadertools
qt6-qtmultimedia
qt6-qtsvg
fontconfig
dejavu-sans-fonts
papirus-icon-theme
grim
slurp
wl-clipboard
libnotify
%end
%post --erroronfail
# Live session settings only; no installation or disk writes on boot.
useradd -m -s /bin/bash liveuser
install -d -m 0755 /etc/sddm.conf.d
cat > /etc/sddm.conf.d/90-lucasta-live.conf <<'EOF'
[Autologin]
User=liveuser
Session=lucasta.desktop
Relogin=false
EOF
systemctl enable sddm.service
systemctl set-default graphical.target
%end
