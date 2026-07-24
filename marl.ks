lang en_US.UTF-8
keyboard us
timezone America/Chicago --utc

selinux --enforcing
firewall --enabled

zerombr
clearpart --all --initlabel
autopart --type=plain

bootloader --timeout=5

network --bootproto=dhcp --activate

rootpw --lock
user --name=liveuser --groups=wheel --plaintext --password=liveuser

services --enabled=NetworkManager,seatd,bluetooth

%packages
@core
NetworkManager
seatd
bluez
git
curl
unzip
dnf-plugins-core
-fedora-release-kde
%end

%post --erroronfail --log=/root/post-install.log

# Enable COPRs (mirrors setup.sh)
dnf copr enable -y ashbuk/Hyprland-Fedora
dnf copr enable -y errornointernet/quickshell

# Core Hyprland install, split to avoid the version-pin conflict
# we hit repeatedly with xdg-desktop-portal-hyprland
dnf install -y hyprland
dnf install -y xdg-desktop-portal-hyprland

# Rest of the stack
dnf install -y \
    kitty swaybg hypridle hyprlock quickshell \
    qt6-qtsvg qt6-qtimageformats qt6-qtmultimedia qt6-qt5compat \
    pipewire-utils NetworkManager-wifi lm_sensors \
    grim slurp wl-clipboard cliphist glib2

# Clone your dotfiles as liveuser and symlink configs
runuser -l liveuser -c '
    git clone https://github.com/FunnyGuy9796/marl-linux.git ~/marl
    mkdir -p ~/.config/hypr ~/.config/quickshell
    ln -sf ~/marl/hypr/hyprland.lua ~/.config/hypr/hyprland.lua
    ln -sf ~/marl/hypr/hyprlock.conf ~/.config/hypr/hyprlock.conf
    ln -sf ~/marl/hypr/hypridle.conf ~/.config/hypr/hypridle.conf
    ln -sf ~/marl/hypr/wallpaper.jpg ~/.config/hypr/wallpaper.jpg
    ln -sf ~/marl/quickshell/shell.qml ~/.config/quickshell/shell.qml
'

# TTY auto-start, same snippet as setup.sh
cat >> /home/liveuser/.bash_profile << 'PROFILE'
if [ -z "$WAYLAND_DISPLAY" ] && [ "$(tty)" = "/dev/tty1" ]; then
    exec start-hyprland
fi
PROFILE
chown liveuser:liveuser /home/liveuser/.bash_profile

usermod -aG seat liveuser

systemctl set-default multi-user.target

%end

reboot
