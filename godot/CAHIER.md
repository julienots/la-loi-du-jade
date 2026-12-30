# La Loi du Jade, version Godot : cahier des charges

Moteur : Godot 4.8, rendu Mobile (Vulkan), code en GDScript. Appareil de référence : Galaxy A26 5G.

## Objectifs mesurables
- 60 images par seconde en marche, course et combat ; jamais moins de 50 sur une seconde.
- Pire image sous 34 ms en jeu, hors premier chargement.
- 450 000 triangles au plus par image, 350 appels de dessin au plus dans la vallée ouverte.
- Calcul par image sous 6 ms sur l'appareil avec quinze ennemis actifs.
- Duan, sa tenue et les dix anneaux restent ceux du modèle d'origine.

## Fait dans l'essai 1
- Vallée entière : relief, rivière, 29 types de bâtiments, forêts, herbe couchée par les pas, vent.
- Duan : motion matching, pieds verrouillés, inclinaison, regard, deux sauts, escalade, plané.
- Combat : enchaînements, coup lourd, exécution, esquive, parade, onde, anneaux guidés, trait au doigt.
- Quatre groupes de Crocs Noirs (sbire, lame, colosse).
- Compteur à l'écran et finesse d'image réglée en continu.

## Reste à basculer depuis la version web
- Histoire, dialogues et voix, coffre des anneaux, Lan, Mei, Kai, Gao.
- Intérieurs (dojo, auberge, salle), dragon, rage, cycle des lumières, villageois, animaux.
- Menus, sauvegarde, réglages.

## Outils
- `outils/robot.gd` : scénarios joués à pas fixe (marche, virages, combat, anneaux, foule, coût, hasard).
- `outils/essai.gd` : photos de points de vue, comptage des triangles par famille.
- `outils/allege.gd`, `silhouettes.gd`, `rapide.py`, `sons.py`, `ombres.py` : préparation des données.
