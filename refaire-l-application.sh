#!/bin/zsh
# Refabrique Port-Mirabelle.app a partir du dossier projet
cd "$(dirname "$0")" && zsh outils/construire_app.sh "${1:-$(pwd)}"
