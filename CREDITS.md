# Crédits et licences

| Élément | Origine | Licence |
|---|---|---|
| Moteur (dans les versions prêtes à jouer) | [Godot Engine](https://godotengine.org/license) | MIT |
| Corps, vêtements, cheveux et peaux (`godot/humains/`) | [MakeHuman](https://static.makehumancommunity.org/) ; Data Collection AB, Joel Palmius, Jonas Hauquier | CC0 1.0 |
| Mouvements (`godot/humains/mouvements.*`) | [Microsoft Rocketbox](https://github.com/microsoft/Microsoft-Rocketbox) | MIT, voir [`LICENCE_ROCKETBOX.md`](godot/humains/LICENCE_ROCKETBOX.md) |
| Voix (`godot/voix/`) | Synthèse vocale [Qwen3-TTS](https://huggingface.co/Qwen/Qwen3-TTS-12Hz-1.7B-VoiceDesign), voix inventées | Modèle sous Apache 2.0 |
| Textures (`godot/textures/`), sons et musiques (`godot/sons/`) | Fabriqués pour le jeu par les scripts de `godot/outils/` | Celle du jeu |
| Image de titre, portraits et captures d'écran (`godot/textures/titre.jpg`, `godot/humains/tex/g_*.png`, `images/`) | Images du jeu ; les portraits montrent des personnages MakeHuman | Celle du jeu, MakeHuman en CC0 |
| Installateur Windows | [NSIS](https://nsis.sourceforge.io/License) | zlib/libpng |

Seules les données de MakeHuman sont utilisées, pas son code. Les fichiers viennent des données et des ressources de base de MakeHuman, converties par `outils/preparer_humains.py`. Les métadonnées des coiffures `bob01` et `bob02` et des sourcils `eyebrow009` à `eyebrow011` nomment comme auteur « Doctor Hell ». Certaines textures ont été retouchées.

Les polices viennent du système de l'ordinateur et ne sont pas distribuées.
