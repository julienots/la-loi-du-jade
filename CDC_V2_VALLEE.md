# La Loi du Jade, version 2 : la vallée

## Pourquoi
La ville était plate et cubique. La version 2 se passe dans une vallée cachée derrière une forêt de bambous : le sol monte, l'herbe est serrée et bouge, les maisons ont une charpente, des tuiles et des murs qui ne sont pas droits. L'histoire reste celle du père, avec des voix.

## 1. Le monde (640 x 640 m)
- Relief érodé, au mètre près : berges, buttes, terrasses de riz, falaises, montagnes tout autour. Aucun sol plat hors des cours.
- Rivière avec cascade au nord, lac au sud, sortie en gorge. Eau avec reflets, courant, berges de galets.
- Lieux : la passe (est), la forêt de bambous, le village (ouest), le dojo sur sa butte, la maison de Duan, la colline de Lan et son érable, le pont et son marché, le moulin, l'embarcadère, l'auberge du Relais, la carrière, la forteresse de Gao (nord).
- Chemins de terre et de dalles, murets, clôtures, lanternes, étals, barques, tas de bois, jarres.
- Limites naturelles : pentes, falaises, eau profonde. Jamais de mur invisible en plein champ.

## 2. L'herbe
- Brins un par un, trois distances, hauteur et couleur variées, fleurs et épis.
- Le vent passe en vagues. Elle s'écrase et se couche sous Duan, les autres, les anneaux et l'onde, puis se relève.
- Pas d'herbe dans les maisons, sur les chemins, dans l'eau. Pas d'apparition brusque.
- Budget téléphone séparé.

## 3. Les bâtiments
- Soubassement en pierres posées une par une, poteaux sur dés de pierre, poutres, chevrons, consoles, toits courbes à tuiles modelées ou chaume épais, enduit bosselé et usé en bas, treillis de fenêtre, portes en planches, galerie en bois.
- Occlusion calculée, trois niveaux de détail, lumière chaude derrière le papier la nuit.
- Dojo : portique, escalier de pierre, cour, grande salle ouverte, mannequins de bois, tambour, râtelier.

## 4. Lumière et temps
Aube, jour, soir doré, nuit de pluie, selon l'histoire. Ciel calculé, soleil, ombres longues sur toute la vallée, brume au fond, étalonnage par moment.

## 5. Histoire (textes originaux)
0. La vallée cachée : Duan, chef de guerre aux dix anneaux, traverse les bambous. Lan garde le passage. Elle ne bloque pas ses coups, elle les accompagne. Il perd, et pour la première fois ça lui plaît.
   Dix ans plus tard : la maison, Mei, le dojo, l'herbe haute. Il a rangé les anneaux.
1. Il part livrer une stèle. De la fumée. Il court. Trop tard. La boîte.
2. L'auberge du Relais : il les retrouve tous au même endroit.
3. La vallée : quatre fronts à reprendre, dans l'ordre voulu.
4. La forteresse de Gao, le duel, le choix.
5. La colline de Lan, avec Mei. Puis la vallée reste ouverte.
Mei change au fil de l'histoire : elle le regarde devenir ce que sa mère avait arrêté. C'est le vrai enjeu.

## 6. Voix
Synthèse vocale libre et hors ligne, une voix par personnage, traitée (grain, pièce, dehors, oreillette). Chaque réplique relue par reconnaissance vocale. Sous-titres gardés, réglage du volume des voix.

## 7. Personnage
- Coup choisi selon la distance, l'angle et l'élan ; enchaînements variés, jamais deux fois la même suite de suite.
- Pieds posés sur la pente, corps qui penche en montée, main qui frôle l'herbe, tête qui regarde ce qui compte.
- Modèle de Duan et anneaux d'origine inchangés dans leur forme ; matière des anneaux affinée.

## 8. Contrôles avant livraison
Partie complète au robot, pieds, arrêts, toucher, écrans de téléphone, images de chaque lieu à chaque heure, zéro erreur, hors ligne, APK signé et relu.

## 9. Etat a la livraison 2.0
- Fait : vallee, herbe, batiments, dojo, interieurs, histoire en 6 etapes, 182 repliques parlees, 17 frappes, tracé et guidage au doigt, deux fins, monde libre.
- Place du marche : puits, charrettes, sacs, paniers de fruits, jarres. Caisses d'armes et alambics sculptes.
- Verts desatures, terre sans motif repete, aucun rocher accroche aux parois.
- Controles passes : robot sur toutes les etapes sans mort ni erreur, appuis des pieds, arrets, tactile paysage et portrait, APK extrait et rejoue.
- Non mesure ici : fluidite sur un vrai telephone.

## 10. Version 2.1 : fluidité (Galaxy A26 5G) et fin de la pluie
Règle : même image qu'en 2.0, comparée côte à côte (place, prairie, cascade, lac, nuit, soir, portraits, dojo).
- Pluie retirée partout : gouttes, sol mouillé, éclairs, son. La nuit garde la lune et la brume.
- Sol : bruit lu dans une texture au lieu d'être calculé, détails sautés là où ils ne se voient pas, lampes comptées, version allégée dans le reflet de l'eau.
- Ciel dessiné en dernier, seulement là où rien ne le cache. Ombres douces : lecture courte quand tout le filtre est d'accord. Passes d'image sans profondeur inutile.
- Chauffe : pendant le chargement, tout ce qui peut apparaître est préparé (ennemis, dragon, intérieurs, effets). Critère : zéro shader compilé après le chargement (il y en avait 41).
- Rythme : verrou à 60 images/s sur l'écran 120 Hz. Cinq paliers de définition, choisis au chargement (jamais sous 80 %), baisse si l'image tombe, remontée dans un moment calme. Aucun vidage de l'écran au changement.
- Tests : prof2.js (shaders), fuite.js (mémoire), rythme.js (horloge simulée), monte.js (montée à pied), robot, tactile 832x384, APK.
- Non mesurable ici : la cadence réelle sur le téléphone.

## 11. Version 2.2 : corps, inertie, caméra (locomotion)

But : le personnage doit peser, répondre tout de suite, et ne jamais glisser, se téléporter ni changer de pose d'un coup. Même exigence pour les ennemis, la lumière et l'interface. Coût nul sur le téléphone.

### Ce qui est en place
- **Recherche de mouvement** (motion matching) : 4096 images de capture réelle et leur miroir. Dix fois par seconde, le jeu cherche la pose qui colle le mieux au corps actuel et au trajet demandé : départs, arrêts, virages et volte-face sont de vraies prises, pas des boucles accélérées. Héros et ennemis.
- **Inertie des os** : plus de fondu entre deux animations. Chaque os garde sa vitesse et rejoint la nouvelle pose sur un ressort amorti. Un cap imposé (roulade, exécution, parade, chute, parler à quelqu'un) est absorbé par le corps de la même façon.
- **Pieds** : verrouillés au sol en position et en angle, relâchés avec leur vitesse, semelle qui épouse la pente, genou stabilisé. Le pied ne se verrouille que s'il est vraiment arrivé.
- **Saut capturé** : appui, montée, suspension et réception choisis selon la vitesse ; mémoire de touche 0,15 s, tolérance de bord 0,12 s.
- **Collisions** : il ralentit et longe un mur au lieu de courir sur place. Les coups touchent un point réel du corps adverse.
- **Caméra à ressorts** : suivi, recentrage doux au pouce, recul en course, cadrage de combat, à-coups d'impact.
- **Interface tactile** : icônes sous le pouce en arc, « Agir » visible seulement s'il y a quelque chose à faire, « Onde » grisée sans souffle, noms qui s'effacent après quatre minutes, jauges qui disparaissent hors danger.
- **Lumière** : aube, soir, couchant et nuit réétalonnés ; la nuit, les feuillages perdent leur vert vif.

### Mesures (60 images/s, scripts de contrôle)
| Critère | Visé | Obtenu |
|---|---|---|
| 90 % de la vitesse de course | < 0,5 s | 0,43 s |
| Glisse médiane du pied posé | 0 | 0,00 m/s |
| Glisse au contact, volte-face | < 4 m/s sur une image | 3,96 (avant : 10,1) |
| Arrêt marche / course / sprint | 0,5 à 2,5 m | 0,56–0,79 / 1,14–1,37 / 1,97–2,38 m |
| Rotation d'un os, marche / course | < 600 / < 1000 °/s | 523 / 919 °/s |
| Caméra, hors saut | < 40 °/s | 30 °/s |
| Recherche + corps, par image | < 0,15 ms | 0,08 ms (machine de test) |
| Shaders compilés en jeu | 0 | 0 |

Limite connue : les mesures de fluidité sur machine de test sont relatives. Le verdict se fait sur le Galaxy A26 5G.

