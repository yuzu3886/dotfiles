#!/usr/bin/env bash

set -euo pipefail

DOTFILES_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd -P)"
FAILED=0

symlink() {
  local file="${DOTFILES_DIR}/home/$1"
  local link="${HOME}/$1"

  if [ ! -e "${file}" ]; then
    echo "ERROR: ${file} does not exist" >&2
    FAILED=1
    return 0
  fi

  if [ "$(readlink "${link}")" = "${file}" ]; then
    return 0
  fi

  if ! mkdir -p "${link%/*}"; then
    FAILED=1
    return 0
  fi

  if [ -e "${link}" ] || [ -L "${link}" ]; then
    mv "${link}" "${link}.bak.$(date +%Y%m%d%H%M%S)"
  fi

  ln -sn "${file}" "${link}"
}

symlink ".zprofile"
symlink ".zshrc"
symlink ".config/git"
symlink ".config/nvim"
symlink ".config/tig"
symlink ".config/tmux"
symlink ".config/vim"
symlink ".local/share/zsh/functions/zpk"

case "$(uname -s)" in
  Linux*)
    symlink ".config/autostart/org.fcitx.Fcitx5.desktop"
    symlink ".config/emptty"
    symlink ".config/environment.d/fcitx5.conf"
    symlink ".config/fontconfig"
    symlink ".config/foot"
    symlink ".config/fuzzel"
    symlink ".config/niri"
    symlink ".config/systemd/user/fcitx5.service"
    symlink ".config/systemd/user/swaybg.service"
    symlink ".config/systemd/user/swayidle-sleep.service"
    symlink ".config/systemd/user/swayidle.service"
    symlink ".config/waybar"
    symlink ".local/share/fcitx5/addon/waybar.conf"
    symlink ".local/share/fcitx5/lua/waybar/main.lua"
    ;;
  Darwin*)
    ;;
esac

exit "${FAILED}"
