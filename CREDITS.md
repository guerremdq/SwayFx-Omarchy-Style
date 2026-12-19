# Credits

This is an **unofficial** port. It is not made, endorsed or supported by the Omarchy project.

- **[Omarchy](https://github.com/omacom/omarchy)** by David Heinemeier Hansson and contributors, MIT licence.
  The shell (bar, dock, menus, panels, lock screen), themes, icons, translations, logo, font and most `omarchy-*`
  commands are theirs: everything in `omarchy/` except the parts listed below. Copied from version 4.0.0.alpha.
- **[TerminalTextEffects](https://github.com/ChrisBuilds/terminaltexteffects)** 0.15.0, MIT licence, used by the
  screensaver. Its licence is in `omarchy/vendor/`.
- **[Noctalia](https://github.com/noctalia-dev/noctalia-shell)**, MIT licence: the GTK colour templates in
  `omarchy/default/app-colors/` are based on theirs.
- **[Sway](https://github.com/swaywm/sway)**, **[SwayFX](https://github.com/wlrfx/swayfx)**,
  **[Quickshell](https://quickshell.org)** and **[keyd](https://github.com/rvaiya/keyd)** do the heavy lifting.
  They are installed as packages and not included here.

## What this project adds

- `omarchy/sway/` and `omarchy/shell/SwayCompat/`: translate the shell's Hyprland calls to Sway
- the files in `omarchy/bin/` that are not links: Sway versions of Omarchy commands
- `home/`, `mac-keys/`, `install.sh`, `uninstall.sh`
