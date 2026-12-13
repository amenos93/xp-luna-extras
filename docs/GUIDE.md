# The complete beginner's guide to XP Luna Extras

This guide assumes you have **never used Linux before**. It explains every step: what to click, what to type, what you will see, how long each part takes, and what to do if something goes wrong. If you already know Linux, the short version is in the [README](../README.md).

---

## Contents

1. [What you will get](#1-what-you-will-get)
2. [What you need before you start](#2-what-you-need-before-you-start)
3. [A two-minute introduction to the terminal](#3-a-two-minute-introduction-to-the-terminal)
4. [Step 1: Check your system](#step-1-check-your-system)
5. [Step 2: Make an image of your Windows XP disc](#step-2-make-an-image-of-your-windows-xp-disc)
6. [Step 3: Install the helper programs](#step-3-install-the-helper-programs)
7. [Step 4: Download XP Luna Extras](#step-4-download-xp-luna-extras)
8. [Step 5: Run the installer](#step-5-run-the-installer)
9. [Step 6: Log out, log in, restart](#step-6-log-out-log-in-restart)
10. [Choosing what to install](#choosing-what-to-install)
11. [Making the boot screen appear](#making-the-boot-screen-appear)
12. [Troubleshooting](#troubleshooting)
13. [Removing everything](#removing-everything)
14. [Questions and answers](#questions-and-answers)
15. [Glossary](#glossary)

---

## 1. What you will get

After installing, your computer looks and sounds like Windows XP from the moment you switch it on until you switch it off:

| When | What you see or hear |
|---|---|
| Switching on | The black XP boot screen with the Windows logo and the little blue blocks moving along the bar |
| Login | The blue XP **Welcome** screen: click your picture and type your password |
| After login | XP's startup sound, the Bliss wallpaper (green hill, blue sky), the blue taskbar with the green **start** button |
| Using the computer | XP window borders and buttons, XP icons, XP mouse pointers, XP sounds for errors, messages and USB sticks |
| Folder windows | XP Explorer's toolbar icons: the green Back and Forward arrows, Up, Views, Search |
| Your files | Word, Excel and PowerPoint files with Office 2003-style icons, archives (zip, rar, 7z...) with a stack-of-books icon |
| Notifications | Yellow XP "balloon" tips with a pointer, appearing above the clock with the XP pop sound |
| Locking (Meta+L) | The same blue Welcome screen |
| Shutting down | The blue "Windows is shutting down..." screen |

![The XP Luna desktop](screenshots/desktop.png)

| Boot screen | Login and lock screen |
|---|---|
| ![XP boot screen](screenshots/boot.png) | ![XP Welcome screen](screenshots/login-screen.png) |

The desktop part (windows, taskbar, Start menu, icons, cursors, sounds) comes from the project [xp-luna-plasma](https://github.com/MegaManx3163/xp-luna-plasma). XP Luna Extras installs it for you and adds the boot, shutdown, login, lock and notification parts.

## 2. What you need before you start

1. **A Linux computer with KDE Plasma 6.** KDE Plasma is the "desktop": the taskbar, the menu, the windows. Distributions that come with it include **CachyOS**, **Kubuntu**, **Fedora KDE**, **KDE neon**, **EndeavourOS (KDE)** and **Manjaro KDE**. Step 1 shows how to check which version you have.
   - This project was tested on **CachyOS with Plasma 6.8**. Other Arch-based systems (EndeavourOS, Manjaro, Arch) should work the same way. On Kubuntu and Fedora the desktop part works, but see the notes in Step 3.
2. **A Windows XP installation disc, or an image of it (an `.iso` file).** The installer copies the original XP pictures, sounds and fonts out of it. They are not included in this project because they belong to Microsoft. Any XP edition works (Home or Professional, 32-bit or 64-bit, with or without Service Packs). Step 2 shows how to turn a CD into an `.iso` file.
3. **Your password.** Installing the boot and login screens changes system files, so Linux asks for your password once.
4. **An internet connection** and about **15 minutes**. The installer downloads a few small things: xp-luna-plasma, and part of KDE's source code for the notification balloons.
5. **About 500 MB of free disk space** while installing. About 100 MB stays used afterwards.

## 3. A two-minute introduction to the terminal

Most of this guide happens in the **terminal**: a window where you type commands instead of clicking. It looks scary, but you only copy and paste.

**Open the terminal:** press the Meta key (the key with the Windows logo), type `Konsole`, and press Enter. A window with a blinking cursor appears. (On some systems the terminal has a different name, such as "Terminal" or "Ptyxis", and works the same way.)

**Paste a command:** copy a command from this guide (select it with the mouse, then Ctrl+C). In the terminal, paste it with **Ctrl+Shift+V**, because Ctrl+V alone does not paste in a terminal. You can also right-click and choose *Paste*. Then press **Enter** to run it.

**Things that surprise newcomers:**

- **Typing your password shows nothing.** When a command asks `[sudo] password for yourname:`, type your password and press Enter. No dots or stars appear while you type. This is normal: the letters are being typed, just not shown.
- **`sudo`** at the start of a command means "do this as administrator". It is why your password is needed.
- **Questions like `:: Proceed with installation? [Y/n]`** mean "should I continue?". Press Enter to accept the answer in capitals (here **Y**, yes).
- **`~`** means your home folder, for example `/home/yourname`. So `~/Downloads` is your Downloads folder.
- **The command is finished** when you see the prompt again, the line ending in `$` or `>` with a blinking cursor.
- **To stop a running command**, press Ctrl+C.
- **Upper and lower case matter:** `Downloads` and `downloads` are different folders.

## Step 1: Check your system

Copy this into the terminal and press Enter:

```sh
plasmashell --version
```

You should see something like `plasmashell 6.8.4`. The first number must be **6**. If it says 5, your system is too old for this theme. If it says `command not found`, you are not using KDE Plasma.

Then check which distribution you have:

```sh
cat /etc/os-release | head -n 2
```

Remember the name (for example `CachyOS Linux`, `Ubuntu`, `Fedora Linux`). You need it in Step 3.

## Step 2: Make an image of your Windows XP disc

**If you already have a Windows XP `.iso` file**, put it in your **Downloads** folder and rename it to `winxp.iso`, so the commands below work as written: right-click it in the file manager (Dolphin), then choose *Rename*. Go on to Step 3.

**If you have the physical CD**, put it in your CD/DVD drive and wait a few seconds. Then run:

```sh
lsblk -o NAME,TYPE,LABEL | grep rom
```

You will see a line like `sr0  rom  WXPFPP_EN`. `sr0` is the name of your drive. Now copy the whole disc into a file (replace `sr0` if yours is different):

```sh
sudo dd if=/dev/sr0 of=~/Downloads/winxp.iso bs=2048 status=progress
```

Type your password when asked. Copying takes a few minutes. When the prompt returns, you have `winxp.iso` in your Downloads folder (about 600 MB).

> Use a disc you own and are allowed to use. The installer only reads pictures, sounds and fonts from it; it does not install Windows.

## Step 3: Install the helper programs

The installer needs some small tools: for example `7zip` and `cabextract` to open the XP disc, `cmake` and `ninja` to build the notification balloons, `plymouth` for the boot screen and `sddm` for the login screen. Pick the command for your distribution.

### CachyOS, EndeavourOS, Manjaro, Arch Linux

```sh
sudo pacman -S --needed git python-pillow python-pyqt6 kvantum curl 7zip cabextract icoutils librsvg xorg-xcursorgen fontconfig cmake ninja patch extra-cmake-modules plymouth sddm
```

Type your password, then press Enter at `Proceed with installation? [Y/n]`. `--needed` means programs you already have are skipped.

### Kubuntu, KDE neon, Ubuntu with KDE

```sh
sudo apt update
sudo apt install git curl python3-pil python3-pyqt6.qtquick qt6-style-kvantum 7zip cabextract icoutils librsvg2-bin x11-apps fontconfig plymouth sddm
```

On older Ubuntu versions `7zip` is called `p7zip-full`. The notification balloons need KDE's developer packages, which have long, version-specific names on Ubuntu. The easiest way is to install without them: add `--no-notifications` in Step 5.

### Fedora KDE

```sh
sudo dnf install git curl python3-pillow python3-pyqt6 kvantum p7zip p7zip-plugins cabextract icoutils librsvg2-tools xcursorgen fontconfig plymouth sddm
```

As on Ubuntu, add `--no-notifications` in Step 5 unless you know how to install KDE's `-devel` packages.

If the installer later says something is **Missing**, it lists exactly what. Install those packages and run the installer again. Nothing is changed before that check passes.

## Step 4: Download XP Luna Extras

Run these commands one by one:

```sh
cd ~/Downloads
git clone https://github.com/amenos93/xp-luna-extras
cd xp-luna-extras
```

What they do:

1. `cd ~/Downloads` goes into your Downloads folder (`cd` means "change directory").
2. `git clone ...` downloads the project into a new folder called `xp-luna-extras`.
3. `cd xp-luna-extras` goes into that folder.

**Without git:** open the [latest release](https://github.com/amenos93/xp-luna-extras/releases/latest) in your browser and download `xp-luna-extras-1.0.0.tar.gz` (the number may be newer). Then:

```sh
cd ~/Downloads
tar -xzf xp-luna-extras-*.tar.gz
cd xp-luna-extras-*/
```

`tar -xzf` unpacks the downloaded file, like "Extract here" in Windows.

## Step 5: Run the installer

Make sure you are still in the `xp-luna-extras` folder from Step 4, then run:

```sh
./install.sh --iso ~/Downloads/winxp.iso --layout
```

- `./install.sh` starts the installer. The `./` means "the file in this folder".
- `--iso ~/Downloads/winxp.iso` tells it where your XP disc image is. If your file has a different name or place, change this part. **Tip:** you can drag the `.iso` file from the file manager into the terminal window to paste its full path.
- `--layout` replaces your current taskbar with the XP taskbar and Start button. **Your current panel and its widgets are replaced.** Leave `--layout` out if you want to keep your own panel and only change the look.

**What you will see, in order** (each part starts with a blue `==>` line):

| Message | What happens | Time |
|---|---|---|
| `Downloading xp-luna-plasma` | Downloads the desktop theme project | seconds |
| `Applying fixes to xp-luna-plasma` | Applies two fixes (Start menu edges, startup sound) | instant |
| `Installing xp-luna-plasma` | Opens your XP disc and builds window borders, icons, cursors, sounds and fonts. Your screen changes to XP while this runs: that is normal | 2–5 minutes |
| `Building artwork from your XP disc` | Builds the boot, shutdown, login and lock screen pictures | seconds |
| `Lock screen` | Installs the XP lock screen | instant |
| `Balloon notifications` | Downloads a small part of KDE and builds the balloon version of it | about 1 minute |
| `System parts ... asking for your password` | Type your password (nothing is shown while typing). Installs the boot and login screens, makes SDDM your login screen and rebuilds the boot files | 1–2 minutes |
| `Finished!` | Done | |

Yellow `warning:` lines are hints, not failures: read them. The most common ones are explained in [Making the boot screen appear](#making-the-boot-screen-appear).

If the installer stops with a red error, see [Troubleshooting](#troubleshooting). You can safely run it again: it simply redoes everything.

## Step 6: Log out, log in, restart

1. **Log out and back in:** Start → Log Off, then log in again. Now the notification balloons, lock screen and title-bar font are active.
2. **Restart** (Start → Turn Off Computer → Restart) to see the shutdown screen, the boot screen and the XP Welcome login screen.

**Try it:**

- Press **Meta+L** to lock the screen: you get the XP Welcome screen. Click your picture and type your password to come back.
- Get a notification: run `notify-send "Hello" "This is an XP balloon"` in the terminal.
- Press the **Meta** key to open the Start menu.

**The new login screen:** click your user picture, type your password in the white box and press Enter (or click the green arrow). The red **Turn off computer** button at the bottom left has Stand By, Turn Off and Restart.

## Choosing what to install

You can leave out any part by adding options to the command in Step 5:

| Option | Effect |
|---|---|
| `--variant olive` | Olive Green colour scheme instead of blue |
| `--variant silver` | Silver colour scheme |
| `--layout` | Replace your panels with the XP taskbar (leave out to keep yours) |
| `--no-boot` | Keep your current boot and shutdown screen |
| `--no-login` | Keep your current login screen and login manager |
| `--no-lock` | Keep Plasma's lock screen |
| `--no-notifications` | Keep Plasma's notifications (no building needed) |
| `--no-file-icons` | Keep xp-luna's own icons for Office documents, archives and SQL files |

Example, only the desktop and lock screen, in silver:

```sh
./install.sh --iso ~/Downloads/winxp.iso --variant silver --no-boot --no-login --no-notifications
```

## Making the boot screen appear

The boot screen is drawn by a program called **Plymouth** while Linux starts. It shows only if two things are set up. Many distributions, including CachyOS, Kubuntu and Fedora, have both already. If you see the XP boot screen after restarting, skip this section.

### 1. The words `quiet splash` on the kernel command line

Check:

```sh
cat /proc/cmdline
```

If you see both `quiet` and `splash` somewhere in the output, this part is fine. If not, add them in your **boot loader**, the small program that starts Linux. Find out which one you have:

- **GRUB** (most common): open the settings file with `sudo nano /etc/default/grub`. Find the line `GRUB_CMDLINE_LINUX_DEFAULT="..."` and add `quiet splash` inside the quotes, separated by spaces. Save with Ctrl+O and Enter, close with Ctrl+X. Then run `sudo grub-mkconfig -o /boot/grub/grub.cfg` (Ubuntu: `sudo update-grub`).
- **Limine** (CachyOS): open `sudo nano /etc/default/limine`, add `quiet splash` to the `KERNEL_CMDLINE[default]+=` line, save, then run `sudo limine-update`.
- **systemd-boot:** edit the `.conf` file in `/boot/loader/entries/` and add `quiet splash` to the end of the `options` line.

`nano` is a simple text editor inside the terminal: move with the arrow keys, type normally, and the shortcuts are listed at the bottom (`^` means Ctrl).

### 2. Plymouth in the initramfs (Arch, EndeavourOS, Manjaro only)

The installer warns you if this is missing. Open `sudo nano /etc/mkinitcpio.conf`, find the line starting with `HOOKS=(` and add the word `plymouth` after `systemd` (or after `udev` if there is no `systemd`). For example:

```
HOOKS=(base systemd plymouth autodetect microcode modconf kms keyboard sd-vconsole block filesystems fsck)
```

Save, close, and run `./install.sh` again (or `sudo mkinitcpio -P`).

## Troubleshooting

**`Permission denied` when running `./install.sh`.** The file lost its "may run" mark (this can happen when a download is unpacked with a graphical tool). Fix: `chmod +x install.sh uninstall.sh tools/*.sh notifications/*.sh lockscreen/*.sh`

**`No such file or directory`.** You are probably in the wrong folder. Run `ls`: you should see `install.sh` in the list. If not, go back to Step 4. Check that the path to your `.iso` file is right, too: `ls ~/Downloads/*.iso`

**`Missing: ...`** Install the listed packages (Step 3), then run the installer again.

**`ISO not found`** or **`NTOSKRNL.EX_ not found on the disc`.** The path is wrong, or the file is not a Windows XP installation disc (for example a recovery disc from a laptop maker, or a different Windows version).

**`the notification patch does not fit Plasma ... yet`.** Your Plasma version is newer than this project. Everything else is installed and you keep Plasma's normal notifications. Please [open an issue](https://github.com/amenos93/xp-luna-extras/issues) with your Plasma version.

**Widgets on the right of the taskbar are half dark blue, half light blue.** In XP, the area next to the clock (the *notification area*) is light blue and separated from the task buttons by a dark edge. This area is painted into the taskbar picture, so its width must match your widgets. The installer fits it once; if you later add or remove widgets there (for example a CPU monitor or the weather), run this in the `xp-luna-extras` folder:

```sh
./tools/fit-tray.py
```

The taskbar disappears for a moment and comes back with the tray area fitted to your widgets.

**After a system update the balloons are gone.** Plasma was updated. The balloons are switched off automatically on a new Plasma version, so nothing breaks. Run the installer again to build them for the new version.

**The screen is black or the login screen does not appear after restarting.** This is rare, but here is how to get back in:

1. Press **Ctrl+Alt+F3**. A black text screen appears.
2. Type your username and press Enter, then your password (invisible) and Enter.
3. Switch back to your previous login manager. On CachyOS and Plasma 6.6 and newer it is usually `plasmalogin`; on older systems `sddm` was already in use, and on Ubuntu it may be `gdm3` or `lightdm`:
   ```sh
   sudo systemctl disable sddm
   sudo systemctl enable plasmalogin
   sudo reboot
   ```
4. Then [open an issue](https://github.com/amenos93/xp-luna-extras/issues) so it can be fixed.

**No boot screen, only text or a black screen while starting.** See [Making the boot screen appear](#making-the-boot-screen-appear).

**Reporting a problem.** Open an [issue](https://github.com/amenos93/xp-luna-extras/issues) and include: your distribution, the output of `plasmashell --version`, the exact command you ran, and the last 30 lines of the installer's output (select them with the mouse and copy with Ctrl+Shift+C).

## Removing everything

Go to the folder you downloaded in Step 4 and run:

```sh
cd ~/Downloads/xp-luna-extras
./uninstall.sh
```

Type your password when asked. This removes everything and brings back what you had before: your previous look, boot screen and login screen. Log out and back in afterwards, and restart once to see the old boot and login screens.

To remove only the extras and keep the XP desktop: `./uninstall.sh --keep-theme`

Don't delete the `xp-luna-extras` folder before uninstalling: `uninstall.sh` is in it. If you already deleted it, download it again (Step 4) and run `./uninstall.sh` from the new copy.

## Questions and answers

**Why do I need a Windows XP disc?**
The pictures, sounds and fonts of Windows XP belong to Microsoft and may not be shared, so they are not in this project. Instead the installer copies them from a disc you own, on your own computer. Nothing from the disc is uploaded anywhere.

**Does this install Windows or change my Linux?**
No. Windows is not installed and your programs and files are not touched. Only the look changes: themes, icons, sounds, boot, login and lock screens. `uninstall.sh` reverses all of it.

**Is it safe to type my password?**
The password goes to `sudo` (or a password window), the normal administrator check on Linux, not to this project. It is only needed to put the boot and login screens in system folders. You can read everything the installer does as root in `tools/root-helper.sh`.

**Can I switch between Blue, Olive and Silver later?**
Yes. Run the installer again with `--variant olive` (or `silver`, `blue`).

**Will updates break it?**
System updates can't break your computer because of this theme. The patched notification balloons are only used on the exact Plasma version they were built for; after a Plasma update you get normal notifications until you run the installer again. Everything else keeps working.

**Does it work on Wayland and X11?**
It was tested on Wayland, the default in Plasma 6. X11 should work as well.

**Can I use it on a laptop with a different screen size?**
Yes. The boot, login and lock screens scale to your screen.

## Glossary

| Word | Meaning |
|---|---|
| **Terminal / Konsole** | A window for typing commands |
| **Command** | A line of text you type in the terminal and run with Enter |
| **sudo** | "Run as administrator"; asks for your password |
| **Package** | A program you install from your distribution, like an app store |
| **pacman / apt / dnf** | The package installers of Arch-based, Ubuntu-based and Fedora systems |
| **Distribution (distro)** | A version of Linux, such as CachyOS, Ubuntu or Fedora |
| **KDE Plasma** | The desktop: taskbar, menus, windows, settings |
| **ISO / disc image** | One file containing a whole CD or DVD |
| **Home folder (`~`)** | Your personal folder, `/home/yourname` |
| **Plymouth** | The program that shows the boot and shutdown screen |
| **SDDM** | The program that shows the login screen |
| **initramfs** | A small startup package Linux loads first; the boot screen is placed inside it |
| **Boot loader** | The very first program that starts when you switch on (GRUB, Limine, systemd-boot) |
| **Kernel command line** | Settings the boot loader gives Linux when it starts; `quiet splash` turns on the boot screen |
