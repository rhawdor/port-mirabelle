# Recettes

## Un lieu en ville (`ville.gd`)
Donner la même clé à : `LIEUX` (nom, icône de `Style.DESSINS`, `pin` 0..1 sur la carte, trajet, hôte, station), `MEUBLES` (`[id, x, z, rotation, hauteur]`), `SOLS` (`[x, z, sol]`, un point par pièce), `OBST` (décors infranchissables), `COINS` (où se tiennent les gens), `murs()` si couvert, `batir()` (décor et `m.objet(...)` cliquables), `actions()`. Puis `JOURNEES` pour que des voisins y passent, `ferme()` pour les horaires, et une ligne dans `outils/essai_ville.gd`.
- Dans `mur_`, le papier 0 est côté sud ou ouest, le papier 1 côté nord ou est. Position d'une ouverture : mètres depuis `a`.
- `acces` d'un objet : à plus de 0,14 m de tout obstacle. L'essai signale ce qu'on ne peut pas atteindre.
- Un meuble sans action dans `Ville.actions` n'est pas cliquable en ville.
- `chaise` n'a de repas que près d'une table `ronde` ou `grande`.

## Une action sur un objet
Maison : `Partie.actions` (par rôle) ou `Partie.meuble` (par identifiant de meuble). Ville : `Ville.actions`. Une fois par jour : `Ville.neuf("cle")`, puis `P.f.cle = partie.jourN()` dans `fin`. Icône : mot-clé dans `Style.MOTS`.

## Un bouton de conversation
`[texte, effet, impossible]` dans `Partie.extras` (histoire), `Visites.boutons` (maison) ou `Ville.boutons` (ville). Faire parler : `causerie.dire([["moi", …], ["gus", …]], fin)` ; amitié : `causerie.lien(n)`.

## Un voisin
`Voisin.QUI`, puis la même clé dans `Visites.EMPLOI`, `Ville.JOURNEES`, `Ville.CADEAU`, `Ville.VERRE`, `Dialogues.*`, `Causerie.ENTREE` et `SECRET`, `Tons.*`. Chercher `lila` dans tout le code pour ne rien oublier. `EMPLOI` (quand il refuse de venir) doit tomber quand `JOURNEES` le met sur son lieu de travail : l'essai le vérifie.
Un simple figurant : `Galerie.personne("moussa")` dans `Ville.peupler`.

## Un meuble
`Meubles.C` (le format est en tête du fichier), le modèle dans `meubles.gd`, l'usage dans `Partie.meuble`. Meuble rare : `DEBLOQUE`. Essais : `--pmeubles`, `--pchapitre2`.

Version supérieure d’un meuble : `Meubles.GAMME` (meuble de base, niveau, avantage affiché), même rayon et même `role`, juste après le meuble de base (le catalogue suit cet ordre), et l’effet dans `Partie.actions` par `gamme(id)`. Comparer avec `Meubles.famille(m.id)`, jamais `m.id == "lit"`.

Meuble à plusieurs : `Jeux.actions` avec `a_deux(...)`, une action par invité présent (clé `avec`) ; répliques dans `Jeux.DIT`, avantage affiché dans `Meubles.USAGE`.

Couleurs : ajouter l’identifiant à `Meubles.MATIERES` sous la matière de `M` à remplacer (`noyer` et `clair` : bois ; `laiton` : métaux ; les autres : laques), ou à `TEINTABLES` pour un tissu. Le dessin ne change pas : la matière est échangée le temps du dessin, il doit donc bien prendre sa couleur dans `M`. `--pvie` vérifie que chaque couleur se voit.

## Un imprévu
Un identifiant dans `Imprevus.IDS`, sa condition dans `possible()`, son texte et ses choix dans `histoire()` : `[texte, effet qui rend ce qui s’est passé, raison du refus]`. L’essai `--pvie` joue chaque choix.

## Une envie, un avantage (`envies.gd`)
Une envie porte une sorte `k` : l’ajouter là où `Envies` les propose, avec son texte et sa condition de réussite. Un avantage est une entrée d’`Envies.AVANTAGES` ; il ne sert à rien tant que personne ne le consulte là où il agit.

## Une décision au travail (`service.gd`)
Son nom dans `Service.HISTOIRES[métier]` (ou `PARTOUT`), son récit et ses choix dans `histoire`. `--pquotidien` essaie chaque choix.

## Régler la difficulté (`defi.gd`)
Changer `Defi.NIVEAUX`, puis lancer `outils/essai_equilibre.gd` (voir `docs/essais.md`) : il joue 28 jours et donne le temps libre, le moral et les renvois.

## Un trait de caractère
`Caractere.TRAITS` (perte des besoins, talents), `FEMININ`, `ENVIES`, et son action propre dans `plus()`.

## Une phrase entre voisins
`Tons.ENTRE["gus|lila"]` (noms dans l’ordre alphabétique) : `bien` et `mal`. `Tons.recenser` la déclare pour les voix ; `--pvie` signale les phrases sans voix. Les enregistrer : `outils/voix.py` (mode d’emploi en tête du fichier).

## Une mission
`MISSIONS`, `faits()` (cases cochées) et `but_()` (cible du repère) dans `partie.gd` ; textes dans `histoire.gd` ou `chapitre2.gd`. L'ordre compte : `Partie.CH2` est l'indice de la première mission du chapitre deux.

## Une réplique
La déclarer dans `outils/repliques.gd`. Sans enregistrement dans `voix/`, le jeu emploie un charabia : l’enregistrer avec `outils/voix.py`.

## Un geste
Une ligne dans `Humain.GESTES`, puis `pose = "nom"` (debout) ou `geste = "nom"` (assis) dans l'action. Contrôle : `outils/essayer.sh --image "--pgestes"`.

## Une nouvelle version
Monter `config/version` dans `godot/project.godot` : c'est ce numéro que l'installateur Windows compare à la version présente. Sans cela il propose « Réinstaller » au lieu de « Mettre à jour ».
