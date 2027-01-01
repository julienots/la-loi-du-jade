# La Loi du Jade 3.2 : caméra et anneaux

Demande : la caméra bouge toute seule par moments, Duan est sur le côté, et les anneaux violets et normaux doivent agir en même temps.
Ce cahier remplace les points 1 et 4 de `CAHIER_3_1.md` là où ils se contredisent.

## 1. Caméra
- Duan est au milieu de l'image, partout : à l'arrêt, en course, au combat, pendant un pouvoir, contre un mur.
- Elle ne tourne et ne bascule que si le joueur la tourne. Ni une course, ni un ennemi, ni un pouvoir n'y touchent. Seule exception : sous le Jugement, pousser la colonne hors du champ entraîne la vue.
- Plus de décalage d'épaule, donc plus de changement d'épaule près des murs.
- Le regard passe juste au-dessus de sa tête, et un peu plus haut quand il vise : le centre de l'écran reste dégagé.
- Un grand pouvoir recule un peu la vue et ouvre le champ, sans à-coup. Secousses et balancements divisés par deux au moins.
- Contre un mur elle s'approche vite mais en glissant, et recule doucement.
- L'ancien retour automatique derrière Duan reste un choix dans les réglages, éteint au départ, même pour une ancienne sauvegarde.

## 2. Dix normaux et quatre violets ensemble
- Plus rien à échanger : les deux jeux sont toujours en main.
- Doigt : les quatorze suivent la visée. Tracé : les quatorze suivent le trait, et chaque jeu a sa fin.
- Coups : les violets frappent avec lui.
- Pouvoir, bref : le pouvoir choisi des dix et celui des violets partent d'un seul appui. Le corps fait le geste de celui qui en a besoin, l'autre jeu part de lui-même.
- Pouvoir, maintenu : roue des dix. Violet, maintenu : roue des violets. Violet, bref : leur pouvoir seul, ou l'arrêt de celui qui dure.
- Deux réserves. Celle qui est vide n'empêche pas l'autre jeu de partir.
- À l'écran, un cercle violet autour de Doigt, Tracé et Pouvoir dit que les violets partiront aussi.
- Une aide l'explique une fois, aussi à ceux qui reprennent une ancienne partie.

## 3. Preuves demandées avant livraison
- `outils/camera.tscn` : écart de Duan au centre et tours spontanés, mesurés à l'arrêt, en course, dans les rues, au combat, sous chaque pouvoir.
- `outils/ensemble.tscn` : doigt, trait, boucle, coups, réserves vides et les 36 paires de pouvoirs, par les vrais boutons ; tout revient sur les bras, personne ne reste suspendu.
- Images regardées une à une, histoire entière jouée deux fois sans erreur, anciennes sauvegardes relues.

## 3.2.1
- Auberge : les deux portes du couloir avaient un second mur invisible, jamais retire. Il n'y est plus. Les portes de sortie gardent le leur (derriere, il n'y a rien).
- Trou noir : un homme pris au bord juste avant la fin restait accroche et pouvait etre ejecte a des centaines de metres. Il est toujours relache. Un homme tenu ne traverse plus les murs.
- Outils : `portes` (les six portes, a pied), `couloir`, `trou`, et `A_PIED=1` pour jouer l'histoire sans teleportation.
