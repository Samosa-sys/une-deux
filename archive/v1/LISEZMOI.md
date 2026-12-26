# Une-Deux

Chaque passe fait monter la mise. Pose tes cartes, fais grimper l'élan, et tire avant le tacle.

**Jouer** : `./jouer` sous Linux, `export/Une-Deux.exe` sous Windows.

## Les règles
- Valeur du ballon = **points × élan**.
- Carte plus haute : +1 élan. Même chiffre (une-deux) : +2 élan. Carte plus basse : pas d'élan.
- Après chaque passe, la défense retourne une carte : dans le vent (rien), faute (+10 points et passe suivante sûre), pressing (−1 élan), tacle (l'action est perdue).
- Finir par un attaquant rouge double le tir.
- 4 actions pour vider la force du gardien. 8 échelons de 3 matchs, puis l'au-delà.

## Les commandes
| Geste | Effet |
|---|---|
| Clic ou glisser vers la table, touches 1 à 7 | Poser une carte |
| Bouton jaune ou Espace | Tirer |
| C | Changer des cartes |
| Échap | Pause |
| F11 | Plein écran |

## Pour modifier
- `scripts/donnees.gd` : cartes, remplaçants, gardiens, force des échelons.
- `scripts/partie.gd` : les règles, sans affichage.
- `scripts/table3d.gd`, `ecran_match.gd`, `ecran_mercato.gd`, `principal.gd` : la table et les écrans.
- `outils/` : tout ce qui fabrique les images, modèles et sons, plus les tests :
  - `godot --headless -s outils/regles.gd` vérifie chaque règle et chaque remplaçant ;
  - `godot --headless -s outils/simuler.gd -- humain 100` mesure la difficulté ;
  - `godot --headless outils/essai.tscn -- --test partie 10 5` joue une ascension par l'interface.

## Crédits
Bois, tissu et lumière de studio : Poly Haven (CC0). Police Montserrat (SIL OFL, voir `assets/polices/OFL.txt`). Personnages, terrains, icônes, musiques et bruitages fabriqués pour le jeu.
