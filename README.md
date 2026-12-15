# Fedora Hyprland Setup

> [!IMPORTANT]
> ## Read first
>
> **1. Personal setup.** This is built around my own laptop, an Acer Nitro V15 with an Intel i5-13420H and an NVIDIA GPU, and my own app list. The hardware-specific sections can be switched off at the top of the script, but I have not tested it on other machines.
>
> **2. Configs are symlinked, not copied.** The script links everything in `config/` into `~/.config`, and anything already there is moved to `~/.config-backup-<date>`. Keep the cloned folder, because deleting it breaks the links. Set `INSTALL_DOTFILES=false` to install packages only.
>
> **3. It can break.** Fedora releases, RPM Fusion, and the `solopasha/hyprland` COPR change over time, and a package may be renamed or removed. A failed package is skipped and listed in a summary at the end instead of stopping the script.
>
> **4. Run it as your normal user.** Do not run it as root or with `sudo` in front. It calls `sudo` itself when needed.

A single script that turns a Fedora Minimal install into a working Hyprland desktop from the TTY. It sets up the repositories, the window manager and its supporting tools, development tools, gaming, and a few hardware-specific extras.

## Included

- RPM Fusion (free and nonfree), the `solopasha/hyprland` COPR, and Flathub.
- Hyprland with Waybar, Kitty, Rofi, SwayNC, swww, eww, hyprlock, hypridle, and SDDM as the login manager.
- Wayland plumbing: XDG portals, polkit agent, PipeWire, Bluetooth and Wi-Fi tray applets, clipboard history, screenshots, brightness and media keys.
- A matching look across Hyprland, Waybar, Rofi, hyprlock, SwayNC, and Kitty: square corners, tight gaps, 3px outlines, and one shared palette.
- A Rofi keybind cheatsheet on `Super + F1` that reads the binds straight from `hyprland.conf`.
- Dedicated apps for Wi-Fi (`nmtui`), Bluetooth (`bluetui`), and audio (`wiremix`), opened as floating windows from the Waybar icons or the keyboard, with Blueman and pavucontrol as fallbacks.
- A fastfetch config and shell prompt in the same colours, shown when Kitty opens.
- [Desert-Dark-Icons](https://store.kde.org/p/1733286) for Dolphin, Rofi, and GTK apps, downloaded at install time.
- Dolphin with Ark, Breeze icons, qt5ct, qt6ct, Kvantum, and nwg-look for theming Qt and GTK apps.
- Development: VS Code, IntelliJ IDEA Community, Git, GitKraken, Deno, .NET SDK, Rust and Cargo, and Docker from the official repo.
- Media and apps: Discord, Spotify, MPV, OBS Studio, OpenShot, qBittorrent, FFmpeg with full codecs, yt-dlp, Okular, PDF Arranger, and Gwenview.
- Gaming: Steam, Wine, Winetricks, Lutris, Bottles, GameMode, and MangoHud.
- Virtualization: QEMU/KVM, libvirt, virt-manager, and Looking Glass, with the shared-memory file set up.
- Hardware extras: NVIDIA drivers with CUDA, TLP, Epson L120 printer support, Acer NitroSense through Linuwu-Sense, and captive portal detection for campus Wi-Fi.
- Helium browser as an AppImage, integrated into Rofi with Gear Lever.
- A Ubuntu Distrobox container for Cisco Packet Tracer.
- Ollama and GoMono Nerd Font.

## Requirements

- A fresh Fedora Minimal install with a normal user that has `sudo` access.
- An internet connection. From the TTY, connect to Wi-Fi with:

```
nmcli device wifi connect "SSID" --ask
```

- About 20 GB of free disk space for everything, more if you install large Steam games.

## Install

```
sudo dnf install -y git
git clone https://github.com/vuieee/quick-install.git
cd quick-install
chmod +x install.sh
./install.sh
```

The script writes a log to `~/fedora-install.log` and can be run again safely. Anything already installed is skipped.

## Options

Edit the switches at the top of `install.sh` before running. Set a section to `false` to skip it.

| Switch | What it controls |
| :--- | :--- |
| `INSTALL_NVIDIA` | NVIDIA drivers and CUDA from RPM Fusion |
| `INSTALL_GAMING` | Steam, Wine, Lutris, Bottles, GameMode, MangoHud |
| `INSTALL_DEV` | VS Code, IntelliJ, Deno, .NET, Docker |
| `INSTALL_VIRT` | QEMU/KVM, libvirt, virt-manager, Looking Glass |
| `INSTALL_OLLAMA` | Ollama |
| `INSTALL_NITROSENSE` | Linuwu-Sense for Acer Nitro battery limit and fan controls |
| `INSTALL_PRINTER` | CUPS and the Epson L120 driver |
| `INSTALL_DISTROBOX` | Ubuntu container for Cisco Packet Tracer |
| `INSTALL_HELIUM` | Helium AppImage and Gear Lever |
| `INSTALL_ICONS` | Desert-Dark-Icons from the KDE Store author's GitHub |
| `INSTALL_DOTFILES` | Symlink `config/` into `~/.config` |

## Shortcuts

Press `Super + F1` for the full list in Rofi. The common ones:

| Keys | Action |
| :--- | :--- |
| `Super + Enter` | Terminal |
| `Super + D` | App launcher |
| `Super + E` | File manager |
| `Super + N` / `B` / `A` | Wi-Fi / Bluetooth / Audio apps |
| `Super + C` | Clipboard history |
| `Super + W` | Wallpaper picker |
| `Super + L` | Lock screen |
| `Super + Q` | Close window |
| `Super + 1-7` | Switch workspace |

Add your own by writing a bind in `config/hypr/hyprland.conf` with a `# description` at the end of the line, and it appears in the cheatsheet.

## Wallpaper

Put your images in the repo's `wallpapers/` folder, in any subfolders you like (for example `nord/`, `gruvbox/`, `lain/`). The whole tree is copied to `~/Pictures/wallpapers` during install.

Press `Super + W` to pick one. Type a folder name in the Rofi prompt to filter the list. The choice is remembered across reboots, and the lock screen uses the same image, blurred.

GitHub rejects single files over 100 MB, and a large collection makes the clone slow. If your folder is big, consider [Git LFS](https://git-lfs.com/) for the images, or keep only your favourites in the repo.

## After installing

- **NVIDIA:** the kernel module takes several minutes to build. The script waits for it, but check that `modinfo -F version nvidia` prints a version before you reboot.
- **Groups:** log out and back in so the `docker`, `libvirt`, `kvm`, and `gamemode` groups apply.
- **PATH:** add `~/.cargo/bin` and `~/.deno/bin` to your `PATH` if your shell config does not already.
- **Helium:** open the AppImage once in Gear Lever to add it to Rofi.
- **Cisco Packet Tracer:** download the `.deb` from Cisco NetAcad yourself, then install it inside the container and export it:

```
distrobox enter ubuntu
sudo apt install ./PacketTracer*.deb
distrobox-export --app packettracer
```

## Known issues

- The Waybar clock uses 12-hour time. For 24-hour time, change `%I` to `%H` and remove `%p` in `config/waybar/config.jsonc` and `config/hypr/hyprlock.conf`.
- `bluetui` and `wiremix` are built with Cargo and take a few minutes. If a build fails, the Waybar icons open Blueman or pavucontrol instead.
- The Qt theme assumes Kvantum's `KvGnomeDark` exists. If Dolphin looks wrong, pick a dark theme in `kvantummanager`.
- The window rules use Hyprland's exec-rule syntax, which works across versions, but other options may change in a future Hyprland release.
- Some package names may not match your Fedora release. If `rofi-wayland`, `swww`, `hyprpolkitagent`, or `looking-glass-client` appear in the failure summary, check whether they were renamed or moved to a different repository.
- Windows-only apps from my old setup (GitHub Desktop, Laragon, 7-Zip, PDFgear, and others) are replaced by native alternatives listed in `docs/packages.md`.

## Layout

```
install.sh              the setup script
config/
  hypr/                 hyprland.conf, hyprlock.conf, hypridle.conf, scripts/
  waybar/               config.jsonc, style.css
  rofi/                 config.rasi, theme.rasi, cheatsheet.rasi, cheatsheet.sh
  kitty/                kitty.conf
  fastfetch/            config.jsonc, age.sh
  swaync/               notification daemon config and style
  gtk-3.0/ gtk-4.0/     icon theme and dark preference
  qt5ct/ qt6ct/ Kvantum/  Qt theming for Dolphin
  bashrc.d/theme.sh     prompt and fastfetch on startup
wallpapers/             your wallpaper folders, copied to ~/Pictures/wallpapers
docs/
  packages.md           full package list and the reasoning behind each choice
```

## Credits

- [Hyprland](https://hyprland.org/) and the [solopasha/hyprland](https://copr.fedorainfracloud.org/coprs/solopasha/hyprland/) COPR.
- [RPM Fusion](https://rpmfusion.org/) for NVIDIA drivers, Steam, and full codecs.
- [Linuwu-Sense](https://github.com/0x7375646F/Linuwu-Sense) for Acer NitroSense support on Linux.
- [Helium](https://github.com/imputnet/helium-linux) for the Linux browser build.
- [Desert-Dark-Icons](https://store.kde.org/p/1733286) by L4ki, downloaded from [L4ki/Desert-Plasma-Themes](https://github.com/L4ki/Desert-Plasma-Themes) and not included in this repo.
- [bluetui](https://github.com/pythops/bluetui) and [wiremix](https://github.com/tsowell/wiremix) for the Bluetooth and audio apps.
- [Looking Glass](https://looking-glass.io/) for low-latency VM display.
