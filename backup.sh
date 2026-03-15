#!/bin/bash

# Путь к папке репозитория
DOTS="$HOME/my_dots"

echo "--- Начинаю копирование конфигов ---"

# 1. Конфиги KDE и Zsh
cp ~/.config/kdeglobals $DOTS/config/
cp ~/.config/kwinrc $DOTS/config/
cp ~/.config/plasmashellrc $DOTS/config/
cp ~/.config/plasma-org.kde.plasma.desktop-appletsrc $DOTS/config/
cp ~/.config/konsolerc $DOTS/config/
cp ~/.zshrc $DOTS/

# 2. Темы и оформление
cp -r ~/.config/gtk-3.0/* $DOTS/gtk-3.0/
cp -r ~/.config/gtk-4.0/* $DOTS/gtk-4.0/
cp -r ~/.local/share/plasma/look-and-feel/* $DOTS/local_share_plasma/
cp -r ~/.local/share/plasma/desktoptheme/* $DOTS/local_share_plasma/
cp -r ~/.local/share/icons/* $DOTS/local_share_icons/
cp -r ~/.local/share/fonts/* $DOTS/local_share_fonts/
cp -r ~/.local/share/konsole/* $DOTS/konsole/

echo "--- Готово! Теперь можно делать git push ---"
