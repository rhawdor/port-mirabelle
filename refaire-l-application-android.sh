#!/bin/bash
# Refabrique Port-Mirabelle.apk a partir du dossier projet (quelques minutes)
cd "$(dirname "$0")" && bash outils/android/construire_apk.sh "${1:-$(pwd)}"
