#!/bin/bash
# Fabrique le projet Xcode pour iPhone et iPad ; Xcode l'installe ensuite sur l'appareil
# usage : EQUIPE=ABCDE12345 bash outils/ios/construire_xcode.sh DOSSIER_DE_SORTIE
# EQUIPE : identifiant d'equipe Apple (10 caracteres). On peut aussi choisir l'equipe dans Xcode ensuite
set -euo pipefail
R="$(cd "$(dirname "$0")/../.." && pwd)"; S="$(cd "${1:?donne le dossier ou creer le projet}" && pwd)"; O="$S/Port-Mirabelle-iPhone"
E="${EQUIPE:-XXXXXXXXXX}"; I="${IDENTIFIANT:-local.port-mirabelle.jeu}"
if [[ -e "$O" ]]; then [[ -d "$O/Port-Mirabelle.xcodeproj" ]] || { echo "$O existe et ne vient pas de ce script : je n'y touche pas"; exit 1; }; fi
T="$(mktemp -d)"; trap 'rm -rf "${T:?}"' EXIT
P="$R/outils/ios"; source "$R/outils/mobile/preparer.sh"
[[ -f "$X/ios.zip" ]] || { echo "Modele iOS introuvable dans $X"; exit 1; }
sed -e "s/EQUIPE_/$E/" -e "s/IDENTIFIANT_/$I/" "$T/jeu/export_presets.cfg" > "$T/reglages"; mv "$T/reglages" "$T/jeu/export_presets.cfg"
printf '%s\n' "custom_template/debug=\"$X/ios.zip\"" "custom_template/release=\"$X/ios.zip\"" >> "$T/jeu/export_presets.cfg"
godot_ -s res://outils/mobile/icone_ios.gd; importer
echo "fabrication"; mkdir "$T/projet"
godot_ --export-release iOS "$T/projet/Port-Mirabelle.ipa" > "$T/export.log" 2>&1 || { grep -v '%' "$T/export.log" | tail -30; exit 1; }
[[ -d "$T/projet/Port-Mirabelle.xcodeproj" ]] || { tail -30 "$T/export.log"; exit 1; }
rm -rf "${O:?}"; mv "$T/projet" "$O"; echo "projet pret : $O/Port-Mirabelle.xcodeproj"
