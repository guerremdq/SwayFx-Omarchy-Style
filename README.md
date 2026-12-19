# SwayFx-Omarchy-Style

The look and feel of [Omarchy](https://omarchy.org) on [SwayFX](https://github.com/wlrfx/swayfx), for Arch Linux and CachyOS.
It runs Omarchy's real desktop shell (bar, dock, menus, panels, themes, lock screen) on Sway instead of Hyprland.

> Unofficial: not made or supported by the Omarchy project. Please don't report problems with this port to them.

![Desktop](docs/desktop.jpg)

| Menu | Themes |
|---|---|
| ![Menu](docs/menu.jpg) | ![Themes](docs/themes.jpg) |

## What you get

- Omarchy's bar, dock, launcher, menus, notifications, clipboard history, emoji picker and lock screen
- All its built-in themes, plus a browser for community themes; they also colour Kitty, btop, GTK and KDE apps, VS Code and LazyVim
- Blur, rounded corners and animations through SwayFX, each with a switch in the menu
- Screenshots, screen recording, copying text or QR codes from the screen, colour picker
- Night light, screensaver, reminders, web apps, snapshots, DNS and other small system jobs
- Optional Mac-style keyboard, where Cmd works like Ctrl

## Install

On an installed Arch Linux or CachyOS, as your normal user:

```sh
git clone https://github.com/guerremdq/SwayFx-Omarchy-Style.git
cd SwayFx-Omarchy-Style
./install.sh
```

Then log out and choose **Sway**. Files it replaces are moved to `~/omarchy-sway-backup-<date>`.
SwayFX replaces the `sway` package, so answer **y** when pacman asks. It is in CachyOS's repositories; on Arch it
comes from the AUR and needs `yay` or `paru`.

| Option | |
|---|---|
| `--mac-keys` | Mac-style keys through keyd. Changes the keyboard for the **whole system** |
| `--plain-sway` | Normal Sway, without blur, corners or animations |
| `--files-only` | Copy the files only: no packages, no system settings |

**Update:** `git pull && ./install.sh`. Your `local.conf`, gaps, Kitty and bar settings are kept.
**Remove:** `./uninstall.sh` puts your previous files back. Packages stay installed.

## Shortcuts

`Super+Ctrl+K` lists all of them.

| Keys | |
|---|---|
| `Super+Space` / `Super+Alt+Space` | Apps / Omarchy menu |
| `Super+Return` | Terminal |
| `Super+Shift+Return` / `Super+Shift+F` | Browser / files |
| `Super+Q` / `Super+F` | Close / full screen |
| `Super+1…0`, with `Shift` | Go to a workspace, move a window there |
| `Super+Ctrl+T` / `Super+Ctrl+Space` | Themes / backgrounds |
| `Super+Ctrl+C` / `O` / `S` | Capture / toggle / share menu |
| `Print` or `Super+Ctrl+4`, `Super+Ctrl+3` | Screenshot of an area, of the screen |
| `Super+Ctrl+5` | Start or stop a recording |
| `Super+Ctrl+A` / `B` / `N` / `D` | Audio / Bluetooth / network / display |
| `Super+Shift+Backspace` | Window gaps |
| `Super+Escape` / `Super+Ctrl+L` | System menu / lock |

With `--mac-keys`, press Cmd instead of Super. A few keys differ, such as `Cmd+Shift+3` and `4` for screenshots, `Cmd+Ctrl+F`
for full screen and Option for rarely used ones; the list shows the keys you really press.

## Make it yours

- `~/.config/sway/local.conf`: keyboard layout, monitors, programs to start. Read last, never overwritten.
- `~/.config/sway/displays.conf`: what you set in the Display panel. `local.conf` wins if it sets the same display.
- `~/.config/omarchy/backgrounds/<theme>/`: your wallpapers for a theme. The built-in themes only come with a drawn logo
  (Omarchy ships its wallpapers separately); most community themes bring their own.
- `~/.config/omarchy/shell.json`: bar, dock and clock cities
- `~/.config/omarchy/extensions/omarchy-menu.jsonc`: your own menu entries
- `~/.config/snippets/*.txt`: texts to copy with `Super+Shift+B`
- Already have a btop config? Set `color_theme = "omarchy-sway"` to make it follow the theme.
- Qt apps follow the theme when they use qt6ct with the `omarchy-sway` colour scheme.
- Text recognition in other languages: install `tesseract-data-<language>`.

## Good to know

- **Early version.** It's in daily use on one CachyOS computer with Intel graphics. Installing, updating and removing were tested
  in a sandbox with package installation simulated, not yet on a fresh Arch Linux. Laptops and NVIDIA are untested.
- Omarchy commands that manage a whole Omarchy system (updates, boot, drivers, hardware setup) are blocked on purpose.
- Not included: voice dictation, AI agent tools, the scrolling layout and Omarchy's login and boot screens.
- The screen locks before the computer sleeps, also from the lid or a power key. The system only waits a few seconds for that;
  if the lock screen can't start in time, it sleeps unlocked. **Suspend** in the menu doesn't sleep at all in that case.
- Brightness in the Display panel works on laptop screens; external monitors also need `ddcutil`. Displays can't be mirrored.
- Online services: the weather in the bar comes from open-meteo.com and finds your rough location through geo.omarchy.org.
  The speed test uses Cloudflare; the theme browser uses omarchy.org and GitHub. Adding a web app whose site has no icon
  of its own asks Google for one, which tells Google the site's name.

## Licence

MIT, like Omarchy. See [LICENSE](LICENSE) and [CREDITS.md](CREDITS.md).
