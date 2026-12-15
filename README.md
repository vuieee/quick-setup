# Fedora Hyprland Setup

> [!IMPORTANT]
> ## Read first
>
> **1. Personal setup.** This is built around my own laptop, an Acer Nitro V15 with an Intel i5-13420H and an NVIDIA GPU, and my own app list. The hardware-specific sections can be switched off at the top of the script, but I have not tested it on other machines.
>
> **2. Packages only.** The script installs software and enables services. It does not apply any Hyprland, Waybar, Rofi, or other configuration files, so a fresh install boots into an empty Hyprland session until you add your own configs.
>
> **3. It can break.** Fedora releases, RPM Fusion, and the `solopasha/hyprland` COPR change over time, and a package may be renamed or removed. A failed package is skipped and listed in a summary at the end instead of stopping the script.
>
> **4. Run it as your normal user.** Do not run it as root or with `sudo` in front. It calls `sudo` itself when needed.

A single script that turns a Fedora Minimal install into a working Hyprland desktop from the TTY. It sets up the repositories, the window manager and its supporting tools, development tools, gaming, and a few hardware-specific extras.

## Included

- RPM Fusion (free and nonfree), the `solopasha/hyprland` COPR, and Flathub.
- Hyprland with Waybar, Kitty, Rofi, SwayNC, swww, eww, hyprlock, hypridle, and SDDM as the login manager.
- Wayland plumbing: XDG portals, polkit agent, PipeWire, Bluetooth and Wi-Fi tray applets, clipboard history, screenshots, brightness and media keys.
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
git clone https://github.com/vuieee/fedora-hyprland-setup.git
cd fedora-hyprland-setup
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

- Some package names may not match your Fedora release. If `rofi-wayland`, `swww`, `hyprpolkitagent`, or `looking-glass-client` appear in the failure summary, check whether they were renamed or moved to a different repository.
- Windows-only apps from my old setup (GitHub Desktop, Laragon, 7-Zip, PDFgear, and others) are replaced by native alternatives listed in `docs/packages.md`.

## Layout

```
install.sh              the setup script
docs/
  packages.md           full package list and the reasoning behind each choice
```

## Credits

- [Hyprland](https://hyprland.org/) and the [solopasha/hyprland](https://copr.fedorainfracloud.org/coprs/solopasha/hyprland/) COPR.
- [RPM Fusion](https://rpmfusion.org/) for NVIDIA drivers, Steam, and full codecs.
- [Linuwu-Sense](https://github.com/0x7375646F/Linuwu-Sense) for Acer NitroSense support on Linux.
- [Helium](https://github.com/imputnet/helium-linux) for the Linux browser build.
- [Looking Glass](https://looking-glass.io/) for low-latency VM display.
