# Une-Deux

Des énigmes de foot. Un terrain, quelques cartes, un tir à réussir.

![Un une-deux qui bat trois adversaires d'un coup](docs/captures/match.jpg)

**État : version 5.1, jouable du début à la fin**, sur ordinateur et sur Android. Jamais essayée sur une vraie machine Windows ni sur un vrai téléphone.

## Jouer
Le dépôt contient le projet, pas les versions compilées. Il faut [Godot 4.7.1](https://godotengine.org/download) ou plus récent :

```bash
git clone https://github.com/Samosa-sys/une-deux.git && cd une-deux && ./jouer
```

Ou bien ouvrir `project.godot` dans Godot et appuyer sur F5. Le didacticiel explique tout en vingt petites énigmes.

**D'un appareil à l'autre** : Réglages, « Transférer ma progression », copie le code, envoie-le-toi, puis colle-le sur l'autre appareil.

| | |
|---|---|
| ![Menu](docs/captures/menu.jpg) | ![Récompenses](docs/captures/recompenses.jpg) |
| ![Composition du deck](docs/captures/deck.jpg) | |

## Les règles
1. Chaque match est une énigme : il faut **un tir** qui atteint l'objectif, en trois essais. Il existe toujours une solution sans le dé.
2. Pose une carte à côté du ballon, en partant de la zone ×1. Tir = **points × multi**.
3. Le multi, c'est la zone du tireur plus les combos. **Une-deux** (3 puis 3) : bat tout le monde, +1. **Un seul par chiffre à chaque tir.** **Suite** (3 puis 4) : +1, autant de fois que tu veux.
4. Case « 7+ » : il faut un 7 ou plus. Adversaire battu : tu prends son chiffre en points.
5. Chiffre trop petit : **le dé**. Un point d'écart = une face rouge. Rouge : l'essai est perdu.
6. **Lucarne** : dépasse l'objectif jusqu'à l'étoile pour une récompense de plus.

Une case ou un adversaire bizarre ? Passe la souris dessus, il s'explique.

## L'ascension
Huit échelons de deux matchs. L'équipe commence à 3 cartes et n'en aura jamais plus de 6.

| Échelon | Nouveauté |
|---|---|
| 2 | Case étoile : la carte compte double |
| 3 | Tremplin : la passe suivante va jusqu'à deux cases |
| 4 | Patrouille : l'adversaire bouge après chaque passe |
| 5 | Chef : les autres ont +2 tant qu'il est là |
| 6 | Vigile : un une-deux ne le bat pas |
| 7 | Jaloux : +1 à chaque combo |
| 8 | Copieur : toujours 1 de plus que ta dernière carte |
| 9 et plus | Effectif réduit : cinq cartes à poser, puis banc réduit |

## L'effectif réduit
Seulement dans les niveaux les plus durs : au-delà du huitième échelon, et dans la Course de défi à partir du National (banc) et de la Ligue (cartes).
- **Cinq cartes** : toute l'équipe reste en main, mais tu n'en poses que cinq. À toi de trouver celle qui ne joue pas.
- **Banc réduit** : deux remplaçants seulement. Touche-les en haut de l'écran pour choisir, avant la première passe. Le Videur, le Jardinier, la Cheffe d'orchestre et le Sauveur agissent avant le match et ne prennent pas de place.

## Les joueurs
40 têtes, quatre par chiffre. Ça ne change rien au jeu : deux cartes du même chiffre ne se ressemblent simplement plus. Elles se collectionnent dans l'album.

## Les bonus
10 au départ, 48 à débloquer. Chaque campagne terminée, gagnée ou perdue, en ouvre de 1 à 6 : remplaçants, talents, entraînements et objets à usage unique.

## La Course de défi
S'ouvre après l'ascension. Tu composes un deck de six cartes avec un budget, puis tu joues 30 matchs en six divisions, avec trois vies. Avant chaque match, tu choisis ta route : la calme, ou la chaude, plus dure mais mieux payée. En plus des surprises de l'ascension : saboteur, tunnels, cases basses et consignes de tir. Chaque division terminée ajoute 2 points au budget des prochains decks.

## Les commandes
| Geste | Effet |
|---|---|
| Glisser une carte sur une case, ou clic sur la carte puis sur la case | Passer |
| Clic sur un objet, puis sur le terrain | Se servir d'un objet |
| Bouton jaune, ou Espace | Tirer |
| R | Recommencer (coûte un essai) |
| 1 à 6 | Choisir une carte |
| Clic droit, ou Échap | Lâcher la carte ou l'objet |
| Échap | Pause |
| F11 | Plein écran |

## Pour modifier
- `scripts/donnees.gd` : personnages (`PERSOS`), bonus, ordre de déblocage, leçons, difficulté des échelons, piments et consignes de la course.
- `scripts/partie.gd` : les règles, le générateur d'énigmes, le chercheur de solutions et la course.
- `outils/regles.gd` vérifie les règles, les bonus et les leçons. `outils/simuler.sh` mesure la difficulté (`force`, `course`, `base`). `outils/essai.tscn` joue tout seul.
- Compiler : `godot --headless --export-release Linux export/Une-Deux-5.1.x86_64` (ou `Windows`), avec les modèles d'exportation de Godot.
- `outils/android.sh` compile l'appli Android. Il lui faut le SDK Android dans `~/Android/Sdk`, et une clé de signature dans `outils/android/` (`une-deux.keystore`, alias `une-deux`, et son mot de passe dans `mot-de-passe`). **Cette clé n'est pas dans le dépôt et ne doit jamais y être.** Sans elle, on ne peut plus mettre à jour une appli déjà installée. Pour une mise à jour, augmente `version/code` dans `export_presets.cfg`.
- `--tactile` après `--` lance la version téléphone sur ordinateur : `godot --path . -- --tactile`.
- `archive/` : les quatre premières versions.

## Crédits
Bois, lumière de studio et quelques objets du décor : Poly Haven (CC0). Police Montserrat (SIL OFL, voir `assets/polices/OFL.txt`). Personnages, terrains, icônes, musiques et bruitages fabriqués pour le jeu.
