# Commun a l'iPhone et a Android, a charger avec « source » : copie le jeu dans $T/jeu, images reduites, reglages de Godot a part
# attend R (le depot), T (dossier de travail) et P (dossier des reglages d'export) ; fournit G, V, CODE, X et godot_
G="${GODOT:-$R/moteur/app/Godot.app/Contents/MacOS/Godot}"; [[ -x "$G" ]] || { echo "Godot introuvable : $G"; exit 1; }
N="$("$G" --version | cut -d. -f1-2)"; X=""; M="$("$G" --version | sed -E 's/^([0-9.]+\.[a-z]+[0-9]*)\..*/\1/')"
for d in "${MODELES:-}" "$HOME/Library/Application Support/Godot/export_templates/$M" "$HOME/.local/share/godot/export_templates/$M"; do [[ -n "$d" && -f "$d/version.txt" ]] && { X="$d"; break; }; done
[[ -n "$X" ]] || { echo "Modeles d'export Godot $M introuvables (dans Godot : Editeur, Gerer les modeles d'exportation)"; exit 1; }
V="$(sed -n 's/^config\/version="\(.*\)"/\1/p' "$R/godot/project.godot")"; IFS=. read -r a b c <<< "$V"; CODE=$((a * 10000 + ${b:-0} * 100 + ${c:-0}))
export COPYFILE_DISABLE=1; echo "copie du jeu"; mkdir "$T/jeu"; (cd "$R/godot" && tar cf - --exclude=./.godot/editor --exclude=./.godot/shader_cache .) | (cd "$T/jeu" && tar xf -)
sed -e "s/VERSION_/$V/" -e "s/CODE_/$CODE/" "$P/export_presets.cfg" > "$T/jeu/export_presets.cfg"
export XDG_CONFIG_HOME="$T/maison" XDG_DATA_HOME="$T/maison" XDG_CACHE_HOME="$T/maison" # les reglages de ton editeur ne sont pas touches
# sur Mac, Godot ignore ces variables et suit HOME
for d in godot Godot "Library/Application Support/Godot"; do mkdir -p "$T/maison/$d"; printf '%s\n' '[gd_resource type="EditorSettings" format=3]' '' '[resource]' "export/android/java_sdk_path = \"${J:-}\"" "export/android/android_sdk_path = \"${SDK:-}\"" > "$T/maison/$d/editor_settings-$N.tres"; done
godot_() { HOME="$T/maison" "$G" --headless --path "$T/jeu" "$@"; }
importer() { godot_ --import > "$T/import.log" 2>&1 || { tail -20 "$T/import.log"; exit 1; }; }
echo "preparation des images"; importer; godot_ -s res://outils/mobile/cuire.gd
rm -rf "$T/jeu/humains/tex" "$T/jeu/textures" "$T/jeu/humains/.gdignore"; importer
