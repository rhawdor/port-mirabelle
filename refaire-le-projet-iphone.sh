#!/bin/bash
# Refabrique le projet Xcode de Port-Mirabelle pour iPhone et iPad (quelques minutes)
cd "$(dirname "$0")" && bash outils/ios/construire_xcode.sh "${1:-$(pwd)}"
