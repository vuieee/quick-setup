#!/usr/bin/env bash
# =============================================================================
# Fedora Minimal + Hyprland setup
# Run from a TTY as your NORMAL user (not root, not with sudo in front):
#     chmod +x install.sh && ./install.sh
#
# Safe to re-run. A failed package or step is logged and skipped, and a
# summary is printed at the end.
# =============================================================================
set -uo pipefail

# --------------------------- toggles (true/false) ----------------------------
INSTALL_NVIDIA=true          # akmod-nvidia + CUDA (RPM Fusion)
INSTALL_GAMING=true          # steam, wine, lutris, gamemode, mangohud, bottles
INSTALL_DEV=true             # VS Code, IntelliJ, git, deno, dotnet, docker
INSTALL_VIRT=true            # looking-glass, virt-manager, qemu-kvm, libvirt
INSTALL_OLLAMA=true
INSTALL_NITROSENSE=true      # linuwu-sense (Acer Nitro battery limit / fans)
INSTALL_PRINTER=true         # Epson L120 (cups + escpr)
INSTALL_DISTROBOX=true       # Ubuntu container for Cisco Packet Tracer
INSTALL_HELIUM=true          # Helium AppImage + Gear Lever
INSTALL_ICONS=true           # Desert-Dark-Icons (KDE Store / L4ki)
INSTALL_DOTFILES=true        # symlink ./config/* into ~/.config
# -----------------------------------------------------------------------------

FAILED=()
LOG="$HOME/fedora-install.log"
: > "$LOG"

c_blue=$'\e[1;34m'; c_red=$'\e[1;31m'; c_grn=$'\e[1;32m'; c_off=$'\e[0m'
step() { echo; echo "${c_blue}==> $*${c_off}"; }
ok()   { echo "${c_grn}  ok:${c_off} $*"; }
warn() { echo "${c_red}  !! $*${c_off}"; }

# try "description" cmd args...  -> runs, records failure, never aborts script
try() {
  local desc="$1"; shift
  if "$@" >>"$LOG" 2>&1; then ok "$desc"; else warn "$desc FAILED (see $LOG)"; FAILED+=("$desc"); fi
}

# Install packages one batch at a time, then report which ones are missing
dnf_install() {
  sudo dnf install -y --skip-unavailable "$@" >>"$LOG" 2>&1
  local missing=()
  for p in "$@"; do
    [[ "$p" == -* ]] && continue
    rpm -q "$p" >/dev/null 2>&1 || missing+=("$p")
  done
  if ((${#missing[@]})); then
    warn "not installed: ${missing[*]}"
    FAILED+=("pkg: ${missing[*]}")
  else
    ok "installed: $*"
  fi
}

# --------------------------------- sanity ------------------------------------
if [[ $EUID -eq 0 ]]; then
  echo "Run this as your normal user (it uses sudo when needed), not as root."; exit 1
fi
if ! ping -c1 -W3 1.1.1.1 >/dev/null 2>&1; then
  echo "No internet. On a TTY, connect with:  nmcli device wifi connect \"SSID\" --ask"; exit 1
fi
sudo -v || exit 1
FEDORA_VER="$(rpm -E %fedora)"
REPO_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

# ======================= 1. Repositories & core prep =========================
step "System update + base tools"
try "dnf update" sudo dnf upgrade -y --refresh
dnf_install dnf-plugins-core curl wget git unzip zstd tar jq

step "RPM Fusion (free + nonfree)"
try "RPM Fusion" sudo dnf install -y \
  "https://mirrors.rpmfusion.org/free/fedora/rpmfusion-free-release-${FEDORA_VER}.noarch.rpm" \
  "https://mirrors.rpmfusion.org/nonfree/fedora/rpmfusion-nonfree-release-${FEDORA_VER}.noarch.rpm"

step "Hyprland COPR (solopasha/hyprland)"
try "COPR solopasha/hyprland" sudo dnf copr enable -y solopasha/hyprland

step "Flatpak + Flathub"
dnf_install flatpak
try "Flathub remote" sudo flatpak remote-add --if-not-exists flathub https://flathub.org/repo/flathub.flatpakrepo

# ======================= 2. Hyprland desktop & plumbing ======================
step "Login manager (SDDM)"
dnf_install sddm
try "enable sddm" sudo systemctl enable sddm
try "graphical.target" sudo systemctl set-default graphical.target

step "Core window manager & interface"
dnf_install hyprland waybar kitty swww eww
# rofi-wayland was merged into rofi on newer Fedora; try both
sudo dnf install -y rofi-wayland >>"$LOG" 2>&1 || dnf_install rofi
# swaync's RPM name is SwayNotificationCenter
dnf_install SwayNotificationCenter

step "Wayland plumbing (portals, polkit, lock/idle)"
dnf_install xdg-desktop-portal-hyprland xdg-desktop-portal-gtk hyprpolkitagent \
  hyprlock hypridle libnotify ImageMagick

step "Audio (PipeWire), Bluetooth (BlueZ) and Wi-Fi (NetworkManager)"
dnf_install pipewire wireplumber pipewire-pulseaudio pipewire-alsa alsa-sof-firmware \
  bluez bluez-tools blueman pavucontrol \
  NetworkManager NetworkManager-wifi NetworkManager-tui
try "enable NetworkManager" sudo systemctl enable NetworkManager
try "enable bluetooth" sudo systemctl enable bluetooth
try "unblock radios" sudo rfkill unblock all
try "enable PipeWire user services" systemctl --user enable pipewire pipewire-pulse wireplumber

step "Bluetooth & audio TUIs (bluetui, wiremix)"
# blueman / pavucontrol above are the fallbacks if these fail to build
dnf_install cargo rust clang pipewire-devel dbus-devel pkgconf-pkg-config
mkdir -p "$HOME/.local/bin"
for crate in bluetui wiremix; do
  if ! command -v "$crate" >/dev/null 2>&1 && [[ ! -x "$HOME/.cargo/bin/$crate" ]]; then
    try "$crate (cargo)" cargo install --locked "$crate"
  fi
  [[ -x "$HOME/.cargo/bin/$crate" ]] && ln -sf "$HOME/.cargo/bin/$crate" "$HOME/.local/bin/$crate"
done

step "File manager & theming (Dolphin + Qt/GTK)"
dnf_install dolphin ark breeze-icon-theme kf6-kservice qt5ct qt6ct kvantum nwg-look

step "Everyday utilities"
dnf_install wl-clipboard cliphist grim slurp brightnessctl playerctl

step "Fonts"
dnf_install google-noto-sans-fonts google-noto-emoji-fonts fontconfig
if ! fc-list | grep -qi "GoMono"; then
  mkdir -p "$HOME/.local/share/fonts"
  tmp="$(mktemp -d)"
  if curl -fsSL -o "$tmp/Go-Mono.zip" \
      https://github.com/ryanoasis/nerd-fonts/releases/latest/download/Go-Mono.zip \
     && unzip -oq "$tmp/Go-Mono.zip" -d "$HOME/.local/share/fonts/GoMonoNF"; then
    fc-cache -f >>"$LOG" 2>&1; ok "GoMono Nerd Font"
  else warn "GoMono Nerd Font FAILED"; FAILED+=("GoMono Nerd Font"); fi
  rm -rf "$tmp"
else ok "GoMono Nerd Font already present"; fi

step "Power management (TLP)"
dnf_install tlp tlp-rdw
try "enable tlp" sudo systemctl enable tlp

step "Network: captive portal detection (campus Wi-Fi)"
dnf_install NetworkManager-config-connectivity-fedora

# ============================ 3. NVIDIA ======================================
if $INSTALL_NVIDIA; then
  step "NVIDIA drivers + CUDA"
  dnf_install akmod-nvidia xorg-x11-drv-nvidia-cuda
  echo "  Waiting for the kernel module to build (up to ~10 min)..."
  for i in $(seq 1 60); do
    if modinfo -F version nvidia >/dev/null 2>&1; then ok "nvidia module built"; break; fi
    sleep 10
  done
  modinfo -F version nvidia >/dev/null 2>&1 || { warn "nvidia module not ready yet. DON'T reboot until 'modinfo -F version nvidia' prints a version."; FAILED+=("nvidia module not built yet"); }
fi

# ============================ 4. Dev tools ===================================
if $INSTALL_DEV; then
  step "Development tools"
  # VS Code repo
  if [[ ! -f /etc/yum.repos.d/vscode.repo ]]; then
    try "VS Code key" sudo rpm --import https://packages.microsoft.com/keys/microsoft.asc
    echo -e "[code]\nname=Visual Studio Code\nbaseurl=https://packages.microsoft.com/yumrepos/vscode\nenabled=1\nautorefresh=1\ntype=rpm-md\ngpgcheck=1\ngpgkey=https://packages.microsoft.com/keys/microsoft.asc" \
      | sudo tee /etc/yum.repos.d/vscode.repo >/dev/null
  fi
  dnf_install code git dotnet-sdk-8.0 dotnet-sdk-9.0 dotnet-runtime-8.0 \
    gcc gcc-c++ make cargo rust openssl-devel alsa-lib-devel

  try "IntelliJ IDEA Community (Flatpak)" flatpak install -y flathub com.jetbrains.IntelliJ-IDEA-Community
  try "GitKraken (Flatpak)" flatpak install -y flathub com.axosoft.GitKraken

  if ! command -v deno >/dev/null 2>&1 && [[ ! -x "$HOME/.deno/bin/deno" ]]; then
    try "Deno" bash -c 'curl -fsSL https://deno.land/install.sh | sh -s -- -y'
  else ok "Deno already installed"; fi

  # Docker (replaces Laragon / SQL Server LocalDB)
  step "Docker (official repo)"
  if [[ ! -f /etc/yum.repos.d/docker-ce.repo ]]; then
    try "Docker repo" sudo dnf config-manager addrepo --from-repofile=https://download.docker.com/linux/fedora/docker-ce.repo
  fi
  dnf_install docker-ce docker-ce-cli containerd.io docker-buildx-plugin docker-compose-plugin
  try "enable docker" sudo systemctl enable --now docker
  try "docker group" sudo usermod -aG docker "$USER"
fi

step "CLI tools"
dnf_install zoxide fastfetch chafa yt-dlp smartmontools gsmartcontrol
# Full FFmpeg from RPM Fusion
try "FFmpeg (full codecs)" sudo dnf install -y ffmpeg --allowerasing
if command -v cargo >/dev/null 2>&1; then
  try "ytm-rs (cargo)" cargo install ytm-rs
fi

if $INSTALL_OLLAMA; then
  step "Ollama"
  if ! command -v ollama >/dev/null 2>&1; then
    try "Ollama" bash -c 'curl -fsSL https://ollama.com/install.sh | sh'
  else ok "Ollama already installed"; fi
fi

# ======================= 5. Media, apps & utilities ==========================
step "Media & everyday apps"
dnf_install mpv obs-studio qbittorrent openshot okular pdfarranger gwenview p7zip p7zip-plugins unrar
try "Discord (Flatpak)" flatpak install -y flathub com.discordapp.Discord
try "Spotify (Flatpak)" flatpak install -y flathub com.spotify.Client

if $INSTALL_HELIUM; then
  step "Helium browser (AppImage) + Gear Lever"
  try "Gear Lever (Flatpak)" flatpak install -y flathub it.mijorus.gearlever
  mkdir -p "$HOME/Applications"
  if ! ls "$HOME"/Applications/*elium*.AppImage >/dev/null 2>&1; then
    url="$(curl -fsSL https://api.github.com/repos/imputnet/helium-linux/releases/latest \
           | jq -r '.assets[].browser_download_url' | grep -i 'x86_64.*AppImage$' | head -n1)"
    if [[ -n "$url" ]] && curl -fL -o "$HOME/Applications/$(basename "$url")" "$url"; then
      chmod +x "$HOME/Applications/"*.AppImage
      ok "Helium downloaded. Open it with Gear Lever once to add it to Rofi."
    else warn "Helium download FAILED (get it from github.com/imputnet/helium-linux)"; FAILED+=("Helium AppImage"); fi
  else ok "Helium AppImage already present"; fi
fi

# ============================ 6. Gaming ======================================
if $INSTALL_GAMING; then
  step "Gaming stack"
  dnf_install steam wine winetricks lutris gamemode mangohud
  try "Bottles (Flatpak)" flatpak install -y flathub com.usebottles.bottles
  try "gamemode group" sudo usermod -aG gamemode "$USER"
fi

# ======================= 7. Virtualization / Looking Glass ===================
if $INSTALL_VIRT; then
  step "Virtualization + Looking Glass"
  dnf_install qemu-kvm libvirt virt-manager looking-glass-client
  try "enable libvirtd" sudo systemctl enable libvirtd
  try "libvirt/kvm groups" sudo usermod -aG libvirt,kvm "$USER"
  echo "f /dev/shm/looking-glass 0660 $USER kvm -" | sudo tee /etc/tmpfiles.d/10-looking-glass.conf >/dev/null
  try "tmpfiles (looking-glass)" sudo systemd-tmpfiles --create /etc/tmpfiles.d/10-looking-glass.conf
fi

# ===================== 8. Hardware & special setup ===========================
if $INSTALL_PRINTER; then
  step "Epson L120 printer"
  dnf_install cups epson-inkjet-printer-escpr
  try "enable cups" sudo systemctl enable --now cups
fi

if $INSTALL_DISTROBOX; then
  step "Distrobox (Cisco Packet Tracer)"
  dnf_install distrobox podman
  if ! distrobox list 2>/dev/null | grep -qw ubuntu; then
    try "Ubuntu 24.04 container" distrobox create -Y -i ubuntu:24.04 -n ubuntu
  else ok "ubuntu container already exists"; fi
  echo "  NOTE: download the Packet Tracer .deb from netacad.com yourself, then inside"
  echo "        the container: distrobox enter ubuntu -> sudo apt install ./PacketTracer*.deb"
  echo "        -> distrobox-export --app packettracer"
fi

if $INSTALL_NITROSENSE; then
  step "Acer NitroSense (linuwu-sense)"
  dnf_install dkms kernel-devel kernel-headers make gcc git
  if [[ ! -d "$HOME/Linuwu-Sense" ]]; then
    try "clone Linuwu-Sense" git clone https://github.com/0x7375646F/Linuwu-Sense.git "$HOME/Linuwu-Sense"
  fi
  if [[ -d "$HOME/Linuwu-Sense" ]]; then
    try "build Linuwu-Sense" make -C "$HOME/Linuwu-Sense"
    try "install Linuwu-Sense" sudo make -C "$HOME/Linuwu-Sense" install
  fi
fi

# ====================== 9. Icons & dotfiles ==================================
install_icons() {
  local tmp src rc=1
  tmp="$(mktemp -d)"
  if git clone --depth 1 --filter=blob:none --sparse \
       https://github.com/L4ki/Desert-Plasma-Themes.git "$tmp/repo" \
     && git -C "$tmp/repo" sparse-checkout set "Desert Icons Themes"; then
    src="$(find "$tmp/repo" -type d -name 'Desert-Dark-Icons' | head -n1)"
    if [[ -n "$src" ]]; then
      mkdir -p "$HOME/.local/share/icons"
      rm -rf "$HOME/.local/share/icons/Desert-Dark-Icons"
      cp -r "$src" "$HOME/.local/share/icons/" && rc=0
      gtk-update-icon-cache -f "$HOME/.local/share/icons/Desert-Dark-Icons" >/dev/null 2>&1 || true
    fi
  fi
  rm -rf "$tmp"
  return $rc
}

if $INSTALL_ICONS; then
  step "Icon theme: Desert-Dark-Icons"
  dnf_install gtk-update-icon-cache
  try "Desert-Dark-Icons" install_icons
fi

if $INSTALL_DOTFILES; then
  step "Dotfiles (symlinked from $REPO_DIR/config)"
  if [[ ! -d "$REPO_DIR/config" ]]; then
    warn "no config/ folder next to install.sh, skipping"; FAILED+=("dotfiles: config/ missing")
  else
    backup="$HOME/.config-backup-$(date +%Y%m%d-%H%M%S)"
    mkdir -p "$HOME/.config"
    for src in "$REPO_DIR"/config/*/; do
      name="$(basename "$src")"
      [[ "$name" == "bashrc.d" ]] && continue
      dest="$HOME/.config/$name"
      if [[ -e "$dest" && ! -L "$dest" ]]; then mkdir -p "$backup"; mv "$dest" "$backup/"; fi
      ln -sfn "${src%/}" "$dest"
    done
    mkdir -p "$HOME/.bashrc.d"
    ln -sfn "$REPO_DIR/config/bashrc.d/theme.sh" "$HOME/.bashrc.d/theme.sh"
    mkdir -p "$HOME/Pictures/wallpapers" "$HOME/Pictures/Screenshots"
    # copy the whole wallpapers/ tree (nord/, gruvbox/, ...) without overwriting existing files
    cp -rn "$REPO_DIR/wallpapers/." "$HOME/Pictures/wallpapers/" 2>/dev/null
    rm -f "$HOME/Pictures/wallpapers/.gitkeep"
    command -v kbuildsycoca6 >/dev/null 2>&1 && kbuildsycoca6 >/dev/null 2>&1
    ok "configs linked (old ones backed up to $backup if any existed)"
    find "$HOME/Pictures/wallpapers" -type f \( -iname '*.png' -o -iname '*.jpg' -o -iname '*.jpeg' -o -iname '*.webp' \) 2>/dev/null | grep -q . \
      || warn "no wallpapers found, add images to the repo's wallpapers/ folder or ~/Pictures/wallpapers"
  fi
fi

# ================================ summary ====================================
step "Done"
if ((${#FAILED[@]})); then
  warn "These need attention (details in $LOG):"
  printf '   - %s\n' "${FAILED[@]}"
else
  ok "Everything installed cleanly."
fi

cat <<'EOF'

Next steps:
  * Configs are symlinked from this folder. Keep it (don't delete the clone).
  * Change the wallpaper any time with Super + W (the lock screen follows it).
  * Log in via SDDM, pick the Hyprland session, then press Super + F1 for the cheatsheet.
  * New group memberships (docker, libvirt, kvm, gamemode) need a re-login.
  * Add ~/.cargo/bin and ~/.deno/bin to your PATH if they aren't already.
  * If NVIDIA was installed, confirm `modinfo -F version nvidia` prints a version
    BEFORE rebooting.
EOF

read -rp $'\nReboot now? [y/N] ' ans </dev/tty || ans=n
[[ "$ans" =~ ^[Yy]$ ]] && sudo reboot
