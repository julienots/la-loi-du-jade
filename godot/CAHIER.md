# La Loi du Jade, version Godot : cahier des charges

Moteur : Godot 4.8, rendu Mobile (Vulkan), code en GDScript. Appareil de référence : Galaxy A26 5G.

## Objectifs mesurables
- 60 images par seconde en marche, course et combat ; jamais moins de 50 sur une seconde.
- Pire image sous 34 ms en jeu, hors premier chargement.
- 450 000 triangles au plus par image, 350 appels de dessin au plus dans la vallée ouverte.
- Calcul par image sous 6 ms sur l'appareil avec quinze ennemis actifs.
- Duan, sa tenue et les dix anneaux restent ceux du modèle d'origine.

## Fait dans la 3.0
- Vallée entière : relief, rivière avec vrai reflet, bâtiments, forêts, herbe couchée par les pas, vent, cycle des lumières.
- Duan : motion matching, pieds verrouillés, inclinaison, regard, deux sauts, escalade, plané.
- Anneaux d'origine, onde, parade, guidage au doigt, trait à l'écran, dragon, rage.
- Combat : enchaînements, coup lourd, exécution, esquive ; sbires, lames, colosses, Gao.
- Histoire complète avec dialogues, voix, coffre des anneaux, Lan, Mei, Kai et les choix.
- Intérieurs : atelier, auberge, salle de Gao. Villageois, poules, canards, papillons, hirondelles.
- Menus, sauvegarde, réglages, mesure de fluidité.

## État des mesures
- Histoire jouée de bout en bout par un robot, plusieurs graines et les deux choix, sans erreur de script.
- Calcul du jeu : environ 1 ms par image en moyenne sur la machine de développement, pas sur l'appareil.
- Triangles : 515 000 à 723 000 par image selon la vue. L'objectif de 450 000 n'est pas atteint.
- Images par seconde sur le Galaxy A26 : à mesurer (Réglages, « Mesure de fluidité »).

## Outils
- `outils/robot.gd` : scénarios joués à pas fixe (marche, virages, combat, anneaux, foule, coût, hasard).
- `outils/essai.gd` : photos de points de vue, comptage des triangles par famille.
- `outils/allege.gd`, `silhouettes.gd`, `rapide.py`, `sons.py`, `ombres.py` : préparation des données.
