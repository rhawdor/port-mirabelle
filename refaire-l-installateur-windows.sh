#!/bin/zsh
# Refabrique Port-Mirabelle-Installation.exe a partir du dossier projet (quelques minutes)
cd "$(dirname "$0")" && zsh outils/windows/construire_installateur.sh "${1:-$(pwd)}"
