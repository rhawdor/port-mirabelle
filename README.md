# Port-Mirabelle

Un jeu de simulation de vie avec une histoire. Tu hérites de la maison d'Odette, face à un phare éteint. Il faut manger, dormir, travailler, payer les factures, se faire des amis, et comprendre ce qu'Odette a laissé derrière elle.

![Écran titre](images/ecran-titre.png)

- Une histoire en missions, avec des voisins qui ont leur caractère et leurs habitudes
- Un chapitre deux sur l'île de la Quetsche : une deuxième maison, plus grande, un phare à rallumer et des meubles rares à débloquer
- Huit besoins à surveiller, trois compétences, un métier, des pannes et des factures
- Un éditeur de maison : murs, portes, fenêtres, papiers peints, sols et une soixantaine de meubles
- Des dialogues en français, avec des voix
- Des personnages prêts à jouer, que l'on peut ajuster

| | |
|---|---|
| ![L'arrivée](images/arrivee.png) | ![Le salon, le soir](images/salon-soir.png) |
| ![L'éditeur de maison](images/editeur.png) | |

## Installer

Les versions prêtes à jouer sont dans les [Releases](../../releases).

**Windows 10 ou 11 (64 bits)** : lance `Port-Mirabelle-Installation.exe`. L'installateur n'est pas signé : si Windows affiche « Windows a protégé votre ordinateur », clique sur « Informations complémentaires », puis « Exécuter quand même ».

**Mac avec puce Apple** : décompresse `Port-Mirabelle-Mac.zip` et ouvre l'application. Elle n'est pas validée par Apple : si macOS la bloque, va dans Réglages Système, Confidentialité et sécurité, puis « Ouvrir quand même ».

Si le jeu rame ou s'arrête tout seul : menu, « Qualité graphique », « Légère ».

## Lancer depuis le code

Il faut [Godot 4.8](https://godotengine.org/download) (version standard).

1. Clone le dépôt.
2. Dans Godot, importe `godot/project.godot`, puis lance le projet.

En ligne de commande, la première fois :

```bash
godot --headless --path godot --import
```

```bash
godot --path godot
```

## Fabriquer les applications

Les scripts tournent sur un Mac avec puce Apple. Les moteurs ne sont pas dans le dépôt :

| À placer | Contenu |
|---|---|
| `moteur/app/Godot.app` | Godot 4.8 pour macOS |
| `moteur-windows/Godot_v4.8-stable_win64.exe` | Godot 4.8 pour Windows |
| `moteur-windows/nsis/` | NSIS 3.13 (`bin/makensis` et `share/nsis/`) |

Ouvre d'abord le projet une fois dans Godot, puis lance `refaire-l-application.sh` ou `refaire-l-installateur-windows.sh`.

## Licences

Le code du jeu est sous licence MIT (voir [LICENSE](LICENSE)). Les éléments externes gardent la leur : voir [CREDITS.md](CREDITS.md).

Ce jeu a été développé avec l'aide de Claude, l'IA d'Anthropic. Les voix sont des voix de synthèse.
