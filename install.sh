#!/usr/bin/env bash
set -euo pipefail

# One-command installer for OrthoCraft (macOS & Linux).
# Usage:
#   curl -fsSL https://raw.githubusercontent.com/DrParraLabs/OrthoCraft/main/scripts/install.sh | bash

REPO_URL="https://github.com/DrParraLabs/OrthoCraft.git"
INSTALL_DIR="${ORTHOCRAFT_DIR:-$HOME/OrthoCraft}"
OS="$(uname -s)"

echo "==> Installing OrthoCraft ($OS)"

if [[ "$OS" == "Darwin" ]]; then
  if ! xcode-select -p >/dev/null 2>&1; then
    echo "Installing Xcode Command Line Tools (required for compiling)…"
    xcode-select --install || true
    echo "Please finish the Xcode Command Line Tools prompt, then re-run this command."
    exit 1
  fi
elif [[ "$OS" == "Linux" ]]; then
  if command -v apt-get >/dev/null 2>&1; then
    echo "==> Ensuring native build dependencies (apt)…"
    sudo apt-get update -y
    sudo apt-get install -y \
      git curl build-essential pkg-config \
      libdbus-1-dev libgtk-3-dev libxkbcommon-dev libwayland-dev libssl-dev
  elif command -v dnf >/dev/null 2>&1; then
    echo "==> Ensuring native build dependencies (dnf)…"
    sudo dnf install -y \
      git curl gcc gcc-c++ make pkgconfig \
      dbus-devel gtk3-devel libxkbcommon-devel wayland-devel openssl-devel
  fi
else
  echo "Unsupported OS for install.sh: $OS"
  echo "On Windows, use PowerShell: irm https://raw.githubusercontent.com/DrParraLabs/OrthoCraft/main/scripts/install.ps1 | iex"
  exit 1
fi

if ! command -v git >/dev/null 2>&1; then
  echo "Error: git is required but not installed."
  exit 1
fi

if ! command -v cargo >/dev/null 2>&1; then
  echo "==> Installing Rust (rustup)…"
  curl --proto '=https' --tlsv1.2 -sSf https://sh.rustup.rs | sh -s -- -y
  # shellcheck disable=SC1091
  source "$HOME/.cargo/env"
fi

if [[ -d "$INSTALL_DIR/.git" ]]; then
  echo "==> Updating existing clone at $INSTALL_DIR…"
  git -C "$INSTALL_DIR" pull --ff-only
else
  echo "==> Cloning OrthoCraft into $INSTALL_DIR…"
  git clone "$REPO_URL" "$INSTALL_DIR"
fi

echo "==> Building OrthoCraft (release)… this takes ~2-3 minutes on first install."
(cd "$INSTALL_DIR" && cargo build --release --bin OrthoCraft)

if [[ "$OS" == "Darwin" ]]; then
  "$INSTALL_DIR/scripts/install_macos_app.sh"
elif [[ "$OS" == "Linux" ]]; then
  "$INSTALL_DIR/scripts/install_linux_app.sh"
fi

echo ""
echo "✓ OrthoCraft is installed!"
echo "  Future updates can be installed in 1 click inside the app via the \"Actualizar\" button."
