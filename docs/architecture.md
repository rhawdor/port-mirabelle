# Architecture

## Fichiers (`godot/`)
| Fichier | Rôle |
|---|---|
| `titre.gd`, `systeme.gd` | écran titre ; menu, sauvegardes, réglages |
| `salon.gd` | la scène de jeu (`salon.tscn`) : lumière, caméra, clics, chemins, déplacements ; et les vieux essais `--p…` |
| `partie.gd` | règles : horloge, besoins, actions, métiers, missions, interface |
| `etapes.gd` | actions en plusieurs temps (prendre, porter, s'asseoir, manger) et traces laissées (assiettes, livres) |
| `maison.gd` | matières, jardin, registre `objets` de ce qui est cliquable |
| `plan.gd`, `porte.gd` | murs, ouvertures, papiers, sols, reconstruits à partir de données |
| `meubles.gd`, `amenager.gd` | catalogue et modèles ; éditeur de maison, et pose des meubles |
| `ile.gd`, `chapitre2.gd` | deuxième maison ; textes et missions du chapitre deux |
| `ville.gd` | sorties en ville : carte, lieux, emplois du temps, activités, décors |
| `visites.gd` | qui vient à la maison, quand et pourquoi |
| `voisin.gd`, `humain.gd`, `galerie.gd` | un voisin autonome ; le corps ; personnages prêts à l'emploi |
| `causerie.gd`, `dialogues.gd`, `histoire.gd` | conversations et textes |
| `sons.gd`, `style.gd`, `mobile.gd`, `qualite.gd`, `moule.gd` | sons ; habillage et icônes ; tactile ; qualité ; géométrie |

## Ordre de démarrage (`salon._ready`)
`causerie.charger_partie` (lit `P`) → matières → `maison.batir` → `plan.construire` → `dehors` → `perso`, `peupler` → `interface` (ajoute `partie`, dont `_ready` appelle `amenager.installer` : meubles, objets, chemins, `coins_`) → `visites.demarrer` → essais.
Donc : dans `batir`, ni murs ni chemins n'existent encore ; `amenager.installer` vide `murs[*].plus`, accrocher un décor à un mur se fait après lui.

## État sauvegardé
`partie.P` (dictionnaire, défauts dans `Partie.neuve()`) : `t` minutes écoulées, `m` mission, `f` drapeaux libres, `b` besoins, `comp`, `argent`, `job`, `meubles`, `maison` (données de `Plan`), `traces`, `casse`, `flaques`, `vis` (visites), `lieu` (`port`/`ile`), `ailleurs`, `sortie`.
Amitiés et conversations entendues : `causerie.S.rel`, `.vu`, `.su`. Fichier : `user://partie….json`.
1 seconde réelle = 1 minute de jeu. `P.t / 1440` = jour, jour % 7 : 0 est lundi.

## Changer de lieu
Une seule scène, un seul lieu à la fois. Changer de lieu = échanger dans `P` les clés de `Partie.DOMICILE`, sauvegarder, recharger la scène (`Partie.demenager`).
- **Île** : `P.lieu`, l'autre maison attend dans `P.ailleurs`.
- **Ville** : `P.sortie = {ou, chez, station, suit}`, la maison attend dans `P.sortie.chez`. Un lieu de ville est rebâti neuf à chaque visite. `partie.en_ville()` vrai.

En ville : `Partie.actions` passe par `Ville.actions` (sauf `portail`, le travail) ; `Visites` délègue `peupler`, `suivre`, `conduire`, `boutons` ; cadre de vie figé, pas de panne, pas d'aménagement.

## Trajet d'une action
`A(nom, minutes, besoins, plus)` → `enfiler(objet, nom)` → `lancer` (marche jusqu'à `objet.acces`) → `arrive` (**relit** l'action, vérifie `si` et `cout`, paie) → `commencer` → `faire` → `finir` (appelle `fin`, puis `avancer_histoire` et `sauver`).
Clés de `plus` : `pose` (agir, debout, assis, couche, parler, lire, porter, absent…), `cout`, `si` (raison du refus, vide si possible), `fin`, `comp` [compétence, rythme], `trajet` (étapes), `plat`, `outil`, `cache` (hors du menu), `direct` (fait tout de suite, sans marcher).
Une action se retrouve par son **nom exact** : un nom qui change entre `enfiler` et `arrive` donne « Ce n'est plus possible ».

## Repères du monde
Mètres ; x vers l'est, z vers le sud (la rue, la mer). Terrain constructible : `Plan.TERRAIN` (−5,28..9,92 ; −6,48..5,12). `Maison.PORTAIL` (7,9 ; 6) est l'entrée de tous les lieux. `Maison.OBST` barre le passage **partout** : (2,9 ; 5,2) et (−1,5 ; 4,7), il faut y mettre quelque chose. Orientation 0 = face au sud, `PI` = face au nord.
