# La Loi du Jade : cahier des charges

## Intention
Jeu d'action 3D en monde ouvert, jouable dans le navigateur (ordinateur et téléphone). Un père en deuil, surpuissant, démonte un cartel. Référence de ressenti : Sifu (impact des coups), Batman Arkham (foule, peur), Infamous (déplacement). Histoire, noms, costume, ville et musique sont créés pour le jeu ; les anneaux sont le modèle réalisé au départ pour le développeur.

## Héros : Duan Kuo, tailleur de pierre
Le modèle 3D d'origine, inchangé (choix du développeur) : même tête, même corps, tunique rouge brocart, ceinture, dragon au dos. Les anneaux aux bras sont ceux d'origine.

## Arme : les dix anneaux d'origine
Les dix anneaux du premier modèle 3D, repris tels quels (choix du développeur) : acier vieilli, un motif gravé par anneau (vagues, nuages, écailles, flammes, montagnes, vent, bambou, tonnerre, lotus, dragon), énergie or. Cinq par avant-bras, à la taille et à la place exactes du personnage d'origine. Ils suivent l'os du bras, ils ne flottent pas.

## Histoire (originale)
Port-Cendre, ville portuaire imaginaire. Duan Kuo taille la pierre, comme son père. Sa femme Lan est journaliste ; elle prépare l'article qui peut faire tomber les Crocs Noirs, le cartel de Gao. Leur fille Mei a huit ans.
1. **L'atelier** : un soir de pluie. On marche dans la maison-atelier, on parle à Lan et Mei, on allume les lanternes. Lan lui confie une clé. Il sort livrer une stèle.
2. **La stèle** : il revient trop tard. Rien de montré crûment : porte ouverte, lanterne au sol, pluie. Mei est vivante, cachée. En gravant la stèle de Lan, la pierre se fend : dix anneaux d'acier dorment dedans et répondent à sa colère.
3. **L'immeuble Sorel** : les tueurs s'y cachent. Hall, couloir, salle de jeu, toit. Ils ont peur, il avance. Kai, quinze ans, la source de Lan, le guide à l'oreillette.
4. **La ville** : monde ouvert. Les notes de Lan désignent quatre fronts : port, marché aux néons, casino, laboratoire. Ordre libre.
5. **La tour Gao** : ascension, garde rapprochée, duel.
6. **Fin** : livrer Gao avec l'article de Lan, ou l'achever. La dernière scène change : la une du journal, ou le silence de l'atelier.

## Systèmes
- **Combat** : enchaînement de 4 coups, coup chargé, esquive, parade qui renvoie les balles, exécution au ralenti. Arrêt sur image à l'impact, secousse de caméra, projection physique des corps.
- **Anneaux** : tir, fouet, onde de choc au sol, bouclier, bond propulsé et plané. Jauge d'énergie rechargée en frappant.
- **Visée du doigt** (pouvoir principal, idée du développeur) : visée maintenue, il pointe l'index et les anneaux partent en file, guidés en direct par la direction visée. Ils serpentent, traversent plusieurs ennemis, ricochent sur les murs. Au relâchement, ils reviennent se verrouiller un par un sur les avant-bras, avec un claquement par anneau. On peut marcher en guidant. L'énergie limite la durée.
- **Matière des pouvoirs** (niveau cinéma, demande du développeur) : l'air se tord devant l'onde de choc, la pluie s'écarte, le sol se fend et rougeoie puis refroidit, des blocs se soulèvent puis partent, les objets légers du décor s'envolent et restent où ils tombent, des arcs relient les anneaux, leur lumière éclaire vraiment murs, sol et corps. Chaque pouvoir a sa figure : hélice puis couronne (onde), double roue devant le bras (garde), vrille autour du poing (coup lourd), appui sous les pieds (double saut), comète (plongée), file guidée (doigt).
- **Le dragon** (pouvoir ultime) : la colère monte à chaque coup porté, reçu ou paré, dix petits anneaux s'allument un à un. Pleine, elle libère un dragon d'acier vieilli et d'or en fusion, long de quatorze mètres, sculpté pour le jeu, avec les dix anneaux enfilés sur le corps. Il naît en spirale autour de Duan, rugit, chasse les ennemis un par un pendant sept secondes, puis se défait en braises et les anneaux rentrent aux bras. Touche R, bouton Dragon au doigt, clic du stick droit à la manette.
- **Peur** : chaque ennemi a un courage. Voir tomber un allié, une exécution ou une approche lente le fait chuter : hésiter, reculer, trembler, lâcher son arme, fuir, se rendre. Le chef de groupe tient les autres.
- **Ennemis** : homme de main, lame, pistolet, colosse, lieutenant. Gao en trois phases.
- **Monde** : ville de nuit sous la pluie, environ 600 m de côté, néons, circulation, passants qui s'écartent, toits accessibles. Emprise du cartel visible par quartier, elle recule quand on gagne.
- **Activités** : convois à stopper, planques à brûler, passants à défendre, pages du carnet de Lan à retrouver.
- **Progression** : cinq améliorations des anneaux, sauvegarde automatique.

## Présentation
Cinématiques en temps réel, sous-titres français, musique adaptative et sons synthétisés, éclairage nocturne, reflets au sol, pluie, étincelles. Écran titre, pause, réglages (son, qualité, sensibilité), commandes clavier/souris, manette, tactile.

## Écran
Paysage toujours. Sur téléphone, plein écran et verrouillage quand le navigateur l'accepte ; sinon l'image et les commandes pivotent d'un quart de tour, le jeu ne se bloque jamais sur un message.

## Réalisme et contenu
- Rendu de film : lampes et reflets physiques, sol mouillé à reflet réel, ombres de contact, brume lumineuse, profondeur de champ en scène, étalonnage type caméra.
- Objets, arbres et voitures scannés (87 objets, 6 voitures), matières scannées. Pas de formes simplistes.
- Sans coutures : ni écran de chargement ni fondu entre rue, immeuble et étages ; la caméra passe derrière le dragon du dos.
- Sources libres (CC0) : MakeHuman, ambientCG, Poly Haven et le miroir GitHub zuujis-cc0. Aucun achat.

## La rue
- Abribus à affiches éclairées, distributeurs, chariots de nouilles qui fument, kiosques à journaux, massifs plantés, guirlandes du marché, câbles entre les immeubles, bouches de vapeur. Au port : cargo à quai, passerelle, phare au large.
- Des gens : passants sous parapluie, vendeurs, clients, voyageurs qui attendent le bus. Ils regardent Duan passer et fuient les combats.
- Les affiches racontent : Gao s'y présente en bienfaiteur (« Bâtir Port-Cendre ensemble »), à côté d'avis de disparition.
- Un bol de nouilles au comptoir soigne, et le vendeur parle.
- Sons de rue : bavardages, friture, voitures qui passent, corne du cargo, sirène au loin.

## Mouvements
- Source : captures d'acteurs réels (base de l'université Carnegie Mellon, libre pour la recherche et le commerce). 58 gestes, 6 gestes de pouvoir faits à la main (doigt, rappel, plané) faute de capture.
- Chaîne : `src/bvh.py` (lecture) → `src/capture.py` (transfert, appuis, boucles) → `src/mouvements.py` (choix des coupes) → `web/data/gestes.bin`.
- En jeu : le pied posé reste où il s'est posé et suit trottoirs et marches ; le corps avance comme l'acteur ; un coup reçu fait partir le buste et la tête puis revient ; on se penche dans les virages. En dialogue, les personnages se regardent et celui qui parle bouge les mains.
- Vitesses réelles : marche 1,65 m/s, course 4,5, sprint 7,8.
- Mention demandée par la source : « The data used in this project was obtained from mocap.cs.cmu.edu. The database was created with funding from NSF EIA-0196217. » (affichée dans la pause).
- Bras : au repos, à la marche et en course, l'écart latéral est limité (`serre` dans `src/mouvements.py`) sans toucher au balancement ; l'épaule participe au geste (`epaules`). Personne ne penche debout (`droit`).
- Debout : posture reconstruite (`debout`) : jambes tendues, poids sur une jambe, dos droit, bras un peu décollés ; les micro-mouvements viennent de la capture. Marche : jambe d'appui dépliée (`releve`), balancement mesuré (`ballant`).
- Attente : après 5 s immobile, Duan regarde ses anneaux et tourne le poignet, puis se détend la nuque (`attend1`, `attend2`), sauf en combat.
- Manches de Duan : le tissu suit le bras, la peau ne le traverse dans aucun geste (`src/manches.py`, à relancer si le modèle change).

## Caméra et coût
- Duan occupe un peu plus de la moitié de la hauteur d'image : 2,7 m en ville, 2,45 m en intérieur, 40 cm de recul en combat, champ de 54°.
- Ce qui passe entre la caméra et Duan s'efface en grain fin (arbres, objets, voitures, ennemis, dragon). Dos au mur, la caméra passe par-dessus l'épaule.
- Trois finesses par objet : proche, lointain, reflet. Ombres et reflets n'utilisent jamais le modèle complet des anneaux ni toute la chevelure. Objectif téléphone : sous 1,8 million de triangles au pire endroit (le marché), autour d'un million ailleurs.

## La boîte (ouverture de l'histoire)
- Duan a enfermé ses dix anneaux par amour, le jour où Lan a dit oui. Lan et Mei en parlent dès l'atelier.
- Trois nuits après sa mort : il grave son nom, s'effondre, se relève en criant, fend la stèle à coups de poing. Puis le joueur brise le sceau, défait les loquets, soulève le couvercle (une touche ou un toucher ; sans réponse, Duan finit par le faire).
- Souvenir de la promesse, « Pardonne-moi », les anneaux se lèvent un par un, tournent autour de lui et se referment sur ses bras. Mei a tout vu.
- `web/coffre.js` : coffre laqué, bronze, soie, cire, nom gravé et fissures. Dialogues et noms originaux.

## Tracé
- Bouton « Tracé » (touche T) : on dessine sur l'écran, le temps ralentit, les dix anneaux suivent la courbe dans l'espace et frappent ce qu'ils croisent. Boucle fermée : ils se resserrent sur ceux qui sont dedans.
- Glisser directement depuis le bouton marche aussi. Appris dans l'immeuble Sorel après le premier combat. Code : `web/trait.js`.

## Retour des anneaux
- Ils reviennent en file devant le poing tendu, passent la main un par un et claquent au poignet : étincelles, recul du bras, rebond du métal, vibration.

## Posture et netteté
- À l'arrêt, un pied mal placé fait un vrai petit pas : plus de corps penché. Garde de combat debout, de trois quarts, main ouverte devant (geste `garde`).
- Image : anticrénelage puis agrandissement net à la définition réelle de l'écran, y compris en qualité réduite.
- Décor : clôture de jardin à piliers, fenêtres rondes et tuiles ; toits avec gaines, évents, verrières, linge et pergolas (hasard séparé, le plan de la ville ne change pas).

## Critères d'acceptation
- Histoire jouable du titre à la fin sans blocage, testée par un robot de jeu.
- Aucun pied qui glisse de façon visible, aucun membre dans le décor en jeu normal, aucune chute hors du monde.
- 60 images/s visées sur ordinateur, 30 sur téléphone, avec qualité adaptative ; mesure honnête de ce qui n'a pas pu être testé.
- Aucun dialogue tronqué, aucune commande masquée sur un écran de 844 × 390, téléphone tenu droit ou couché.
- Aucune erreur en console. Aucun service payant.

## Ordre de fabrication
Héros père → animations de combat → ennemis → moteur (déplacement, caméra, combat, peur) → immeuble → ville → fronts et tour → cinématiques → son → équilibrage → tests complets.
