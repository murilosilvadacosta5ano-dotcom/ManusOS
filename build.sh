#!/bin/bash
#===============================================================================
#  ManusOS 1.0 "Nova" - Script de Build Automatizado
#  
#  Este script gera a ISO completa do ManusOS (~2.6GB)
#  Baseado em Ubuntu 24.04 LTS (Noble Numbat)
#
#  USO: sudo ./build.sh
#===============================================================================

set -e

# Cores para output
RED='\033[0;31m'
GREEN='\033[0;32m'
BLUE='\033[0;34m'
PURPLE='\033[0;35m'
CYAN='\033[0;36m'
NC='\033[0m'

# Diretórios
WORK_DIR="$(pwd)/build"
CHROOT="$WORK_DIR/chroot"
ISO_DIR="$WORK_DIR/iso"
OUTPUT="$(pwd)/ManusOS-1.0-amd64.iso"

# Banner
echo -e "${PURPLE}"
echo "  ╔══════════════════════════════════════════════════╗"
echo "  ║          ManusOS 1.0 \"Nova\" - Builder           ║"
echo "  ║      Sistema Operacional Linux Customizado       ║"
echo "  ╚══════════════════════════════════════════════════╝"
echo -e "${NC}"

# Verificar se é root
if [ "$EUID" -ne 0 ]; then
    echo -e "${RED}[ERRO] Execute como root: sudo ./build.sh${NC}"
    exit 1
fi

# Verificar dependências
echo -e "${BLUE}[1/8] Verificando e instalando dependências...${NC}"
apt-get update -qq
apt-get install -y -qq debootstrap squashfs-tools xorriso grub-pc-bin \
    grub-efi-amd64-bin mtools dosfstools python3 python3-pil

echo -e "${GREEN}  ✓ Dependências instaladas${NC}"

# Limpar build anterior
if [ -d "$WORK_DIR" ]; then
    echo -e "${BLUE}[*] Removendo build anterior...${NC}"
    umount -lf $CHROOT/dev/pts 2>/dev/null || true
    umount -lf $CHROOT/dev 2>/dev/null || true
    umount -lf $CHROOT/proc 2>/dev/null || true
    umount -lf $CHROOT/sys 2>/dev/null || true
    rm -rf "$WORK_DIR"
fi

mkdir -p "$WORK_DIR"

# Criar sistema base
echo -e "${BLUE}[2/8] Criando sistema base (debootstrap)... Isso leva ~5 min${NC}"
debootstrap --arch=amd64 --variant=minbase noble "$CHROOT" http://archive.ubuntu.com/ubuntu/
echo -e "${GREEN}  ✓ Sistema base criado${NC}"

# Montar filesystems
echo -e "${BLUE}[3/8] Montando filesystems para chroot...${NC}"
mount --bind /dev "$CHROOT/dev"
mount --bind /dev/pts "$CHROOT/dev/pts"
mount -t proc proc "$CHROOT/proc"
mount -t sysfs sysfs "$CHROOT/sys"
cp /etc/resolv.conf "$CHROOT/etc/resolv.conf"
echo -e "${GREEN}  ✓ Filesystems montados${NC}"

# Copiar script de setup para dentro do chroot
echo -e "${BLUE}[4/8] Instalando pacotes dentro do sistema (~15-30 min)...${NC}"
cp scripts/chroot_setup.sh "$CHROOT/tmp/setup.sh"
chmod +x "$CHROOT/tmp/setup.sh"
chroot "$CHROOT" /tmp/setup.sh
echo -e "${GREEN}  ✓ Pacotes instalados${NC}"

# Aplicar customizações
echo -e "${BLUE}[5/8] Aplicando customizações (tema, animações, dock)...${NC}"
cp scripts/apply_customizations.sh "$CHROOT/tmp/customize.sh"
chmod +x "$CHROOT/tmp/customize.sh"
chroot "$CHROOT" /tmp/customize.sh

# Gerar wallpaper
python3 assets/gen_wallpaper.py "$CHROOT/usr/share/backgrounds/manusos/"
python3 assets/gen_plymouth.py "$CHROOT/usr/share/plymouth/themes/manus-boot/"

# Copiar configs
cp -r config/xfce4 "$CHROOT/home/manus/.config/"
cp config/picom.conf "$CHROOT/home/manus/.config/"
cp -r config/plank "$CHROOT/home/manus/.config/"
cp -r config/autostart "$CHROOT/home/manus/.config/"
cp config/terminalrc "$CHROOT/home/manus/.config/xfce4/terminal/"
cp plymouth/manus-boot.plymouth "$CHROOT/usr/share/plymouth/themes/manus-boot/"
cp plymouth/manus-boot.script "$CHROOT/usr/share/plymouth/themes/manus-boot/"
cp grub/theme.txt "$CHROOT/boot/grub/themes/manusos/" 2>/dev/null || true

# Fixar permissões
chroot "$CHROOT" chown -R manus:manus /home/manus
echo -e "${GREEN}  ✓ Customizações aplicadas${NC}"

# Desmontar
echo -e "${BLUE}[6/8] Preparando para gerar ISO...${NC}"
umount "$CHROOT/dev/pts"
umount "$CHROOT/dev"
umount "$CHROOT/proc"
umount "$CHROOT/sys"

# Criar estrutura ISO
mkdir -p "$ISO_DIR"/{casper,isolinux,boot/grub,EFI/boot,.disk}

# Copiar kernel
VMLINUZ=$(ls $CHROOT/boot/vmlinuz-* | head -1)
INITRD=$(ls $CHROOT/boot/initrd.img-* | head -1)
cp "$VMLINUZ" "$ISO_DIR/casper/vmlinuz"
cp "$INITRD" "$ISO_DIR/casper/initrd"

# Criar squashfs
echo -e "${BLUE}[7/8] Comprimindo filesystem (squashfs)... Isso leva ~10 min${NC}"
mksquashfs "$CHROOT" "$ISO_DIR/casper/filesystem.squashfs" \
    -comp xz -e boot -noappend

# Manifest e info
chroot "$CHROOT" dpkg-query -W --showformat='${Package} ${Version}\n' 2>/dev/null \
    > "$ISO_DIR/casper/filesystem.manifest" || true
du -sx --block-size=1 "$CHROOT" | cut -f1 > "$ISO_DIR/casper/filesystem.size"
echo "ManusOS 1.0 \"Nova\" - Release amd64 ($(date +%Y%m%d))" > "$ISO_DIR/.disk/info"
echo "full-cd/single" > "$ISO_DIR/.disk/cd_type"

# Configurar GRUB
cp grub/grub.cfg "$ISO_DIR/boot/grub/grub.cfg"

# EFI boot
grub-mkstandalone \
    --format=x86_64-efi \
    --output="$ISO_DIR/EFI/boot/bootx64.efi" \
    --locales="" --fonts="" \
    "boot/grub/grub.cfg=$ISO_DIR/boot/grub/grub.cfg"

dd if=/dev/zero of="$ISO_DIR/efi.img" bs=1M count=10 2>/dev/null
mkfs.vfat "$ISO_DIR/efi.img"
mmd -i "$ISO_DIR/efi.img" ::/EFI
mmd -i "$ISO_DIR/efi.img" ::/EFI/boot
mcopy -i "$ISO_DIR/efi.img" "$ISO_DIR/EFI/boot/bootx64.efi" ::/EFI/boot/

# BIOS boot
grub-mkstandalone \
    --format=i386-pc \
    --output="$ISO_DIR/boot/grub/bios.img" \
    --install-modules="linux normal iso9660 biosdisk memdisk search tar ls" \
    --modules="linux normal iso9660 biosdisk search" \
    --locales="" --fonts="" \
    "boot/grub/grub.cfg=$ISO_DIR/boot/grub/grub.cfg"

cat /usr/lib/grub/i386-pc/cdboot.img "$ISO_DIR/boot/grub/bios.img" \
    > "$ISO_DIR/boot/grub/bios_boot.img"

# Gerar ISO
echo -e "${BLUE}[8/8] Gerando imagem ISO...${NC}"
cd "$ISO_DIR"
xorriso -as mkisofs \
    -iso-level 3 \
    -full-iso9660-filenames \
    -volid "MANUSOS" \
    -output "$OUTPUT" \
    -eltorito-boot boot/grub/bios_boot.img \
        -no-emul-boot \
        -boot-load-size 4 \
        -boot-info-table \
        --eltorito-catalog boot/grub/boot.cat \
    -eltorito-alt-boot \
        -e efi.img \
        -no-emul-boot \
    -isohybrid-mbr /usr/lib/grub/i386-pc/boot_hybrid.img \
    -isohybrid-gpt-basdat \
    -append_partition 2 0xef "$ISO_DIR/efi.img" \
    .

echo ""
echo -e "${GREEN}══════════════════════════════════════════════════${NC}"
echo -e "${GREEN}  ✓ ManusOS 1.0 ISO criada com sucesso!${NC}"
echo -e "${GREEN}══════════════════════════════════════════════════${NC}"
echo ""
echo -e "  Arquivo: ${CYAN}$OUTPUT${NC}"
echo -e "  Tamanho: ${CYAN}$(du -h "$OUTPUT" | cut -f1)${NC}"
echo -e "  MD5:     ${CYAN}$(md5sum "$OUTPUT" | cut -d' ' -f1)${NC}"
echo ""
echo -e "  ${PURPLE}Grave no pendrive com:${NC}"
echo -e "  ${CYAN}sudo dd if=$OUTPUT of=/dev/sdX bs=4M status=progress${NC}"
echo ""
echo -e "  Login: ${CYAN}manus / manus${NC}"
echo ""
