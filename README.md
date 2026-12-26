# Port-Mirabelle

Un jeu de simulation de vie avec une histoire. Tu hérites de la maison d'Odette, face à un phare éteint. Il faut manger, dormir, travailler, payer les factures, se faire des amis, et comprendre ce qu'Odette a laissé derrière elle.

![Écran titre](images/ecran-titre.png)

- Une histoire en missions, avec des voisins qui ont leur caractère et leurs habitudes
- Un chapitre deux sur l'île de la Quetsche : une deuxième maison, plus grande, un phare à rallumer et des meubles rares à débloquer
- Une ville à parcourir en taxi : la place, le bistrot, et les voisins chez eux
- Un chapitre trois où Basile, l’ancien gardien de l’île, débarque : un nouveau voisin, la pêche et son carnet, des confitures, et un bal sur le quai
- Huit besoins à surveiller, trois compétences, un métier, des pannes et des factures
- Des voisins qui s’entendent, se disputent, boudent ou tombent amoureux, et deux traits de caractère à choisir
- Des imprévus : raton laveur, cambrioleur poli, fête surprise, et toujours un choix à faire
- Trois difficultés, un défi par jour, des envies et des étoiles à échanger contre des avantages durables
- La vie à deux, mariage et corvées compris
- Des saisons, de la pluie, de la neige, des anniversaires à ne pas oublier
- Un chat, qui a des opinions
- Des meubles pour s’occuper à plusieurs : baby-foot, échecs, bar, cheminée, et un potager à arroser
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

**Mettre à jour sous Windows** : télécharge le nouvel installateur et lance-le. Il reconnaît la version présente, la remplace et garde tes parties, ton personnage et tes réglages. Inutile de désinstaller avant.

**Mac avec puce Apple** : décompresse `Port-Mirabelle-Mac.zip` et ouvre l'application. Elle n'est pas validée par Apple : si macOS la bloque, va dans Réglages Système, Confidentialité et sécurité, puis « Ouvrir quand même ».

**Android 7 ou plus (64 bits)** : télécharge `Port-Mirabelle.apk` sur le téléphone ou la tablette et ouvre-le. Android demande d'autoriser l'installation depuis ton navigateur ou ton gestionnaire de fichiers.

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

## Sur téléphone et tablette

Le jeu se joue en paysage, au doigt : toucher pour agir, glisser pour déplacer la vue, pincer pour zoomer, pivoter deux doigts pour tourner. Il faut les [modèles d'export](https://godotengine.org/download) de Godot 4.8 (dans Godot : Éditeur, « Gérer les modèles d'exportation »).

**iPhone et iPad (iOS 16 ou plus)** : il faut un Mac avec Xcode et un compte Apple.

1. Lance `./refaire-le-projet-iphone.sh`. Il crée `Port-Mirabelle-iPhone/Port-Mirabelle.xcodeproj`.
2. Ouvre ce projet dans Xcode. Dans « Signing & Capabilities », choisis ton équipe et, si Xcode le refuse, un autre « Bundle Identifier ».
3. Branche l'iPhone, active le mode développeur (Réglages, Confidentialité et sécurité), choisis-le en haut de la fenêtre et appuie sur ▶.

Avec un compte Apple gratuit, l'application est à réinstaller tous les 7 jours. Pour ne pas refaire l'étape 2 à chaque fois : `EQUIPE=ABCDE12345 IDENTIFIANT=mon.identifiant ./refaire-le-projet-iphone.sh`.

**Android (64 bits, Android 7 ou plus)** : lance `./refaire-l-application-android.sh`. Il faut Java 17 ou plus et le SDK Android (`platform-tools`, `cmdline-tools/latest`, `build-tools/36.1.0`, `platforms/android-36`) ; `ANDROID_HOME` et `JAVA_HOME` disent où ils sont. La clé de signature est créée dans `~/.port-mirabelle/` : garde-la, elle sert aux mises à jour.

Pour essayer l'interface tactile sur ordinateur :

```bash
godot --path godot --rendering-method mobile -- --mobile
```

Contrôle automatique des gestes : `godot --headless --path godot -- --mobile --pdoigts`.

## Licences

Le code du jeu est sous licence MIT (voir [LICENSE](LICENSE)). Les éléments externes gardent la leur : voir [CREDITS.md](CREDITS.md).

Ce jeu a été développé avec l'aide de Claude, l'IA d'Anthropic. Les voix sont des voix de synthèse.
