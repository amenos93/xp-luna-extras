# XP Luna Extras: the whole Windows XP experience for KDE Plasma 6

[Azərbaycanca aşağıda ↓](#azərbaycanca)

Turn a KDE Plasma 6 desktop into Windows XP, **from the boot screen to the shutdown screen**, with one command.

It builds on the excellent [xp-luna-plasma](https://github.com/MegaManx3163/xp-luna-plasma) by MegaManx3163 (window borders, taskbar, Start menu, widgets, icons, cursors, sounds) and adds the parts of XP that live outside the desktop:

| | |
|---|---|
| **Boot screen** | The real XP boot logo with the moving blue blocks (Plymouth) |
| **Shutdown screen** | "Windows is shutting down..." when you shut down or restart, instead of the boot animation |
| **Login screen** | The XP *Welcome* screen with user tiles, password box and the *Turn off computer* dialog (SDDM) |
| **Lock screen** | The same Welcome screen when you lock the computer |
| **Notifications** | Yellow XP balloon tips with a pointer tail, a title row and XP's balloon sound |
| **Fixes for xp-luna-plasma** | The Start menu without Plasma's square popup frame around its rounded corners; XP's real startup sound; every freedesktop sound mapped to an XP sound |

> **No Microsoft files are included.** All XP artwork, sounds and fonts are taken from **your own Windows XP install disc** (`.iso`) on your own computer, exactly like xp-luna-plasma does. You need a disc image you are licensed to use.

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

Then log out and back in. The boot, shutdown and login screens appear on the next restart.

| Option | |
|---|---|
| `--variant olive` / `silver` | Olive Green or Silver instead of Blue |
| `--layout` | Replace your panels with the XP taskbar and Start button (leave it out to keep your panels) |
| `--no-boot` | Don't touch the boot/shutdown screen |
| `--no-login` | Don't switch the login screen to SDDM |
| `--no-lock` | Keep Plasma's lock screen |
| `--no-notifications` | Keep Plasma's notifications |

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

- **Login screen doesn't appear:** press Ctrl+Alt+F3, log in, run `sudo systemctl disable sddm && sudo systemctl enable plasmalogin` (or your previous display manager), then reboot.
- **No balloons after a Plasma update:** run `./install.sh` again. If the patch no longer fits the new Plasma version, please open an issue.

## Credits & license

- [xp-luna-plasma](https://github.com/MegaManx3163/xp-luna-plasma) by MegaManx3163: the XP Luna desktop this project builds on (GPL-3.0).
- The notification patch modifies KDE's plasma-workspace (GPL).
- This project: GPL-3.0. Windows and Windows XP are trademarks of Microsoft. This is an unofficial fan project, not affiliated with Microsoft or KDE.

---

## Azərbaycanca

KDE Plasma 6-nı bir əmrlə Windows XP-yə çevirir: **açılış ekranından söndürmə ekranına qədər.**

[xp-luna-plasma](https://github.com/MegaManx3163/xp-luna-plasma) layihəsinin üzərində qurulub: pəncərələr, taskbar, Start menyusu, ikonlar, kursorlar və səslər oradan gəlir. Bu layihə ona XP-nin masaüstündən kənardakı hissələrini əlavə edir:

- XP açılış ekranı və hərəkət edən mavi bloklar
- "Windows is shutting down..." söndürmə ekranı
- XP *Welcome* giriş ekranı və eyni görünüşdə kilid ekranı
- Sarı XP bildiriş balonları
- Start menyusunun kənarı və açılış səsi üçün düzəlişlər

**Microsoft faylı yoxdur.** Bütün şəkillər, səslər və şriftlər sizin öz Windows XP diskinizdən (`.iso`) sizin kompüterinizdə çıxarılır.

### Quraşdırma

```sh
sudo pacman -S --needed git python-pillow python-pyqt6 kvantum curl 7zip cabextract icoutils librsvg xorg-xcursorgen fontconfig cmake ninja patch extra-cmake-modules plymouth sddm
git clone https://github.com/amenos93/xp-luna-extras
cd xp-luna-extras
./install.sh --iso ~/Downloads/winxp.iso --layout
```

Sonra çıxış edib yenidən daxil olun. Açılış, söndürmə və giriş ekranları növbəti restartda görünür.

Silmək üçün `./uninstall.sh` işlədin. Əvvəlki görünüş, açılış ekranı və giriş ekranı geri qaytarılır.
