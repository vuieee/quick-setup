# Fedora Minimal + Hyprland Complete Setup Guide

## 1. Repositories & Core System Prep (Run First from TTY)

Before installing your desktop and apps, enable **RPM Fusion** (NVIDIA, Steam, codecs) and the **Hyprland COPR** (`solopasha/hyprland`):

* **Enable RPM Fusion (Free & Non-Free):**
  `sudo dnf install https://rpmfusion.org(rpm -E %fedora).noarch.rpm https://rpmfusion.org(rpm -E %fedora).noarch.rpm`
* **Enable Hyprland COPR (for `swww`, `eww`, `cliphist`, `nwg-look`):**
  `sudo dnf copr enable solopasha/hyprland`
* **Login Manager:**
  `sddm` (enable with `sudo systemctl enable sddm` and `sudo systemctl set-default graphical.target`)

---

## 2. Native & Official (Fedora Repos, RPM Fusion & Official Repos)

These have official Linux support and install cleanly via `dnf`, Flatpak, or official vendor scripts:

* **Development & Databases:**
  * **Visual Studio Code:** Official Microsoft Yum/DNF repo (`code`).
  * **IntelliJ IDEA:** Available via Flatpak (`com.jetbrains.IntelliJ-IDEA-Community` / `Ultimate`) or JetBrains Toolbox.
  * **Git:** Built into official Fedora repos (`git`).
  * **Deno:** Official install script (`curl -fsSL https://deno.land | sh`).
  * **.NET SDK / Runtime:** Built into official Fedora repos (`dotnet-sdk-8.0` / `dotnet-sdk-9.0`, `dotnet-runtime`).
* **CLI & System Tools:**
  * **zoxide, fastfetch, chafa, yt-dlp:** Built into official Fedora repos (`zoxide`, `fastfetch`, `chafa`, `yt-dlp`).
  * **FFmpeg:** Available via RPM Fusion (`ffmpeg --allowerasing` to replace `ffmpeg-free` with full codec support).
  * **Ollama:** Official Linux installer (`curl -fsSL https://ollama.com | sh` — automatically detects your NVIDIA GPU and configures CUDA).
* **Media, Social & Gaming:**
  * **Discord:** Official Flatpak (`com.discordapp.Discord`) or RPM Fusion (`discord`).
  * **Spotify:** Official Flatpak (`com.spotify.Client`).
  * **MPV Player:** Available via RPM Fusion (`mpv`).
  * **OBS Studio:** Built into official Fedora repos (`obs-studio`).
  * **qBittorrent:** Built into official Fedora repos (`qbittorrent`).
  * **Steam:** Available via RPM Fusion (`steam`).
  * **ytm-rs:** Install via Rust's Cargo (`cargo install ytm-rs`).
  * **The Forest & Wolfenstein: The New Order:** Run seamlessly through Steam's built-in Proton layer.
* **Browsers:**
  * **Helium:** Official Linux AppImage (integrate into Rofi using **Gear Lever** from Flatpak).

---

## 3. Gaming, Wine, Captive Portal Wi-Fi & Looking Glass

Additions tailored for gaming, university campus Wi-Fi, and VM passthrough:

* **Gaming Stack & Wine:**
  * **Do you need standalone Wine?** Not for Steam games (Steam uses Proton automatically). However, install **`wine`**, **`winetricks`**, **`lutris`**, and **`bottles`** (Flatpak) so you can easily run non-Steam Windows games, mod managers, or standalone `.exe` installers.
  * **Performance & Compatibility:** Install **`gamemode`** and **`mangohud`** from official Fedora repos for FPS/temp overlays and CPU governor boosting.
* **University Captive Portal Wi-Fi (Browser Login Pop-up):**
  * **Why it can fail on minimal installs:** Minimal installs lack GNOME/KDE's background captive-portal detector, and custom DNS settings can block the university login redirect.
  * **Fix:** Install **`NetworkManager-config-connectivity-fedora`** so NetworkManager automatically detects captive portals. Keep your DNS on automatic/DHCP for campus Wi-Fi, and if the browser doesn't pop up automatically, open **`http://neverssl.com`** or **`http://firefox.com`** in Helium to trigger the sign-in page.
* **Looking Glass (KVM/QEMU GPU Passthrough Viewer):**
  * **Host/Client Setup:** Install **`looking-glass-client`** directly from official Fedora repos (`sudo dnf install looking-glass-client`), alongside **`virt-manager`**, **`qemu-kvm`**, and **`libvirt`** if you are hosting the Windows VM on this laptop.
  * **Shared Memory (`/dev/shm/looking-glass`):** Create `/etc/tmpfiles.d/10-looking-glass.conf` with `f /dev/shm/looking-glass 0660 your_username kvm -` so the client has permission to read the IVSHMEM frame buffer without `sudo`.

---

## 4. Replace with More Stable Native Alternatives

| Your Windows App | Why Skip the Port | More Stable Native Alternative on Fedora |
| :--- | :--- | :--- |
| **GitHub Desktop** | The Linux fork is unofficial and lags behind updates. | **GitKraken** (Flatpak), **Sublime Merge**, or **VS Code's** built-in Git panel. |
| **Laragon** | Windows-only wrapper; Wine/port workarounds are unstable. | **Docker** (`docker-ce` + `docker-compose-plugin` from Docker's official Fedora repo) or native LAMP/LEMP (`php`, `mariadb-server`, `nginx`). |
| **SQL Server LocalDB** | LocalDB is strictly tied to Windows internals. | **Official SQL Server Docker Container** or **PostgreSQL / SQLite**. |
| **PDFgear** | Windows/macOS only; Wine causes UI glitches. | **Okular** (`okular` in Fedora repos) + **PDF Arranger** (`pdfarranger` in Fedora repos). |
| **7-Zip** | The Linux CLI version lacks the Windows GUI. | **Ark** (`ark` + `p7zip` / `unrar` from RPM Fusion)—integrates directly into Dolphin's right-click menu. |
| **qView** | Minor Wayland scaling quirks. | **Gwenview** (`gwenview` in Fedora repos)—native KDE image viewer that pairs cleanly with Dolphin. |
| **CrystalDiskInfo** | Windows-only UI. | **GSmartControl** (`gsmartcontrol` in Fedora repos) or **`smartctl`** (`smartmontools`). |
| **Cheat Engine** | Wine often fails to attach to Proton processes properly. | **PINCE** or **GameConqueror** (`scanmem` in Fedora repos). |
| **Nilesoft Shell** | Windows Explorer hack; does not apply to Linux. | **Built-in**—Dolphin supports custom context-menu service menus natively. |

---

## 5. Hardware & Special Setup Apps

* **Cisco Packet Tracer:** Cisco only distributes an Ubuntu `.deb`. On Fedora, run it cleanly inside a **Distrobox** Ubuntu container (`distrobox create -i ubuntu:24.04 -n ubuntu`) and export the app to Rofi (`distrobox-export --app packettracer`)—this avoids dependency conflicts completely.
* **Epson L120 Printer:** Install **`cups`** and **`epson-inkjet-printer-escpr`** directly from official Fedora repos (`sudo systemctl enable --now cups`).
* **Acer NitroSense:** Install **`dkms`**, **`kernel-devel`**, and **`git`**, then build **`linuwu-sense`** from GitHub via DKMS to unlock the 80% battery charge limiter and fan controls.
* **NVIDIA Drivers & CUDA:** Install **`akmod-nvidia`** and **`xorg-x11-drv-nvidia-cuda`** from RPM Fusion. Wait ~5 minutes after installing before rebooting so `akmods` finishes building the kernel module.

---

## 6. Drop Completely (Windows-Only Dependencies)

Fedora's `dnf` and Steam Proton handle these automatically:
* Microsoft Visual C++ Redistributables (2012, 2013, v14)
* Microsoft Windows Desktop Runtime & Application Compatibility Fix
* Intel oneAPI Level Zero & NVIDIA PhysX

---

## 7. Core Window Manager & Interface

* **`hyprland`** — Your Wayland compositor (official Fedora repos).
* **`waybar`** — Top status bar (official Fedora repos).
* **`swww`** — Wallpaper daemon (`solopasha/hyprland` COPR).
* **`rofi-wayland`** — Wayland-native Rofi app launcher (official Fedora repos).
* **`swaync`** — Notification daemon and center (official Fedora repos).
* **`eww`** — Widget system for custom volume, brightness, and battery OSDs (`solopasha/hyprland` COPR).
* **`kitty`** — GPU-accelerated terminal emulator (official Fedora repos).

---

## 8. Essential Background Daemons (Wayland Plumbing)

* **`xdg-desktop-portal-hyprland` & `xdg-desktop-portal-gtk`** — Screen sharing (Discord/OBS) and file picker dialogs (official Fedora repos).
* **`hyprpolkitagent`** — GUI authentication prompt for `sudo` actions (`solopasha/hyprland` COPR or official repos).
* **`hyprlock` & `hypridle`** — Screen locker and idle/dimming daemon (official Fedora repos).
* **`pipewire`, `wireplumber`, `pipewire-pulseaudio`** — Audio stack (official Fedora repos).
* **`network-manager-applet` (`nm-applet`) & `blueman`** — System tray icons for Wi-Fi and Bluetooth (official Fedora repos).

---

## 9. File Manager & Theming (Dolphin + Qt/GTK)

Because you chose **Fedora Minimal** instead of Fedora KDE, include these packages so Dolphin has full icons, right-click menus, and dark theming:

* **`dolphin`** — File manager (official Fedora repos).
* **`ark`** — Archive manager for Dolphin right-click extraction (official Fedora repos).
* **`breeze-icon-theme` & `kf6-kservice`** — Fixes missing icons and populates Dolphin's "Open With..." menu on minimal installs (replaces Arch's `archlinux-xdg-menu`).
* **`qt5ct`, `qt6ct`, & `kvantum`** — Forces Dolphin and Qt apps into a dark theme (official Fedora repos).
* **`nwg-look`** — Applies dark themes, icons, and cursors to GTK apps (`solopasha/hyprland` COPR).

---

## 10. Everyday Utilities (Clipboard, Screenshots & Hardware Controls)

* **`wl-clipboard` & `cliphist`** — Wayland clipboard and history manager (`wl-clipboard` in official repos; `cliphist` in `solopasha/hyprland` COPR).
* **`grim` & `slurp`** — Full-screen and region screenshots (official Fedora repos).
* **`brightnessctl`** — Screen brightness keybinds and OSD control (official Fedora repos).
* **`playerctl`** — Media key controls for Spotify/MPV (official Fedora repos).

---

## 11. Fonts & Power Management

* **GoMono Nerd Font:** Download `Go-Mono.zip` from Nerd Fonts GitHub Releases, extract to `~/.local/share/fonts/`, and run `fc-cache -fv`.
* **`google-noto-sans-fonts` & `google-noto-emoji-fonts`** — Fallback fonts for websites, symbols, and emojis (official Fedora repos).
* **`tlp` & `tlp-rdw`** — Optimizes your Intel i5-13420H and NVIDIA GPU for battery life when unplugged (official Fedora repos; enable with `sudo systemctl enable --now tlp`).
