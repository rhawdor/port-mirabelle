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
`Voisin.QUI`, puis la même clé dans `Visites.EMPLOI`, `Ville.JOURNEES`, `Ville.CADEAU`, `Ville.VERRE`, `Dialogues.*`, `Causerie.ENTREE` et `SECRET`. Chercher `lila` dans tout le code pour ne rien oublier. `EMPLOI` (quand il refuse de venir) doit tomber quand `JOURNEES` le met sur son lieu de travail : l'essai le vérifie.
Un simple figurant : `Galerie.personne("moussa")` dans `Ville.peupler`.

## Un meuble
`Meubles.C` (le format est en tête du fichier), le modèle dans `meubles.gd`, l'usage dans `Partie.meuble`. Meuble rare : `DEBLOQUE`. Essais : `--pmeubles`, `--pchapitre2`.

## Une mission
`MISSIONS`, `faits()` (cases cochées) et `but_()` (cible du repère) dans `partie.gd` ; textes dans `histoire.gd` ou `chapitre2.gd`. L'ordre compte : `Partie.CH2` est l'indice de la première mission du chapitre deux.

## Une réplique
La déclarer dans `outils/repliques.gd`. Sans enregistrement dans `voix/`, le jeu emploie un charabia : ce n'est pas une erreur. `voix.py`, qui les fabrique, n'est pas dans le dépôt.

## Un geste
Une ligne dans `Humain.GESTES`, puis `pose = "nom"` (debout) ou `geste = "nom"` (assis) dans l'action. Contrôle : `outils/essayer.sh --image "--pgestes"`.

## Une nouvelle version
Monter `config/version` dans `godot/project.godot` : c'est ce numéro que l'installateur Windows compare à la version présente. Sans cela il propose « Réinstaller » au lieu de « Mettre à jour ».
