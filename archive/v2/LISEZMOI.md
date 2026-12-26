# Une-Deux

Un puzzle de passes. Choisis la bonne carte, la bonne case, le bon moment pour tirer.

**Jouer** : `./jouer` sous Linux, `export/Une-Deux.exe` sous Windows.

## Les règles
1. Pose une carte à côté du ballon : c'est une passe. La première se joue dans la zone ×1.
2. Tir = **points × zone**. Plus tu es près du but, plus ça multiplie. Tu tires quand tu veux.
3. Une case rouge est défendue. « 7+ » : il faut un 7 ou plus. Adversaire battu : tu gagnes ses points.
4. Chiffre trop petit : **le dé** décide. Un point d'écart = une face rouge. Rouge : l'action est perdue.
5. **Une-deux**, deux fois le même chiffre de suite : ça passe toujours, et le multiplicateur gagne 1.

Trois tirs pour vider le gardien. Après un but, une récompense au choix, plus une par tir gardé.
Huit échelons de deux matchs, puis l'au-delà.

## Les commandes
| Geste | Effet |
|---|---|
| Glisser une carte sur une case, ou clic sur la carte puis sur la case | Passer |
| Bouton jaune, ou Espace | Tirer |
| 1 à 6 | Choisir une carte |
| Clic droit, ou Échap | Lâcher la carte |
| Échap | Pause |
| F11 | Plein écran |

## Pour modifier
- `scripts/donnees.gd` : personnages, remplaçants, gardiens, force de chaque échelon.
- `scripts/partie.gd` : les règles, sans affichage.
- `scripts/table3d.gd`, `ecran_match.gd`, `ecran_choix.gd`, `principal.gd` : la table et les écrans.
- `outils/regles.gd` vérifie les règles, `outils/simuler.gd` mesure la difficulté, `outils/essai.tscn` joue tout seul.
- `archive/v1` : la première version du jeu.

## Crédits
Bois et lumière de studio : Poly Haven (CC0). Police Montserrat (SIL OFL, voir `assets/polices/OFL.txt`). Personnages, terrains, icônes, musiques et bruitages fabriqués pour le jeu.
