#!/bin/bash

# --- Цвета и интерфейс ---
GREEN='\033[0;32m'
BLUE='\033[0;34m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
BOLD='\033[1m'
NC='\033[0m'

# Проверка на root
if [[ $EUID -ne 0 ]]; then
   echo -e "${RED}Запускай через sudo!${NC}"
   exit 1
fi

log_task() { echo -e "\n${BLUE}${BOLD}[INFO]${NC} ${BLUE}$1${NC}"; }
log_ok() { echo -e "${GREEN}[OK]${NC} $1"; }

ask_user() {
    echo -ne "\n${YELLOW}${BOLD}[?]${NC} ${YELLOW}$1 (y/n): ${NC}"
    read -r answer
    [[ "$answer" == "y" ]]
}

echo -e "${GREEN}===============================================${NC}"
echo -e "${GREEN}    FEDORA ULTIMATE SETUP (Final Edition)      ${NC}"
echo -e "${GREEN}===============================================${NC}"

# --- БЛОК 0: RPM FUSION (Фундамент) ---
if ask_user "Подключить репозитории RPM Fusion (Free/Non-Free)?"; then
    log_task "Подключение RPM Fusion..."
    sudo dnf install -y https://mirrors.rpmfusion.org/free/fedora/rpmfusion-free-release-$(rpm -E %fedora).noarch.rpm \
                        https://mirrors.rpmfusion.org/nonfree/fedora/rpmfusion-nonfree-release-$(rpm -E %fedora).noarch.rpm
    sudo dnf config-manager --set-enabled google-chrome
    log_ok "Репозитории подключены."
fi

# --- БЛОК 1: FIX NTFS & ВНЕШНИЕ ДИСКИ ---
if ask_user "Исправить чтение/запись NTFS и внешних дисков?"; then
    log_task "Установка драйверов NTFS и утилит монтирования..."
    sudo dnf install -y ntfs-3g ntfsprogs fuse-ntfs-3g exfat-utils fuse-exfat
    # Фикс для монтирования без запроса пароля в KDE (PolicyKit)
    log_task "Настройка PolicyKit для автоматического монтирования..."
    sudo mkdir -p /etc/polkit-1/rules.d/
    echo 'polkit.addRule(function(action, subject) {
    if ((action.id == "org.freedesktop.udisks2.filesystem-mount-system" ||
         action.id == "org.freedesktop.udisks2.filesystem-mount") &&
        subject.isInGroup("wheel")) {
        return polkit.Result.YES;
    }
});' | sudo tee /etc/polkit-1/rules.d/10-udisks2.rules
    log_ok "NTFS исправлен. Теперь диски должны монтироваться корректно."
fi

# --- БЛОК 2: KVANTUM И КАСТОМИЗАЦИЯ ---
if ask_user "Установить Kvantum (для темы Layan)?"; then
    log_task "Установка Kvantum Manager..."
    sudo dnf install -y kvantum kvantum-qt5 qt5-qtstyleplugins qt6-qtstyleplugins
    echo "QT_STYLE_OVERRIDE=kvantum" | sudo tee -a /etc/environment
    log_ok "Kvantum готов."
fi

# --- БЛОК 3: МОНТАЖ И МУЛЬТИМЕДИА (Kdenlive + VLC) ---
if ask_user "Установить Kdenlive и полный набор кодеков?"; then
    log_task "Установка Kdenlive, VLC и ffmpeg..."
    sudo dnf install -y kdenlive vlc ffmpeg ffmpeg-libs libavdevice mlt-freeworld mediainfo \
                        frei0r-plugins ladspa-swh-plugins gimp krita
    log_ok "Мультимедиа пакеты установлены."
fi

# --- БЛОК 4: NVIDIA + HYBRID (Intel Iris) ---
if ask_user "Настроить NVIDIA + Intel Iris (Hybrid Graphics)?"; then
    log_task "Установка драйверов NVIDIA..."
    sudo dnf install -y akmod-nvidia xorg-x11-drv-nvidia-cuda xorg-x11-drv-nvidia-power nvidia-settings libva-utils
    log_ok "NVIDIA настроена."
fi

# --- БЛОК 5: FEDORABLE OPTIMIZATION ---
if ask_user "Применить оптимизации (DNF, zRAM, TLP)?"; then
    log_task "Тонкая настройка системы..."
    # DNF Speedup
    sudo sed -i '/max_parallel_downloads/d; /fastestmirror/d' /etc/dnf/dnf.conf
    echo -e "max_parallel_downloads=20\nfastestmirror=True\nkeepcache=True" | sudo tee -a /etc/dnf/dnf.conf
    # zRAM & Swappiness
    sudo dnf install -y zram-generator tlp tlp-rdw
    echo -e "[zram0]\nzram-size = ram / 1.5\ncompression-algorithm = zstd" | sudo tee /etc/systemd/zram-generator.conf
    echo "vm.swappiness=10" | sudo tee /etc/sysctl.d/99-swappiness.conf
    sudo sysctl --system
    sudo systemctl enable --now tlp
    log_ok "Оптимизации применены."
fi

# --- БЛОК 6: ПЕЧАТЬ, ШРИФТЫ И ОБЛАКО ---
if ask_user "Драйверы Samsung (Splix), Шрифты и Obsidian?"; then
    sudo dnf install -y splix cups sane-backends jetbrains-mono-fonts-all cabextract dolphin-plugins
    sudo rpm -i https://downloads.sourceforge.net/project/mscorefonts2/rpms/msttcore-fonts-installer-2.6-1.noarch.rpm 2>/dev/null
    sudo usermod -aG lp,scanner $(whoami)
    sudo systemctl enable --now cups
    
    # Flatpak софт
    flatpak remote-add --if-not-exists flathub https://dl.flathub.org/repo/flathub.flatpakrepo
    flatpak install -y flathub org.libreoffice.LibreOffice org.onlyoffice.desktopeditors \
                             md.obsidian.Obsidian org.telegram.desktop com.spotify.Client \
                             com.github.tchx84.Flatseal
    log_ok "Печать и софт настроены."
fi

# --- БЛОК 7: РАЗРАБОТКА И ГЕЙМИНГ ---
if ask_user "Установить VS Code, Wine и PortProton?"; then
    sudo rpm --import https://packages.microsoft.com/keys/microsoft.asc
    echo -e "[code]\nname=Visual Studio Code\nbaseurl=https://packages.microsoft.com/yumrepos/vscode\nenabled=1\ngpgcheck=1\ngpgkey=https://packages.microsoft.com/keys/microsoft.asc" | sudo tee /etc/yum.repos.d/vscode.repo
    sudo dnf install -y code wine
    curl -i -X GET https://raw.githubusercontent.com/Castro-Fidel/PortProton_Setup/main/portproton_setup -o /tmp/portproton_setup && sh /tmp/portproton_setup
    log_ok "Среда разработки и игр готова."
fi

log_task "Финальная очистка..."
sudo dnf autoremove -y && sudo dnf clean all

echo -e "\n${GREEN}${BOLD}=== ПОЛНЫЙ ЦИКЛ ЗАВЕРШЕН! ===${NC}"
echo -e "${YELLOW}Действия после перезагрузки:${NC}"
echo -e "1. В Kvantum Manager выбери тему Layan."
echo -e "2. Запусти restore.sh для возврата кастомизации."
echo -e "3. Наслаждайся лучшей Fedora в твоей жизни!"
