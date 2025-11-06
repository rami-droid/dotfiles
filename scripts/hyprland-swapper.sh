#!/usr/bin/env bash

# short shell script that changes my major ui stuff with wofi. Currently changes waybar kitty and nvim, and hyprland. Planning on supporting dunst and wofi changes eventually

OPTIONS="gruvbox
nofrills
touhou"

CHOICE=$(echo -e "$OPTIONS" | wofi --show dmenu --prompt "change hyprland config")

CONFIG_LINE="source = ./conf_modules/${CHOICE}.conf"


case "$CHOICE" in
    touhou)
        SWWW_IMG="$HOME/.config/hypr/wallpapers/touhou.jpg"
		THEME="darkrose"
        ;;
    gruvbox)
        SWWW_IMG="$HOME/.config/hyr/wallpapers/gruvbox.gif"
		THEME="gruvbox"
        ;;
    nofrills)
        SWWW_IMG="$HOME/.config/hypr/wallpapers/gruvbox.gif"
		THEME="gruvbox"
        ;;
    *)
        # SWWW_IMG="$HOME/.config/swww/wallpapers/default.png"
        ;;
esac

WAYBAR_STYLE="$HOME/.config/waybar/${CHOICE}.css"

WAYBAR_CMD="waybar --style $WAYBAR_STYLE"

# handle empty
if [[-z "$CHOICE" ]]; then
	dunstify 'no choice selected'
	exit
fi

# hyprland
if grep -q '^source =' ~/.config/hypr/hyprland.conf; then

    sed -i "s|^source =.*|$CONFIG_LINE|" ~/.config/hypr/hyprland.conf
else
	echo "$CONFIG_LINE" >> ~/.config/hypr/hyprland.conf
fi

# Kitty stuff
KITTY_CONFIG="$HOME/.config/kitty/kitty.conf"
KITTY_THEME="$HOME/.config/kitty/${CHOICE}.conf"

if grep -q '^include ' "$KITTY_CONFIG"; then
	sed -i "s|^include .*|include $KITTY_THEME|" "$KITTY_CONFIG"
else
	echo "include $KITTY_THEME" >> "$KITTY_CONFIG"
fi

# neovim stuff
NVIM_CONFIG="$HOME/.config/nvim/init.lua"
CS_LINE="vim.cmd(\"colorscheme ${THEME}\")"

if grep -q '^vim.cmd("colorscheme ' "$NVIM_CONFIG"; then
    sed -i "s|^vim.cmd(\"colorscheme .*\")\$|$CS_LINE|" "$NVIM_CONFIG"
else
    # If not found, append the new line to the file
    echo "$CS_LINE" >> "$NVIM_CONFIG"
fi

pkill waybar

pkill dunst && dunst &
waybar --style "$HOME/.config/waybar/${CHOICE}.css" &

swww img "$SWWW_IMG"

dunstify "changed config to ${CHOICE}"

fi
