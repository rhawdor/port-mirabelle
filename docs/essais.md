# Essais

`outils/essayer.sh prepare` une fois, puis `outils/essayer.sh syntaxe` après chaque modification, puis les essais utiles **dans une seule commande** (3 ou 4 à la fois). Les essais n'écrivent jamais dans les vraies parties.

| J'ai touché à | Lancer | Durée |
|---|---|---|
| `ville.gd`, taxi, `demenager` | `"--pville --etape=lieux" "--pville --etape=chez" "--pville --etape=retour"` | 75 s |
| missions, île, meubles rares | `"--pchapitre2"` | 40 s |
| interface, tactile, caméra | `"--mobile --pdoigts"`, `"--pcamera"` | 40 s |
| `relations`, `caractere`, `imprevus`, `tons`, `jeux`, gammes et couleurs de meubles | `"--pvie"` ; images : `--image "--pvie --vues=caractere"` (`imprevu`, `fiche`, `ton`, `gammes` avec `--quoi=jeux` ou `couleurs`, `partie` avec `--quoi=babyfoot`, `echecs` ou `cheminee`, `catalogue` avec `--rayon=`) | 30 s |
| `defi`, `envies`, `service`, `saisons`, `foyer`, `chat`, pause en discussion | `"--pquotidien"` (une minute) ; images : `--image "--pquotidien --vues=pluie"` (`neige`, `automne`, `chat`, `etoiles`, `travail`, `discussion --fige`, `dodo --deux`) |
| réglages de `defi`, `BESOINS`, salaires | simulateur de 28 jours, dans la copie d’essai : `godot --headless --path projet -s res://outils/essai_equilibre.gd -- 1` (0 Tranquille, 1 Corsée, 2 Impitoyable ; 25 secondes) |
| missions du chapitre un | `"--phistoire"` | 40 s |
| `visites.gd`, voisins | `"--pvisites --jours"` | 2 à 4 min |
| repas, étapes, vaisselle | `"--pservice"` | 60 s |
| portes, plan | `"--pportes"`, `"--pplans"` | 30 s |
| performances | `"--pmesure --deux"` | 45 s |
| gestes, tenues | `--image "--pgestes" "--pgestes --tenues"` | 1 min |
| installateur Windows | `xvfb-run -a outils/windows/essayer_installateur.sh` (nsis, wine, wine32) | 45 s |

`DELAI=100` : secondes au plus par essai. Plus de trois ensemble allongent chacun.

## Images
`DELAI=280 outils/essayer.sh --image "--pville --vues=maison,place:21 --dist=9 --az=.4"`, en arrière-plan : une à deux minutes par image. Vues : `maison`, `maison_lit`, `maison_douche`, `maison_wc`, `maison_telephone`, `rue`, `carte`, `place`, `bistrot`, `gus`, `lila`, `regis` ; `:21` règle l'heure. Moteur « compatibility » : couleurs de peau plus claires et reflets plus pauvres que dans le vrai jeu.

## Échecs connus, sans rapport avec ton changement
- `--phistoire` et `--pportes` sans affichage : `save_png on a null value` (pas d'image à enregistrer).
- Fuites `RID` à la fermeture.

## Pièges
- La copie d'essai se fait par date (`cp -u`) : ne pas modifier les fichiers dans `projet/`.
- Un nouveau `class_name` n'existe qu'après import : `essayer.sh` le fait, puis signale le `.gd.uid` à ajouter à git.
- Un essai qui recharge la scène perd ses variables : garder l'état dans `Engine.set_meta` ou comparer un identifiant d'instance.
