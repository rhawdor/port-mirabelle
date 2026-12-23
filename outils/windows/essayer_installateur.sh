#!/bin/bash
# Joue pour de vrai installation, mise a jour, reinstallation, retour en arriere et desinstallation, avec un faux jeu. Linux : dpkg --add-architecture i386, puis apt install nsis wine wine32:i386 xvfb ; lancer sous xvfb-run -a
set -u; ICI="$(cd "$(dirname "$0")" && pwd)"; T="$(mktemp -d)"; trap 'rm -rf "${T:?}"' EXIT
mkdir "$T/maison"; export HOME="$T/maison" WINEDEBUG=-all WINEDLLOVERRIDES="mscoree,mshtml=" LC_ALL=C.UTF-8; rates=0; unset WINEPREFIX TMPDIR # le wine d Ubuntu 24.04 plante quand TMPDIR existe
dit() { if [ "$2" = "$3" ]; then echo "[ok]   $1"; else echo "[RATE] $1 : $2 au lieu de $3"; rates=$((rates + 1)); fi; }
for v in 1.2 1.10; do # 1.10 est plus recent que 1.2 : l'ordre n'est pas alphabetique
	mkdir -p "$T/src$v/sous"; cp /usr/lib/x86_64-linux-gnu/wine/x86_64-windows/winver.exe "$T/src$v/Port-Mirabelle.exe" || exit 1; echo "$v" > "$T/src$v/version.txt"; echo x > "$T/src$v/sous/seulement_$v.txt"; cp "$ICI/icone.ico" "$T/src$v/"
	makensis -V2 -INPUTCHARSET UTF8 "-DSOURCE=$T/src$v" "-DSORTIE=$T/i$v.exe" "-DVERSION=$v" "-DICI=$ICI" "$ICI/installateur.nsi" || exit 1
done
wineboot -i > /dev/null 2>&1; U="$HOME/.wine/drive_c/users/$(whoami)"; D="$U/AppData/Local/Programs/Port-Mirabelle"; S="$U/AppData/Roaming/Godot/app_userdata/Port-Mirabelle"; mkdir -p "$S"; echo partie > "$S/partie.json"
poser() { timeout 60 wine "$T/i$1.exe" /S > /dev/null 2>&1; code=$?; }
version() { wine reg query 'HKCU\Software\Microsoft\Windows\CurrentVersion\Uninstall\Port-Mirabelle' /v DisplayVersion 2>/dev/null | tr -d '\r' | awk '/REG_SZ/ {print $3}'; }
poser 1.2; dit "premiere installation" "$(cat "$D/jeu/version.txt" 2>&1)" 1.2; dit "version au registre" "$(version)" 1.2; dit "raccourci du bureau" "$(ls "$U/Desktop" | grep -c lnk)" 1
rm -f "$U/Desktop/Port-Mirabelle.lnk"; poser 1.10; dit "mise a jour" "$(cat "$D/jeu/version.txt")" 1.10; dit "nouvelle version au registre" "$(version)" 1.10
dit "plus de fichier de l'ancienne version" "$(ls "$D/jeu/sous")" seulement_1.10.txt; dit "rien ne traine" "$(ls "$D" | grep -c 'jeu\.')" 0; dit "raccourci retire : pas remis" "$(ls "$U/Desktop" | grep -c lnk)" 0; dit "parties gardees" "$(cat "$S/partie.json")" partie
rm "$D/jeu/version.txt"; poser 1.10; dit "reinstallation : fichier perdu remis" "$(cat "$D/jeu/version.txt" 2>&1)" 1.10
poser 1.2; dit "retour en arriere silencieux refuse" "$code $(cat "$D/jeu/version.txt")" "3 1.10"
mv "$D/jeu" "$D/jeu.ancien"; poser 1.10; dit "echange interrompu repare" "$(cat "$D/jeu/version.txt" 2>&1) $(ls "$D" | grep -c 'jeu\.')" "1.10 0"
wine "$D/Désinstaller.exe" /S > /dev/null 2>&1; for i in $(seq 20); do [ -d "$D/jeu" ] || break; sleep .5; done; dit "desinstallation" "$([ -d "$D/jeu" ] && echo reste || echo parti) $(version)" "parti "; dit "parties toujours la" "$(cat "$S/partie.json")" partie
if [ -n "${IMAGE:-}" ] && command -v import > /dev/null; then poser 1.2; wine "$T/i1.10.exe" & sleep 8; import -window root "$IMAGE"; fi # sous xvfb-run
wineserver -k; echo "RESULTAT : $([ $rates = 0 ] && echo tout passe || echo "$rates rate(s)")"; exit $((rates > 0))
