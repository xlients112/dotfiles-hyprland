#!/usr/bin/env bash
set -euo pipefail

DOTFILES_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
CONFIG_DIR="${XDG_CONFIG_HOME:-$HOME/.config}"
BIN_DIR="$HOME/.local/bin"
PICTURES_DIR="$HOME/Pictures"
FONT_DIR="$HOME/.local/share/fonts"
BACKUP_DIR="$HOME/.dotfiles-backup/$(date +%Y%m%d-%H%M%S)"

# Paket wajib di Termux native (hyprland & aquamarine sengaja dipisah karena dari build unofficial)
REQUIRED_PKGS=(
  alacritty
  quickshell
  swaybg
  ffmpeg
  rofi
  zenity
)

# Paket opsional (aktifkan kalau memang dipakai di skrip/config kamu)
OPTIONAL_PKGS=(
  mpv
  pcmanfm
  jq
  python
)

log()  { printf "\033[1;32m[+]\033[0m %s\n" "$*"; }
warn() { printf "\033[1;33m[!]\033[0m %s\n" "$*"; }
err()  { printf "\033[1;31m[x]\033[0m %s\n" "$*" >&2; }

require_termux() {
  if [[ -z "${PREFIX:-}" || ! -d "$PREFIX" ]]; then
    err "Skrip ini dirancang untuk Termux native (\$PREFIX tidak ditemukan)."
    exit 1
  fi
}

check_unofficial_hyprland() {
  log "Mengecek dependensi unofficial (hyprland & aquamarine)..."
  local missing=0
  if ! command -v Hyprland >/dev/null 2>&1 && ! command -v hyprland >/dev/null 2>&1; then
    warn "hyprland belum terdeteksi di PATH. Pastikan sudah terpasang dari build GitHub unofficial."
    missing=1
  fi
  if ! pkg list-installed 2>/dev/null | grep -qE '^aquamarine/'; then
    warn "Paket 'aquamarine' tidak terdeteksi di database pkg (wajar jika di-build manual/source)."
  fi
  if [[ "$missing" -eq 1 ]]; then
    warn "Lanjut install dotfiles tetap bisa, tapi sesi Hyprland baru jalan setelah build unofficial terpasang."
  fi
}

install_packages() {
  log "Mengupdate repo Termux & menginstall paket wajib..."
  pkg update -y
  pkg install -y "${REQUIRED_PKGS[@]}"

  if [[ "${INSTALL_OPTIONAL:-0}" == "1" ]]; then
    log "Menginstall paket opsional..."
    pkg install -y "${OPTIONAL_PKGS[@]}"
  fi
}

backup_and_link() {
  local src="$1"
  local dst="$2"

  mkdir -p "$(dirname "$dst")"

  if [[ -L "$dst" ]]; then
    rm -f "$dst"
  elif [[ -e "$dst" ]]; then
    mkdir -p "$BACKUP_DIR"
    warn "Backup $dst -> $BACKUP_DIR/"
    mv "$dst" "$BACKUP_DIR/"
  fi

  ln -sfn "$src" "$dst"
  log "Link: $dst -> $src"
}

setup_dirs() {
  mkdir -p "$CONFIG_DIR" "$BIN_DIR" "$PICTURES_DIR" "$FONT_DIR"
}

install_configs() {
  log "Memasang konfigurasi ke $CONFIG_DIR ..."

  local items=(
    "alacritty"
    "clean"
    "hypr"
    "mpv"
    "pcmanfm"
    "quickshell"
    "rofi"
  )

  for item in "${items[@]}"; do
    if [[ -e "$DOTFILES_DIR/config/$item" ]]; then
      backup_and_link "$DOTFILES_DIR/config/$item" "$CONFIG_DIR/$item"
    else
      warn "Lewati config/$item (tidak ditemukan)"
    fi
  done
}

install_bin() {
  log "Memasang skrip ke $BIN_DIR ..."
  for script in "$DOTFILES_DIR/bin/"*; do
    [[ -e "$script" ]] || continue
    chmod +x "$script"
    local name
    name="$(basename "$script")"
    backup_and_link "$script" "$BIN_DIR/$name"
  done

  if [[ -f "$DOTFILES_DIR/config/clean/launch_bar" ]]; then
    chmod +x "$DOTFILES_DIR/config/clean/launch_bar"
  fi
  find "$DOTFILES_DIR/config/clean/eww/scripts" -type f -name "*.sh" -exec chmod +x {} + 2>/dev/null || true
}

install_pictures() {
  local src="$DOTFILES_DIR/Pictures/wallpapers"
  local dst="$PICTURES_DIR/wallpapers"

  if [[ -d "$src" ]]; then
    mkdir -p "$dst"
    mv "$src/"* "$dst/" 2>/dev/null || true
    log "Wallpaper dipindahkan ke $dst"
  else
    warn "Folder wallpaper tidak ditemukan: $src"
  fi
}


install_fonts() {
  log "Menyalin font dari config/clean..."
  local copied=0
  for font in "$DOTFILES_DIR/config/clean/"*.otf "$DOTFILES_DIR/config/clean/"*.ttf; do
    [[ -f "$font" ]] || continue
    cp -f "$font" "$FONT_DIR/"
    copied=1
  done

  if [[ "$copied" -eq 1 ]] && command -v fc-cache >/dev/null 2>&1; then
    fc-cache -f "$FONT_DIR" >/dev/null 2>&1 || true
    log "Font cache diperbarui di $FONT_DIR"
  fi
}

main() {
  require_termux
  check_unofficial_hyprland

  if [[ "${SKIP_PKG:-0}" != "1" ]]; then
    install_packages
  else
    warn "SKIP_PKG=1: melewati instalasi paket pkg."
  fi

  setup_dirs
  install_configs
  install_bin
  install_pictures
  install_fonts

  echo ""
  log "Selesai! Backup (jika ada) disimpan di: $BACKUP_DIR"
  echo "Catatan:"
  echo "  - Pastikan ~/bin ada di PATH (export PATH=\"\$HOME/bin:\$PATH\")."
  echo "  - hyprland & aquamarine tidak diinstall lewat skrip ini."
  echo "  - Jalankan 'INSTALL_OPTIONAL=1 ./install.sh' jika ingin pasang paket opsional."
}

main "$@"
