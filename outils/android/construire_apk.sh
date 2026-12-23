#!/bin/bash
# Fabrique Port-Mirabelle.apk pour les telephones et tablettes Android (64 bits)
# usage : bash outils/android/construire_apk.sh DOSSIER_DE_SORTIE
# GODOT, ANDROID_HOME et JAVA_HOME se choisissent par variables d'environnement
set -euo pipefail
R="$(cd "$(dirname "$0")/../.." && pwd)"; S="$(cd "${1:?donne le dossier ou creer l application}" && pwd)"
SDK="${ANDROID_HOME:-$HOME/Library/Android/sdk}"
J="${JAVA_HOME:-$(/usr/libexec/java_home 2>/dev/null || dirname "$(dirname "$(readlink -f "$(command -v javac || command -v java)")")")}"
[[ -d "$SDK/build-tools" && -d "$SDK/platform-tools" ]] || { echo "SDK Android introuvable (build-tools et platform-tools) : $SDK"; exit 1; }
[[ -x "$J/bin/keytool" ]] || { echo "Java introuvable : $J"; exit 1; }
T="$(mktemp -d)"; trap 'rm -rf "${T:?}"' EXIT
# la cle de signature reste hors du depot : il faut toujours la meme pour mettre a jour une application installee
CLE="${CLE_ANDROID:-$HOME/.port-mirabelle/android.keystore}"
if [[ ! -f "$CLE" ]]; then mkdir -p "$(dirname "$CLE")"; "$J/bin/keytool" -genkeypair -keystore "$CLE" -storepass android -alias androiddebugkey -keypass android -keyalg RSA -keysize 2048 -validity 10000 -dname "CN=Port-Mirabelle" >/dev/null 2>&1; echo "cle de signature creee : $CLE (a garder)"; fi
P="$R/outils/android"; source "$R/outils/mobile/preparer.sh"
printf '%s\n' "custom_template/debug=\"$X/android_debug.apk\"" "custom_template/release=\"$X/android_release.apk\"" "keystore/debug=\"$CLE\"" 'keystore/debug_user="androiddebugkey"' 'keystore/debug_password="android"' "keystore/release=\"$CLE\"" 'keystore/release_user="androiddebugkey"' 'keystore/release_password="android"' >> "$T/jeu/export_presets.cfg"
echo "fabrication"
godot_ --export-release Android "$T/Port-Mirabelle.apk" > "$T/export.log" 2>&1 || { grep -vE '^\[|%' "$T/export.log" | tail -30; exit 1; }
[[ -f "$T/Port-Mirabelle.apk" ]] || { tail -30 "$T/export.log"; exit 1; }
mv "$T/Port-Mirabelle.apk" "$S/Port-Mirabelle.apk"; echo "application prete : $S/Port-Mirabelle.apk"
