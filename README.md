# XP Luna Extras: the whole Windows XP experience for KDE Plasma 6

Turn a KDE Plasma 6 desktop into Windows XP, **from the boot screen to the shutdown screen**, with one command.

![The XP Luna desktop: Start menu, a folder with XP icons and a balloon notification](docs/screenshots/desktop.png)

> **New to Linux?** Follow the [complete beginner's guide](docs/GUIDE.md): every step explained, from opening the terminal to restarting.

It builds on the excellent [xp-luna-plasma](https://github.com/MegaManx3163/xp-luna-plasma) by MegaManx3163 (window borders, taskbar, Start menu, widgets, icons, cursors, sounds) and adds the parts of XP that live outside the desktop:

| | |
|---|---|
| **Boot screen** | The real XP boot logo with the moving blue blocks (Plymouth) |
| **Shutdown screen** | "Windows is shutting down..." when you shut down or restart, instead of the boot animation |
| **Login screen** | The XP *Welcome* screen with user tiles, password box and the *Turn off computer* dialog (SDDM) |
| **Lock screen** | The same Welcome screen when you lock the computer |
| **Notifications** | Yellow XP balloon tips with a pointer tail, a title row and XP's balloon sound |
| **Folder windows** | XP Explorer's own toolbar icons: the green Back and Forward arrows, Up, Views, Search, Cut, Copy, Paste, Undo, Delete and more |
| **File icons** | Office-2003-style Word, Excel and PowerPoint icons, a stack-of-books icon for every archive type (zip, rar, 7z, tar...) and XP's Notepad icon for `.sql` files (drawn from scratch, in `icons/`) |
| **Taskbar tray** | The light-blue notification area fits your widgets, with XP's edge between the task buttons and the tray (`tools/fit-tray.py`) |
| **Fixes for xp-luna-plasma** | The Start menu without Plasma's square popup frame around its rounded corners; XP's real startup sound; every freedesktop sound mapped to an XP sound |

> **No Microsoft files are included.** All XP artwork, sounds and fonts are taken from **your own Windows XP install disc** (`.iso`) on your own computer, exactly like xp-luna-plasma does. You need a disc image you are licensed to use. The file icons in `icons/` are original drawings made for this project.

## Screenshots

| Boot screen | Login screen |
|---|---|
| ![XP boot screen](docs/screenshots/boot.png) | ![XP Welcome login screen](docs/screenshots/login-screen.png) |
| **Lock screen** | **Shutdown screen** |
| ![XP lock screen](docs/screenshots/lock-screen.png) | ![Windows is shutting down](docs/screenshots/shutdown.png) |

| Start menu | Folders | Notifications |
|---|---|---|
| ![XP Start menu](docs/screenshots/start-menu.png) | ![A folder with XP icons, Office and archive icons](docs/screenshots/folders.png) | ![XP balloon notification](docs/screenshots/balloon.png) |

## Install

Requirements: KDE Plasma 6, `sudo` rights, and a Windows XP `.iso` (tested with Windows XP Home SP2 32-bit).

Arch / CachyOS / Manjaro:

```sh
sudo pacman -S --needed git python-pillow python-pyqt6 kvantum curl 7zip cabextract icoutils librsvg xorg-xcursorgen fontconfig cmake ninja patch extra-cmake-modules plymouth sddm
```

The packages xp-luna-plasma needs on other distributions are listed [in its README](https://github.com/MegaManx3163/xp-luna-plasma#requirements). The boot, login and notification parts are written for systemd distributions with Plymouth and SDDM.

```sh
git clone https://github.com/amenos93/xp-luna-extras
cd xp-luna-extras
./install.sh --iso ~/Downloads/winxp.iso --layout
```

Or without git: download `xp-luna-extras-<version>.tar.gz` from the [latest release](https://github.com/amenos93/xp-luna-extras/releases/latest), then:

```sh
tar -xzf xp-luna-extras-*.tar.gz
cd xp-luna-extras-*/
./install.sh --iso ~/Downloads/winxp.iso --layout
```

Then log out and back in. The boot, shutdown and login screens appear on the next restart.

| Option | |
|---|---|
| `--variant olive` / `silver` | Olive Green or Silver instead of Blue |
| `--layout` | Replace your panels with the XP taskbar and Start button (leave it out to keep your panels) |
| `--no-boot` | Don't touch the boot/shutdown screen |
| `--no-login` | Don't switch the login screen to SDDM |
| `--no-lock` | Keep Plasma's lock screen |
| `--no-notifications` | Keep Plasma's notifications |
| `--no-file-icons` | Keep xp-luna's own icons for Office documents, archives and SQL files |

The boot screen needs `quiet splash` on the kernel command line (most distributions already have it). The installer rebuilds the initramfs with `limine-mkinitcpio`, `mkinitcpio`, `dracut` or `update-initramfs`, whichever you have.

## Uninstall

```sh
./uninstall.sh                # everything: back to your previous look, boot screen and login manager
./uninstall.sh --keep-theme   # only the extras, keep the XP Luna desktop
```

## How it works

- **Boot / shutdown:** a Plymouth script theme. The boot screen is drawn from the bitmaps inside the disc's `NTOSKRNL.EX_`. In shutdown and reboot mode it shows the Welcome-style "Windows is shutting down..." screen.
- **Login:** Plasma's own login manager can't be themed, so the login screen is a hand-written SDDM theme and the installer makes SDDM your display manager. `uninstall.sh` switches back to the one you had.
- **Lock screen:** Plasma loads the lock screen from the desktop shell package. A small login script builds a user copy of that package in which only the lock screen is replaced and everything else links to the system package, so Plasma updates keep working.
- **Notifications:** a small patch to Plasma's notification applet (plasma-workspace `applets/notifications`) gives popups a balloon frame. The installer downloads the source for **your** Plasma version, patches and builds it (about a minute), and it is only loaded on that Plasma version. After a Plasma upgrade you get the normal notifications until you run `./install.sh` again.

## If something goes wrong

The [beginner's guide](docs/GUIDE.md#troubleshooting) covers more problems in detail.


- **Login screen doesn't appear:** press Ctrl+Alt+F3, log in, run `sudo systemctl disable sddm && sudo systemctl enable plasmalogin` (or your previous display manager), then reboot.
- **Widgets half on the dark-blue taskbar, half on the light-blue tray** (after adding or removing widgets next to the clock): run `tools/fit-tray.py`.
- **No balloons after a Plasma update:** run `./install.sh` again. If the patch no longer fits the new Plasma version, please open an issue.

## Credits & license

- [xp-luna-plasma](https://github.com/MegaManx3163/xp-luna-plasma) by MegaManx3163: the XP Luna desktop this project builds on (GPL-3.0).
- The notification patch modifies KDE's plasma-workspace (GPL).
- This project: GPL-3.0. Windows and Windows XP are trademarks of Microsoft. This is an unofficial fan project, not affiliated with Microsoft or KDE.

