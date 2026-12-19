#!/bin/bash
# Take the desktop out again and put your previous files back. Nothing is deleted: it all goes to one folder.
set -u
[[ $EUID != 0 ]] || { echo "Run this as your normal user, not root."; exit 1; }
mark=$HOME/.local/state/omarchy-sway/first-backup
[[ -f $mark ]] || { echo "No installation found."; exit 1; }
old=$(<"$mark"); gone=$HOME/omarchy-sway-removed-$(date +%Y%m%d-%H%M%S)
out() { [[ -e $HOME/$1 || -L $HOME/$1 ]] || return 0; mkdir -p "$gone/$(dirname "$1")"; mv "$HOME/$1" "$gone/$1"; }
for f in .local/share/omarchy-sway .local/share/fonts/omarchy .config/sway .config/kitty/kitty.conf .config/omarchy/shell.json \
  .local/bin/{om,sway-opacity,sway-effects,sway-switch,sway-workspaces,snippet-menu} \
  .config/gtk-3.0/omarchy-sway.css .config/gtk-4.0/omarchy-sway.css .local/state/omarchy-sway; do out "$f"; done
for v in 3 4; do f=$HOME/.config/gtk-$v.0/gtk.css; [[ -f $f ]] && sed -i '/omarchy-sway\.css/d' "$f"; done
[[ $(cat "$HOME/.config/btop/btop.conf" 2>/dev/null) == 'color_theme = "omarchy-sway"' ]] && out .config/btop/btop.conf
t=$HOME/.config/nvim/lua/plugins/theme.lua
if [[ -L $t && $(readlink "$t") == *omarchy/current* ]]; then out .config/nvim/lua/plugins/theme.lua; fi
grep -qs omarchy-sway "$HOME/.config/keyd/default.conf" && out .config/keyd/default.conf
grep -qs '^ColorScheme=omarchy-sway' "$HOME/.config/kdeglobals" && out .config/kdeglobals
[[ -d $old ]] && cp -a "$old/." "$HOME/"
if grep -qs omarchy-sway /etc/keyd/default.conf; then
  prev=$(ls -t /etc/keyd/default.conf.old-* 2>/dev/null | head -1)
  if [[ $prev ]]; then sudo cp "$prev" /etc/keyd/default.conf; sudo keyd reload
  else sudo rm /etc/keyd/default.conf; sudo systemctl disable --now keyd; fi
fi
echo "Removed. The desktop's files are in $gone, in case you want anything back."
echo "Packages stay installed, and your themes stay in ~/.config/omarchy. Log out to finish."
