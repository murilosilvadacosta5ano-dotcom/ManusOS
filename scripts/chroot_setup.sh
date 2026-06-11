#!/bin/bash
#===============================================================================
# ManusOS - Chroot Setup Script
# Instala kernel, desktop environment e todos os pacotes necessários
#===============================================================================

set -e
export DEBIAN_FRONTEND=noninteractive
export HOME=/root

# Configurar hostname
echo "ManusOS" > /etc/hostname
echo "127.0.0.1 localhost ManusOS" > /etc/hosts

# Configurar sources.list
cat > /etc/apt/sources.list << 'EOF'
deb http://archive.ubuntu.com/ubuntu noble main restricted universe multiverse
deb http://archive.ubuntu.com/ubuntu noble-updates main restricted universe multiverse
deb http://archive.ubuntu.com/ubuntu noble-security main restricted universe multiverse
EOF

# Atualizar
apt-get update -qq

# Instalar kernel e sistema base
apt-get install -y -qq \
    linux-image-generic \
    linux-headers-generic \
    systemd \
    systemd-sysv \
    dbus \
    network-manager \
    sudo \
    nano \
    vim \
    bash-completion \
    locales \
    console-setup \
    keyboard-configuration \
    plymouth \
    plymouth-themes \
    casper \
    lupin-casper \
    discover \
    laptop-detect \
    os-prober \
    grub-common \
    grub2-common \
    grub-efi-amd64 \
    grub-efi-amd64-bin \
    grub-pc-bin

echo "[ManusOS] Base packages installed"

# Instalar Desktop Environment XFCE + apps
apt-get install -y -qq \
    xfce4 \
    xfce4-goodies \
    xfce4-terminal \
    lightdm \
    lightdm-gtk-greeter \
    lightdm-gtk-greeter-settings \
    thunar \
    thunar-archive-plugin \
    thunar-volman \
    mousepad \
    ristretto \
    xfce4-screenshooter \
    xfce4-taskmanager \
    xfce4-whiskermenu-plugin \
    pavucontrol \
    pulseaudio \
    xfce4-pulseaudio-plugin \
    network-manager-gnome \
    firefox \
    file-roller \
    gparted \
    synaptic \
    software-properties-common \
    flatpak \
    gnome-software \
    gnome-software-plugin-flatpak \
    papirus-icon-theme \
    arc-theme \
    fonts-noto \
    fonts-noto-color-emoji \
    fonts-firacode \
    picom \
    plank \
    neofetch \
    htop \
    git \
    curl \
    wget \
    unzip \
    zip \
    p7zip-full \
    gvfs \
    gvfs-backends \
    udisks2 \
    policykit-1 \
    xdg-utils \
    xdg-user-dirs \
    alsa-utils \
    blueman \
    cups \
    system-config-printer \
    evince \
    gnome-calculator \
    gnome-disk-utility \
    transmission-gtk \
    vlc \
    gimp \
    libreoffice-calc \
    libreoffice-writer \
    libreoffice-impress

echo "[ManusOS] Desktop packages installed"

# Configurar locale
apt-get install -y -qq locales
locale-gen en_US.UTF-8 pt_BR.UTF-8
update-locale LANG=pt_BR.UTF-8

# Criar usuário
useradd -m -s /bin/bash -G sudo,audio,video,plugdev,netdev,lpadmin manus
echo "manus:manus" | chpasswd
echo "root:root" | chpasswd

# Sudo sem senha para o grupo sudo (live session)
echo "%sudo ALL=(ALL) NOPASSWD:ALL" > /etc/sudoers.d/manus

# LightDM autologin
mkdir -p /etc/lightdm/lightdm.conf.d
cat > /etc/lightdm/lightdm.conf.d/50-manus.conf << 'EOF'
[Seat:*]
autologin-user=manus
autologin-user-timeout=0
user-session=xfce
greeter-session=lightdm-gtk-greeter
EOF

# LightDM Greeter
cat > /etc/lightdm/lightdm-gtk-greeter.conf << 'EOF'
[greeter]
background=/usr/share/backgrounds/manusos/wallpaper.png
theme-name=Arc-Dark
icon-theme-name=Papirus-Dark
font-name=Noto Sans 11
xft-antialias=true
xft-dpi=96
xft-hintstyle=slight
xft-rgba=rgb
indicators=~host;~spacer;~clock;~spacer;~session;~power
clock-format=%H:%M - %d/%m/%Y
position=50%,center 50%,center
panel-position=top
screensaver-timeout=60
transition-duration=800
transition-type=ease-in-out
EOF

# Flatpak + Flathub
flatpak remote-add --if-not-exists flathub https://flathub.org/repo/flathub.flatpakrepo 2>/dev/null || true

# OS Release
cat > /etc/os-release << 'EOF'
PRETTY_NAME="ManusOS 1.0"
NAME="ManusOS"
VERSION_ID="1.0"
VERSION="1.0 (Nova)"
VERSION_CODENAME=nova
ID=manusos
ID_LIKE=ubuntu debian
HOME_URL="https://github.com/murilosilvadacosta5ano-dotcom/ManusOS"
SUPPORT_URL="https://github.com/murilosilvadacosta5ano-dotcom/ManusOS/issues"
BUG_REPORT_URL="https://github.com/murilosilvadacosta5ano-dotcom/ManusOS/issues"
UBUNTU_CODENAME=noble
EOF

cat > /etc/lsb-release << 'EOF'
DISTRIB_ID=ManusOS
DISTRIB_RELEASE=1.0
DISTRIB_CODENAME=nova
DISTRIB_DESCRIPTION="ManusOS 1.0 Nova"
EOF

# Plymouth
mkdir -p /etc/plymouth
cat > /etc/plymouth/plymouthd.conf << 'EOF'
[Daemon]
Theme=manus-boot
ShowDelay=0
DeviceTimeout=5
EOF
update-alternatives --install /usr/share/plymouth/themes/default.plymouth default.plymouth \
    /usr/share/plymouth/themes/manus-boot/manus-boot.plymouth 200 2>/dev/null || true

# GRUB
cat > /etc/default/grub << 'EOF'
GRUB_DEFAULT=0
GRUB_TIMEOUT=5
GRUB_DISTRIBUTOR="ManusOS"
GRUB_CMDLINE_LINUX_DEFAULT="quiet splash"
GRUB_CMDLINE_LINUX=""
GRUB_GFXMODE=1920x1080
GRUB_GFXPAYLOAD_LINUX=keep
EOF

# Criar diretórios do usuário
mkdir -p /home/manus/{Desktop,Documentos,Downloads,Imagens,Música,Vídeos}
mkdir -p /home/manus/.config/{xfce4/xfconf/xfce-perchannel-xml,xfce4/panel,xfce4/terminal,autostart,plank/dock1/launchers,neofetch}
mkdir -p /home/manus/.local/share/applications
mkdir -p /usr/share/backgrounds/manusos
mkdir -p /usr/share/plymouth/themes/manus-boot
mkdir -p /boot/grub/themes/manusos

# Limpar
apt-get clean
rm -rf /var/cache/apt/archives/*.deb /tmp/*

echo "[ManusOS] === CHROOT SETUP COMPLETE ==="
