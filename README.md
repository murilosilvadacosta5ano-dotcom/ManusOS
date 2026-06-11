# ManusOS 1.0 "Nova"

<p align="center">
  <strong>Sistema Operacional Linux Customizado</strong><br>
  Desktop moderno com animações, loja de apps, tema escuro e muito mais.
</p>

---

## O que é o ManusOS?

O **ManusOS** é uma distribuição Linux customizada baseada no **Ubuntu 24.04 LTS (Noble Numbat)** com foco em design moderno, animações fluidas e experiência de usuário completa.

### Recursos incluídos:

| Recurso | Descrição |
|---------|-----------|
| **Desktop XFCE 4** | Leve, rápido e totalmente customizado |
| **Tema Arc-Dark** | Visual escuro moderno |
| **Ícones Papirus-Dark** | Ícones vetoriais de alta qualidade |
| **Picom Compositor** | Animações, blur, sombras, cantos arredondados |
| **Plank Dock** | Dock animado estilo macOS com zoom |
| **Plymouth Boot** | Tela de boot animada com logo pulsante |
| **GRUB Customizado** | Menu de boot estilizado |
| **Loja de Apps** | GNOME Software + Flatpak (Flathub) |
| **Firefox** | Navegador web |
| **LibreOffice** | Suite de escritório completa |
| **VLC** | Player de mídia |
| **GIMP** | Editor de imagens |
| **Terminal** | Tema Catppuccin com transparência |

---

## Como Gerar a ISO

### Requisitos

- **Sistema operacional:** Ubuntu 22.04+ ou Debian 12+ (x86_64)
- **Espaço em disco:** Mínimo 15 GB livres
- **RAM:** Mínimo 2 GB
- **Internet:** Necessária para baixar pacotes
- **Permissão:** Root (sudo)

### Passo a Passo

```bash
# 1. Clone o repositório
git clone https://github.com/murilosilvadacosta5ano-dotcom/ManusOS.git

# 2. Entre no diretório
cd ManusOS

# 3. Dê permissão de execução
chmod +x build.sh

# 4. Execute o build (como root)
sudo ./build.sh
```

O processo leva entre **30 a 60 minutos** dependendo da velocidade da internet e do hardware. Ao final, o arquivo `ManusOS-1.0-amd64.iso` (~2.6 GB) será gerado na pasta do projeto.

---

## Como Gravar no Pendrive

### No Linux:
```bash
sudo dd if=ManusOS-1.0-amd64.iso of=/dev/sdX bs=4M status=progress
sync
```
> Substitua `/dev/sdX` pelo dispositivo do seu pendrive (use `lsblk` para verificar)

### No Windows:
1. Baixe o [Rufus](https://rufus.ie/) ou [Balena Etcher](https://etcher.balena.io/)
2. Selecione a ISO
3. Selecione o pendrive
4. Clique em "Iniciar"

### No Android:
1. Instale o [EtchDroid](https://play.google.com/store/apps/details?id=eu.depau.etchdroid) da Play Store
2. Conecte o pendrive via adaptador OTG
3. Abra o EtchDroid → "Write raw image or ISO"
4. Selecione a ISO e o pendrive
5. Confirme e aguarde

---

## Como Dar Boot

1. Conecte o pendrive no computador
2. Reinicie e entre na BIOS/UEFI (geralmente F2, F12, DEL ou ESC)
3. Selecione boot pelo pendrive USB
4. O menu GRUB do ManusOS aparecerá com as opções:
   - **Iniciar (Live)** - Roda sem instalar
   - **Modo Seguro** - Para hardware problemático
   - **Instalar no Disco** - Instalação permanente

---

## Credenciais

| Usuário | Senha |
|---------|-------|
| `manus` | `manus` |
| `root` | `root` |

> ⚠️ Altere as senhas após o primeiro login com `passwd`

---

## Requisitos de Hardware

| Componente | Mínimo | Recomendado |
|-----------|--------|-------------|
| CPU | 1 GHz dual-core | 2 GHz+ quad-core |
| RAM | 1 GB | 4 GB+ |
| Disco | 10 GB | 25 GB+ |
| GPU | Qualquer | Com aceleração 3D |

---

## Estrutura do Repositório

```
ManusOS/
├── build.sh                    # Script principal de build
├── scripts/
│   ├── chroot_setup.sh         # Instalação de pacotes no sistema
│   └── apply_customizations.sh # Customizações visuais
├── config/
│   ├── xfce4/                  # Configurações do desktop
│   ├── picom.conf              # Compositor (animações)
│   ├── plank/                  # Dock
│   ├── autostart/              # Apps que iniciam automaticamente
│   └── terminalrc              # Configuração do terminal
├── assets/
│   ├── gen_wallpaper.py        # Gerador de wallpaper
│   └── gen_plymouth.py         # Gerador de imagens de boot
├── plymouth/
│   ├── manus-boot.plymouth     # Tema de boot
│   └── manus-boot.script       # Animação de boot
├── grub/
│   ├── grub.cfg                # Menu de boot
│   └── theme.txt               # Tema do GRUB
└── README.md
```

---

## Personalização

Você pode modificar qualquer arquivo antes de rodar o build:

- **Mudar tema:** Edite `config/xfce4/xfconf/xfce-perchannel-xml/xsettings.xml`
- **Mudar wallpaper:** Edite `assets/gen_wallpaper.py`
- **Mudar apps instalados:** Edite `scripts/chroot_setup.sh`
- **Mudar animações:** Edite `config/picom.conf`
- **Mudar dock:** Edite `config/plank/dock1/settings`

---

## Licença

Este projeto é distribuído sob a licença MIT. Baseado em Ubuntu (Canonical Ltd.) e software livre.

---

**ManusOS 1.0 "Nova"** — Criado em Junho de 2026
