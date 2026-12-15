#!/usr/bin/env bash

set -euo pipefail

version="2.0.0"

workdir="$(mktemp -d)"
trap 'rm -rf "${workdir}"' EXIT
cd "${workdir}"
gh release download ${version} -R qrac/soroemono -p "SOROEMONO_v${version}.zip"
unzip SOROEMONO_v${version}.zip -d SOROEMONO

case "$(uname -s)" in
  Linux*)
    mkdir -p ${HOME}/.local/share/fonts
    mv -f SOROEMONO/*.ttf ${HOME}/.local/share/fonts
    fc-cache -fv
    ;;
  Darwin*)
    mkdir -p ${HOME}/Library/Fonts
    mv -f SOROEMONO/*.ttf ${HOME}/Library/Fonts
    ;;
esac

