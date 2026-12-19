#!/bin/bash
# Install or update the Omarchy-style SwayFX desktop on Arch Linux or CachyOS.
set -u
cd "$(dirname "$(readlink -f "$0")")" || exit 1
usage() { cat <<'U'
Usage: ./install.sh [options]     (as your normal user; run it again to update)
  --mac-keys     Mac-style keyboard through keyd: Cmd works like Ctrl, for the whole system
  --plain-sway   use normal Sway: no blur, rounded corners or animations
  --files-only   only copy the files; install no packages and change no system settings
U
}
mac=0 plain=0 files=0
for a in "$@"; do case $a in --mac-keys) mac=1;; --plain-sway) plain=1;; --files-only) files=1;; -h|--help) usage; exit;; *) usage; exit 2;; esac; done
stop() { echo "Stopped: $*" >&2; exit 1; }
ask() { local r; [[ -t 0 ]] && read -rp "$1 [y/N] " r && [[ $r == [yY]* ]]; }
[[ $EUID != 0 ]] || stop "run this as your normal user, not root."
command -v pacman >/dev/null || stop "this needs Arch Linux or something based on it."
[[ ! -e /usr/bin/omarchy-theme-set ]] || stop "this looks like a real Omarchy system, which already has all this."

state=$HOME/.local/state/omarchy-sway; mark=$state/first-backup
if [[ $files == 0 ]]; then
  echo "== Packages"
  mapfile -t pkgs < <(grep -vE '^\s*(#|$)' packages.txt)
  [[ $mac == 1 ]] && pkgs+=(keyd)
  # A full update, because Arch doesn't support installing onto an outdated system
  sudo pacman -Syu --needed "${pkgs[@]}" || stop "the packages were not installed."
  if [[ $plain == 1 ]]; then pacman -Qq sway >/dev/null 2>&1 || sudo pacman -S --needed sway || stop "Sway was not installed."
  elif ! pacman -Qq swayfx >/dev/null 2>&1; then
    command -v sway >/dev/null && echo "SwayFX replaces Sway. Answer y when pacman asks whether to remove sway."
    if pacman -Si swayfx >/dev/null 2>&1; then sudo pacman -S swayfx
    elif aur=$(command -v yay || command -v paru); then "$aur" -S swayfx
    else echo "SwayFX is in the AUR here, which needs yay or paru."; fi
    command -v sway >/dev/null || { echo "Using normal Sway for now."; sudo pacman -S --needed sway || stop "Sway was not installed."; }
  fi
fi

echo "== Files"
old=$HOME/omarchy-sway-backup-$(date +%Y%m%d-%H%M%S); first=0; [[ -f $mark ]] || first=1
aside() { # keep whatever is already there
  [[ -e $HOME/$1 || -L $HOME/$1 ]] || return 0
  local to=$old orig
  # A file from before the first install belongs in the first backup, which uninstall.sh puts back
  if [[ $first == 0 ]] && ! grep -qsxF "$1" "$state/installed"; then orig=$(<"$mark"); [[ -e $orig/$1 ]] || to=$orig; fi
  mkdir -p "$to/$(dirname "$1")" && mv "$HOME/$1" "$to/$1" || stop "could not move your old $1 aside."
}
put() { # source, place in your home folder
  if ! [[ -f $1 && -f $HOME/$2 ]] || ! cmp -s "$1" "$HOME/$2"; then
    aside "$2"; mkdir -p "$HOME/$(dirname "$2")"; cp -a "$1" "$HOME/$2" || stop "could not copy $2."
  fi
  mkdir -p "$state"; grep -qsxF "$2" "$state/installed" || echo "$2" >> "$state/installed"
}
new=.local/share/omarchy-sway
if [[ $first == 1 ]]; then
  aside "$new"; aside .config/sway
  # the theme colours go into these later, so keep the originals
  for f in .config/kdeglobals .config/gtk-3.0/gtk.css .config/gtk-4.0/gtk.css; do
    [[ -f $HOME/$f ]] && mkdir -p "$old/$(dirname "$f")" && cp -a "$HOME/$f" "$old/$f"
  done
else rm -rf "${HOME:?}/$new"; fi
mkdir -p "$HOME/.local/share"; cp -a omarchy "$HOME/$new" || stop "could not copy the shell."
for f in home/.local/bin/*; do put "$f" ".local/bin/${f##*/}"; done
put omarchy/default/fonts/omarchy/omarchy.ttf .local/share/fonts/omarchy/omarchy.ttf
for f in config omarchy.conf; do put "home/.config/sway/$f" ".config/sway/$f"; done
# yours to change: an update leaves these alone
for f in .config/sway/local.conf .config/sway/displays.conf .config/sway/gaps.conf .config/kitty/kitty.conf .config/omarchy/shell.json; do
  [[ $first == 0 && -e $HOME/$f ]] || put "home/$f" "$f"
done
[[ -d $HOME/.config/snippets ]] || cp -a home/.config/snippets "$HOME/.config/"
[[ -e $HOME/.config/btop/btop.conf ]] || { mkdir -p "$HOME/.config/btop"; echo 'color_theme = "omarchy-sway"' > "$HOME/.config/btop/btop.conf"; }
if [[ $first == 1 ]]; then
  layout=$(localectl status 2>/dev/null | sed -n 's/.*X11 Layout: *//p'); variant=$(localectl status 2>/dev/null | sed -n 's/.*X11 Variant: *//p')
  [[ $layout =~ ^[a-z,]+$ ]] && sed -i "s/^#input type:keyboard.*/input type:keyboard xkb_layout $layout/" "$HOME/.config/sway/local.conf"
  [[ $layout && $variant =~ ^[A-Za-z0-9_,-]+$ ]] && sed -i "/^input type:keyboard/a input type:keyboard xkb_variant $variant" "$HOME/.config/sway/local.conf"
  mkdir -p "$state"; echo "$old" > "$mark"
fi
[[ -d $old ]] && echo "Your previous files are in $old"
fc-cache -f >/dev/null 2>&1
python3 "$HOME/$new/sway/build-menu" >/dev/null || stop "the menu could not be built."

theme=$(cat "$HOME/.local/state/omarchy/current/theme.name" 2>/dev/null || echo tokyo-night)
OMARCHY_THEME_HEADLESS=1 "$HOME/.local/bin/om" omarchy-theme-set "$theme" >/dev/null 2>&1
echo "Theme: $(cat "$HOME/.local/state/omarchy/current/theme.name" 2>/dev/null || echo 'none yet, pick one from the menu')"

if [[ $mac == 1 ]]; then
  put mac-keys/default.conf .config/keyd/default.conf
  if [[ $files == 0 ]]; then
    echo "== Mac-style keyboard"
    if [[ -e /etc/keyd/default.conf ]] && ! cmp -s mac-keys/default.conf /etc/keyd/default.conf; then
      sudo cp /etc/keyd/default.conf "/etc/keyd/default.conf.old-$(date +%Y%m%d-%H%M%S)"
    fi
    sudo install -Dm644 mac-keys/default.conf /etc/keyd/default.conf && sudo systemctl enable --now keyd && sudo keyd reload
  fi
fi

if [[ $files == 0 ]]; then
  echo "== Optional"
  systemctl is-enabled -q bluetooth 2>/dev/null || { ask "Turn on Bluetooth?" && sudo systemctl enable --now bluetooth; }
  systemctl is-active -q NetworkManager || echo "The Wi-Fi panel needs NetworkManager, which isn't running. Switching network services can cut your connection, so that is left to you."
  # Policies can do anything in Brave, so the file stays root's; you only get to run a helper that changes the colour
  policy=/etc/brave/policies/managed/color.json helper=/usr/local/bin/omarchy-sway-brave-color
  if [[ -e $helper ]] || { command -v brave >/dev/null && [[ ! -e $policy || -w $policy ]] && ask "Let themes colour Brave? (adds a small root helper that can only set this colour)"; }; then
    rule=$(mktemp); echo "#$UID ALL=(root) NOPASSWD: $helper" > "$rule"
    sudo install -o root -g root -m 755 system/omarchy-sway-brave-color "$helper" && visudo -cqf "$rule" &&
      sudo install -o root -g root -m 440 "$rule" /etc/sudoers.d/omarchy-sway-brave-color && "$HOME/.local/bin/om" omarchy-theme-set-browser
    rm -f "$rule"
  fi
  if command -v localsend >/dev/null && systemctl is-active -q ufw && ask "Open firewall port 53317, so LocalSend can receive files?"; then sudo ufw allow 53317 comment LocalSend; fi
fi
echo
if [[ -n ${SWAYSOCK:-} ]]; then echo "Done. Log out and in again to load everything."
else echo "Done. Log out and choose Sway at the login screen, or type 'sway' on a text console."; fi
[[ $mac == 1 ]] && echo "All shortcuts: Cmd+Ctrl+K" || echo "All shortcuts: Super+Ctrl+K"
