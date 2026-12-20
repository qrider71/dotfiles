#!/usr/bin/env bash
# Installs personal shell configuration. Idempotent; primarily used by
# VS Code Dev Containers ("dotfiles.repository"), also usable on Linux hosts.
set -euo pipefail

DOTFILES_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
BACKUP_DIR="$HOME/.dotfiles-backup/$(date +%Y%m%d-%H%M%S)"

link() {
  local src="$DOTFILES_DIR/$1" dest="$HOME/$2"
  mkdir -p "$(dirname "$dest")"
  if [ -L "$dest" ] && [ "$(readlink "$dest")" = "$src" ]; then
    return
  fi
  if [ -e "$dest" ] || [ -L "$dest" ]; then
    mkdir -p "$BACKUP_DIR"
    mv "$dest" "$BACKUP_DIR/"
  fi
  ln -s "$src" "$dest"
  echo "linked $dest"
}

link zsh/zshrc .zshrc
link tmux/tmux.conf .tmux.conf
link git/gitconfig .gitconfig.dotfiles
link starship/starship.toml .config/starship.toml

# Include shared git settings without replacing a .gitconfig that VS Code may
# have copied into the container (credential helper forwarding).
if ! git config --global --get-all include.path 2>/dev/null | grep -qx "$HOME/.gitconfig.dotfiles"; then
  git config --global --add include.path "$HOME/.gitconfig.dotfiles"
fi

if ! command -v starship >/dev/null 2>&1 && [ "$(uname -s)" = "Linux" ]; then
  if command -v apt-get >/dev/null 2>&1 && sudo -n true 2>/dev/null; then
    sudo apt-get update -qq && sudo DEBIAN_FRONTEND=noninteractive apt-get install -y -qq starship >/dev/null 2>&1 \
      || echo "starship not installed (apt failed); prompt falls back to default"
  else
    echo "starship not installed (no passwordless sudo); prompt falls back to default"
  fi
fi

echo "dotfiles installed"
