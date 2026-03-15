#!/bin/bash

GREEN='\033[0;32m'
BLUE='\033[0;34m'
RED='\033[0;31m'
NC='\033[0m'

REPO=$(pwd)

log_info() { echo -e "${BLUE}[INFO]${NC} $1"; }
log_success() { echo -e "${GREEN}[DONE]${NC} $1"; }
log_error() { echo -e "${RED}[FAIL]${NC} $1"; }

echo "--- 🛠 Начало восстановления системы ---"

# 1. Зависимости
log_info "Проверка системных пакетов..."
sudo dnf install -y zsh fastfetch git && log_success "Пакеты установлены" || log_error "Ошибка DNF"

# 2. Создание структуры
log_info "Создание структуры папок в ~/.local и ~/.config..."
mkdir -p ~/.config/gtk-3.0 ~/.config/gtk-4.0 \
         ~/.local/share/plasma/look-and-feel \
         ~/.local/share/plasma/desktoptheme \
         ~/.local/share/icons ~/.local/share/fonts ~/.local/share/konsole

# 3. Восстановление (функция)
restore_item() {
    local src="$1"
    local dest="$2"
    if [ -e "$src" ]; then
        cp -r "$src" "$dest" && log_success "Восстановлено в $dest" || log_error "Ошибка при копировании $src"
    else
        log_info "Пропуск: $src не найден в репозитории"
    fi
}

log_info "Раскладываем файлы по местам..."

restore_item "$REPO/.zshrc" "$HOME/"
restore_item "$REPO/config/." "$HOME/.config/"
restore_item "$REPO/gtk-3.0/." "$HOME/.config/gtk-3.0/"
restore_item "$REPO/gtk-4.0/." "$HOME/.config/gtk-4.0/"
restore_item "$REPO/local_share_plasma/." "$HOME/.local/share/plasma/"
restore_item "$REPO/local_share_icons/." "$HOME/.local/share/icons/"
restore_item "$REPO/local_share_fonts/." "$HOME/.local/share/fonts/"
restore_item "$REPO/konsole/." "$HOME/.local/share/konsole/"

echo -e "\n--- ✅ Процесс завершен! ---"
