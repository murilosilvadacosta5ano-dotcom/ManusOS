#!/bin/bash
#===============================================================================
# ManusOS - Apply Customizations
# Configura tema, ícones, bashrc, atalhos desktop
#===============================================================================

set -e

# Bashrc customizado
cat >> /home/manus/.bashrc << 'EOF'

# === ManusOS Customizations ===
PS1='\[\033[01;36m\][\[\033[01;35m\]ManusOS\[\033[01;36m\]]\[\033[00m\] \[\033[01;34m\]\w\[\033[00m\] \[\033[01;32m\]➜\[\033[00m\] '

alias update='sudo apt update && sudo apt upgrade -y'
alias install='sudo apt install'
alias remove='sudo apt remove'
alias cls='clear'

export LS_COLORS='di=1;34:ln=1;36:so=1;35:pi=33:ex=1;32:bd=1;33:cd=1;33:su=37;41:sg=30;43:tw=30;42:ow=34;42'

echo ""
echo -e "\033[1;35m  ╔══════════════════════════════════════╗"
echo -e "  ║       Bem-vindo ao ManusOS!          ║"
echo -e "  ║   Sistema Operacional Customizado    ║"
echo -e "  ╚══════════════════════════════════════╝\033[0m"
echo ""
EOF

# Desktop shortcuts
cat > /home/manus/Desktop/manusos-appstore.desktop << 'EOF'
[Desktop Entry]
Version=1.0
Type=Application
Name=ManusOS Store
GenericName=Loja de Aplicativos
Comment=Instale e gerencie aplicativos no ManusOS
Exec=gnome-software
Icon=software-store
Terminal=false
Categories=System;PackageManager;
EOF
chmod +x /home/manus/Desktop/manusos-appstore.desktop

cat > /home/manus/Desktop/firefox.desktop << 'EOF'
[Desktop Entry]
Version=1.0
Type=Application
Name=Firefox
Exec=firefox
Icon=firefox
Terminal=false
Categories=Network;WebBrowser;
EOF
chmod +x /home/manus/Desktop/firefox.desktop

cat > /home/manus/Desktop/thunar.desktop << 'EOF'
[Desktop Entry]
Version=1.0
Type=Application
Name=Arquivos
Exec=thunar
Icon=system-file-manager
Terminal=false
Categories=System;FileManager;
EOF
chmod +x /home/manus/Desktop/thunar.desktop

# Neofetch config
cat > /home/manus/.config/neofetch/config.conf << 'EOF'
print_info() {
    info title
    info underline
    info "OS" distro
    info "Host" model
    info "Kernel" kernel
    info "Uptime" uptime
    info "Packages" packages
    info "Shell" shell
    info "Resolution" resolution
    info "DE" de
    info "WM" wm
    info "Theme" theme
    info "Icons" icons
    info "Terminal" term
    info "CPU" cpu
    info "GPU" gpu
    info "Memory" memory
    info cols
}
EOF

# Fixar permissões
chown -R manus:manus /home/manus

echo "[ManusOS] Customizations applied"
