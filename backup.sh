#!/bin/bash

# Цвета для логов
GREEN='\033[0;32m'
RED='\033[0;31m'
NC='\033[0m' # No Color

DOTS=$(pwd)

log_success() { echo -e "${GREEN}[OK]${NC} $1"; }
log_error() { echo -e "${RED}[ERROR]${NC} $1"; }

echo "--- 🚀 Начинаю подробный бэкап ---"

# Функция для безопасного копирования
safe_cp() {
    if [ -e "$1" ]; then
        cp -r "$1" "$2" && log_success "Скопировано: $1" || log_error "Не удалось скопировать: $1"
    else
        log_error "Файл/папка не найдены: $1"
    fi
}

# Копируем конфиги
safe_cp ~/.config/kdeglobals "$DOTS/config/"
safe_cp ~/.config/kwinrc "$DOTS/config/"
safe_cp ~/.config/plasmashellrc "$DOTS/config/"
safe_cp ~/.config/plasma-org.kde.plasma.desktop-appletsrc "$DOTS/config/"
safe_cp ~/.config/konsolerc "$DOTS/config/"
safe_cp ~/.zshrc "$DOTS/"

# Копируем ассеты
safe_cp ~/.config/gtk-3.0/ "$DOTS/gtk-3.0/"
safe_cp ~/.config/gtk-4.0/ "$DOTS/gtk-4.0/"
safe_cp ~/.local/share/plasma/look-and-feel/ "$DOTS/local_share_plasma/"
safe_cp ~/.local/share/plasma/desktoptheme/ "$DOTS/local_share_plasma/"
safe_cp ~/.local/share/icons/ "$DOTS/local_share_icons/"
safe_cp ~/.local/share/fonts/ "$DOTS/local_share_fonts/"
safe_cp ~/.local/share/konsole/ "$DOTS/konsole/"

echo -e "\n--- ✅ Бэкап завершен. Проверь логи выше. ---"
