#!/usr/bin/env bash
set -euo pipefail

REPO_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
MODE="copy"
INSTALL_PKGS=0

usage() {
  cat <<'EOF'
Usage: ./install.sh [options]

Options:
  --symlink       Symlink files from repo into $HOME instead of copying
  --copy          Copy files from repo into $HOME (default)
  --with-pkgs     Install required and optional Arch packages via pacman
  -h, --help      Show this help message
EOF
}

while [[ $# -gt 0 ]]; do
  case "$1" in
    --symlink)
      MODE="symlink"
      shift
      ;;
    --copy)
      MODE="copy"
      shift
      ;;
    --with-pkgs)
      INSTALL_PKGS=1
      shift
      ;;
    -h|--help)
      usage
      exit 0
      ;;
    *)
      echo "Unknown option: $1" >&2
      usage >&2
      exit 1
      ;;
  esac
done

install_file() {
  local src="$1"
  local dest="$2"

  if [[ ! -e "$src" ]]; then
    echo "Skipping missing source file: $src" >&2
    return
  fi

  mkdir -p "$(dirname "$dest")"

  if [[ "$MODE" == "symlink" ]]; then
    ln -sfn "$src" "$dest"
    echo "Linked: $dest -> $src"
  else
    cp -f "$src" "$dest"
    echo "Copied: $src -> $dest"
  fi
}

if [[ "$INSTALL_PKGS" -eq 1 ]]; then
  echo "Installing packages via pacman..."
  sudo pacman -S --needed \
    xorg-server xorg-xinit openbox tint2 picom lxqt-policykit xorg-xrandr \
    fastfetch libnotify obconf firefox konsole dolphin
fi

install_file "$REPO_DIR/.bashrc" "$HOME/.bashrc"
install_file "$REPO_DIR/.xinitrc" "$HOME/.xinitrc"
install_file "$REPO_DIR/.config/openbox/autostart" "$HOME/.config/openbox/autostart"
install_file "$REPO_DIR/.config/openbox/menu.xml" "$HOME/.config/openbox/menu.xml"
install_file "$REPO_DIR/.config/openbox/rc.xml" "$HOME/.config/openbox/rc.xml"
install_file "$REPO_DIR/.local/bin/openbox-app" "$HOME/.local/bin/openbox-app"
install_file "$REPO_DIR/.local/bin/openbox-session" "$HOME/.local/bin/openbox-session"
install_file "$REPO_DIR/.local/bin/hdmi-dp-mirror.sh" "$HOME/.local/bin/hdmi-dp-mirror.sh"

chmod +x \
  "$HOME/.xinitrc" \
  "$HOME/.config/openbox/autostart" \
  "$HOME/.local/bin/openbox-app" \
  "$HOME/.local/bin/openbox-session" \
  "$HOME/.local/bin/hdmi-dp-mirror.sh"

echo "Done ($MODE mode). Run 'source ~/.bashrc' to refresh PATH in Bash."
