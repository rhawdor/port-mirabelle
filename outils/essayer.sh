#!/bin/bash
# Verifie le jeu sans toucher aux vraies sauvegardes ni salir le depot. Linux ; mode d'emploi : docs/essais.md
#   outils/essayer.sh prepare                     telecharge le moteur s'il manque, copie le projet et l'importe
#   outils/essayer.sh syntaxe [fichier...]        erreurs de syntaxe, sans lancer le jeu (sans rien : les .gd modifies)
#   outils/essayer.sh "--pville" "--phistoire"    un essai par argument, ensemble ; DELAI=100 secondes au plus chacun
#   outils/essayer.sh --image "--pville --vues=place"   avec affichage logiciel (2 a 3 minutes : DELAI=280) ; images dans $T/images
T="${ESSAIS:-${TMPDIR:-/tmp}/port-mirabelle-essais}"; R="$(cd "$(dirname "$0")/.." && pwd)"; G="${GODOT:-$T/godot}"; J="$T/projet"; mkdir -p "$T/images"
copier() { mkdir -p "$J"; cp -ru "$R/godot/." "$J/"; } # le cache .godot d'import reste dans la copie
nouveaux() { [ -z "$(find "$R/godot" -name '*.gd' 2>/dev/null | while read -r f; do [ -e "$f.uid" ] || echo 1; done)" ] || importer; } # un nouveau script : son nom de classe n'est connu qu'apres import
moteur() { [ -x "$G" ] && return; V=Godot_v4.8-stable_linux.x86_64; curl -fsSL -o "$T/g.zip" "https://github.com/godotengine/godot/releases/download/4.8-stable/$V.zip" && unzip -oq "$T/g.zip" -d "$T" && mv "$T/$V" "$G" && rm "$T/g.zip"; }
importer() { timeout 300 "$G" --headless --path "$J" --import > "$T/import.log" 2>&1; for f in $(cd "$J" && find . -name '*.gd.uid' -not -path './.godot/*'); do [ -e "$R/godot/$f" ] || { cp "$J/$f" "$R/godot/$f"; echo "a ajouter a git : godot/${f#./}"; }; done; }
verif() { timeout 60 "$G" --headless --path "$J" --check-only --script "res://$1" 2>&1 | awk '/Parse Error/ { m = $0; getline; if (m !~ /Cannot infer|Could not (resolve|parse|find)/) { sub(/.*res:/, "res:"); print $0 "  " m } }' | sort -u; } # les erreurs en cascade sont ecartees
lancer() { # nom, arguments
	local n="$1" a="$2" d="$T/donnees_$1" l="$T/$1.log" ecran=() moyen=(--headless); rm -rf "$d"; mkdir -p "$d/godot/app_userdata/Port-Mirabelle"; echo '{"genre":0.0}' > "$d/godot/app_userdata/Port-Mirabelle/essai.json" # sans personnage, le jeu ouvre l'ecran titre et l'essai ne finit jamais
	if [ -n "$IMAGE" ]; then a="$a --sortie=$T/images --leger"; ecran=(env VK_ICD_FILENAMES="${VK_ICD_FILENAMES:-/opt/lavapipe/lvp_icd.json}" xvfb-run -a -s "-screen 0 1440x900x24"); moyen=(--rendering-method "${RENDU:-gl_compatibility}" --resolution "${TAILLE:-1280x800}" --audio-driver Dummy); fi
	XDG_DATA_HOME="$d" timeout "${DELAI:-100}" "${ecran[@]}" "$G" "${moyen[@]}" --path "$J" res://salon.tscn -- $a > "$l" 2>&1 & local p=$!
	while kill -0 $p 2>/dev/null; do sleep 1; grep -q 'Parse Error' "$l" && { pkill -P $p; kill $p 2>/dev/null; break; }; done; wait $p; local c=$?
	{ echo "=== $a : sortie $c$([ $c = 124 ] && echo ' (trop long)')   journal : $l"; grep -E 'RATE|RESULTAT|SCRIPT ERROR|Parse Error|^image' "$l" | sort | uniq -c | sort -rn | head -40; grep -A3 'SCRIPT ERROR' "$l" | grep -oE 'res://[a-z_0-9/]+\.gd:[0-9]+' | sort | uniq -c | head -12; } > "$T/$n.bilan"
}
case "$1" in
	prepare) moteur; copier; importer; echo "pret : $T"; exit;;
	syntaxe) shift; copier; nouveaux; [ $# = 0 ] && set -- $(cd "$R/godot" && git status --porcelain . | awk '{print $2}' | grep '\.gd$' | sed 's#^godot/##'); printf '%s\n' "$@" | { export -f verif; export G J; xargs -P 3 -I{} bash -c 'verif {} || true' | sort -u; }; exit;;
	--image) IMAGE=1; shift;;
esac
[ $# = 0 ] && { sed -n '2,6p' "$0"; exit; }
copier; nouveaux
noms=(); for a in "$@"; do n="$(echo "$a" | tr -cs 'a-z0-9' _ | cut -c1-40)"; noms+=("$n"); lancer "$n" "$a" & done; wait; for n in "${noms[@]}"; do cat "$T/$n.bilan"; done
