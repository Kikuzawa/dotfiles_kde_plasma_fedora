#!/bin/bash

# Папка, куда ты склонировал репозиторий
REPO="$HOME/dotfiles"

echo "--- Устанавливаем зависимости ---"
sudo dnf install -y zsh fastfetch git

echo "--- Восстанавливаем структуру и файлы ---"

# Создаем папки, если их нет
mkdir -p ~/.config ~/.local/share/plasma/look-and-feel ~/.local/share/plasma/desktoptheme ~/.local/share/icons ~/.local/share/fonts ~/.local/share/konsole

# Копируем обратно
cp $REPO/.zshrc ~/
cp $REPO/config/* ~/.config/
cp -r $REPO/gtk-3.0/* ~/.config/gtk-3.0/
cp -r $REPO/gtk-4.0/* ~/.config/gtk-4.0/
cp -r $REPO/local_share_plasma/* ~/.local/share/plasma/look-and-feel/
cp -r $REPO/local_share_icons/* ~/.local/share/icons/
cp -r $REPO/local_share_fonts/* ~/.local/share/fonts/
cp -r $REPO/konsole/* ~/.local/share/konsole/

echo "--- Восстановление завершено! Перезайдите в систему (Log out/Log in) ---"
