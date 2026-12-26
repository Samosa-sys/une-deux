# Une-Deux

Des énigmes de foot. Un terrain, quelques cartes, un tir à réussir.

**Jouer** : `./jouer` sous Linux, `export/Une-Deux-3.1.exe` sous Windows.

## Les règles
1. Chaque match est une énigme : il faut **un tir** qui atteint l'objectif, en trois essais. Il existe toujours une solution sans le dé.
2. Pose une carte à côté du ballon, en partant de la zone ×1. Tir = **points × multi**.
3. Le multi, c'est la zone du tireur plus les combos : **une-deux** (3 puis 3) et **suite** (3 puis 4) ajoutent +1.
4. Case « 7+ » : il faut un 7 ou plus. Adversaire battu : tu prends son chiffre en points. Un une-deux bat tout le monde.
5. Chiffre trop petit : **le dé**. Un point d'écart = une face rouge. Rouge : l'essai est perdu.
6. **Lucarne** : dépasse l'objectif jusqu'à l'étoile pour une récompense de plus.

L'équipe commence à 3 cartes et n'en aura jamais plus de 6. Après un but : une recrue, +1 à une carte, un talent ou un remplaçant.

## Ce qui arrive en montant
| Échelon | Nouveauté |
|---|---|
| 2 | Case étoile : la carte compte double |
| 3 | Tremplin : la passe suivante va jusqu'à deux cases |
| 4 | Patrouille : l'adversaire bouge après chaque passe |
| 5 | Chef : les autres adversaires ont +2 tant qu'il est là |

## Les commandes
| Geste | Effet |
|---|---|
| Glisser une carte sur une case, ou clic sur la carte puis sur la case | Passer |
| Bouton jaune, ou Espace | Tirer |
| R | Recommencer (coûte un essai) |
| 1 à 6 | Choisir une carte |
| Clic droit, ou Échap | Lâcher la carte |
| Échap | Pause |
| F11 | Plein écran |

## Pour modifier
- `scripts/donnees.gd` : personnages, remplaçants, talents, leçons, et la difficulté de chaque échelon.
- `scripts/partie.gd` : les règles, le générateur d'énigmes et le chercheur de solutions.
- `outils/regles.gd` vérifie les règles et les leçons, `outils/simuler.sh` mesure la difficulté, `outils/essai.tscn` joue tout seul.
- `archive/` : les deux premières versions.

## Crédits
Bois et lumière de studio : Poly Haven (CC0). Police Montserrat (SIL OFL, voir `assets/polices/OFL.txt`). Personnages, terrains, icônes, musiques et bruitages fabriqués pour le jeu.
