#!/bin/zsh
# Lance le salon d'essai
cd "$(dirname "$0")" && exec ./moteur/app/Godot.app/Contents/MacOS/Godot --path godot "$@"
