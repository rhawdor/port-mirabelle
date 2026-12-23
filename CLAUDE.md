# Port-Mirabelle : guide de travail

Jeu de simulation de vie en Godot 4.8 (GDScript, 3D entièrement construite par code). Le jeu est dans `godot/`. Joueurs et propriétaire parlent français : textes du jeu, commits et réponses en français.

## Commencer
1. `outils/essayer.sh prepare` (environ 2 minutes, une fois par machine) : moteur, copie de travail, import.
2. Lire **seulement** la page utile :
   - `docs/architecture.md` : qui fait quoi, l'état sauvegardé, le trajet d'une action. À lire avant de toucher à `partie.gd` ou `salon.gd`.
   - `docs/recettes.md` : ajouter un lieu, une action, un voisin, un meuble, une mission, une conversation.
   - `docs/essais.md` : quel essai lancer selon ce qui a changé, images, durées, pièges.
3. Les fichiers ont des lignes très longues : chercher avec `grep -n … | cut -c1-300`, ne jamais afficher `salon.gd` ou `partie.gd` en entier.

## Avant de livrer
```bash
outils/essayer.sh syntaxe                                   # quelques secondes, à faire d'abord
outils/essayer.sh "--pchapitre2" "--pville --etape=lieux"   # essais choisis dans docs/essais.md, ensemble
```
Ajouter à git les `.gd.uid` des nouveaux scripts (`essayer.sh` les recopie dans le dépôt et le signale).

## Style du code
- Tabulations, lignes denses (`;`), noms français, commentaires français **sans accents**. Un commentaire dit pourquoi, pas quoi.
- Textes du joueur : français soigné, apostrophe `’`, espace avant `: ! ?`, monnaie `ƒ`, humour sec.
- `if x: for …: …` tient sur une ligne ; un bloc commencé sur la ligne ne peut pas continuer, indenté, à la suivante.
- Aucun fichier 3D pour le décor : tout passe par `Moule` (`pave`, `tour`, `nappe`).

## À ne pas casser
- Les sauvegardes : tout nouvel état a sa valeur de départ dans `Partie.neuve()`. Le JSON relit les entiers en décimaux : `int(...)` avant de comparer.
- Le jeu sans affichage (`--headless`) et sur mobile (console du bas : 1240 px au plus).
- `Partie.simule` : ce mode n'a pas de scène ; ne pas y toucher à `salon`.
