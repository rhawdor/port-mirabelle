#!/bin/zsh
# Fabrique l'installateur Windows depuis un Mac
# usage : zsh outils/windows/construire_installateur.sh DOSSIER_DE_SORTIE
set -e; export LC_ALL=en_US.UTF-8 # sans UTF-8, makensis plante (bad_alloc)
R="${0:A:h:h:h}"; S="${${1:?donne le dossier ou creer l installateur}:A}"; X="$R/moteur-windows"; V="$(sed -n 's/^config\/version="\(.*\)"/\1/p' "$R/godot/project.godot")"
T="$(mktemp -d)"; trap 'rm -rf "${T:?}"' EXIT
cp -Rc "$R/godot" "$T/jeu" 2>/dev/null || cp -R "$R/godot" "$T/jeu"
rm -rf "$T/jeu/.godot/editor" "$T/jeu/.godot/shader_cache"; find "$T/jeu" -name .DS_Store -delete
cp "$X/Godot_v4.8-stable_win64.exe" "$T/jeu/Port-Mirabelle.exe"
NSISDIR="$X/nsis/share/nsis" "$X/nsis/bin/makensis" -V2 -INPUTCHARSET UTF8 "-DSOURCE=$T/jeu" "-DSORTIE=$S/Port-Mirabelle-Installation.exe" "-DVERSION=$V" "-DICI=$R/outils/windows" "$R/outils/windows/installateur.nsi"
echo "installateur pret : $S/Port-Mirabelle-Installation.exe"
