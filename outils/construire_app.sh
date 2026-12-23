#!/bin/zsh
# Fabrique une application autonome : le moteur et le jeu sont dedans, elle se lance d'ou l'on veut
# usage : zsh outils/construire_app.sh DOSSIER_DE_SORTIE
set -e
R="${0:A:h:h}"; S="${1:?donne le dossier ou creer l application}"; A="$S/Port-Mirabelle.app"; T="$S/.Port-Mirabelle.$$.app"
mkdir -p "$T/Contents/MacOS" "$T/Contents/Resources"
cp -Rc "$R/godot" "$T/Contents/Resources/jeu"; rm -rf "$T/Contents/Resources/jeu/.godot/editor" "$T/Contents/Resources/jeu/.godot/shader_cache" # l'etat de l'editeur contient des chemins de cette machine
V="$(sed -n 's/^config\/version="\(.*\)"/\1/p' "$R/godot/project.godot")"
cp -c "$R/moteur/app/Godot.app/Contents/MacOS/Godot" "$T/Contents/MacOS/Port-Mirabelle"
cp -c "$R/outils/icone.icns" "$T/Contents/Resources/icone.icns"
cat > "$T/Contents/MacOS/lancer" <<'FIN'
#!/bin/zsh
C="${0:A:h:h}"; exec "$C/MacOS/Port-Mirabelle" --path "$C/Resources/jeu" "$@"
FIN
chmod +x "$T/Contents/MacOS/lancer"
sed 's/^\t*//' > "$T/Contents/Info.plist" <<'FIN'
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0"><dict>
<key>CFBundleName</key><string>Port-Mirabelle</string>
<key>CFBundleDisplayName</key><string>Port-Mirabelle</string>
<key>CFBundleIdentifier</key><string>local.port-mirabelle.jeu</string>
<key>CFBundleExecutable</key><string>lancer</string>
<key>CFBundleIconFile</key><string>icone</string>
<key>CFBundlePackageType</key><string>APPL</string>
<key>CFBundleShortVersionString</key><string>VERSION_</string>
<key>CFBundleVersion</key><string>1</string>
<key>LSMinimumSystemVersion</key><string>12.0</string>
<key>NSHighResolutionCapable</key><true/>
</dict></plist>
FIN
sed -i '' "s/VERSION_/$V/" "$T/Contents/Info.plist"
codesign --force -s - "$T/Contents/MacOS/Port-Mirabelle"
codesign --force -s - "$T"
[[ -d "$A" ]] && { [[ -f "$A/Contents/MacOS/lancer" ]] || { echo "$A existe et ne vient pas de ce script : je n'y touche pas"; exit 1; }; rm -rf "$A"; }
mv "$T" "$A"; echo "application prete : $A"
