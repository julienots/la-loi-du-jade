# La Loi du Jade

Jeu d'action en 3D dans une vallée ouverte. Duan Kuo reprend ses dix anneaux et remonte la piste des Crocs Noirs jusqu'à leur chef, Gao.

Version 2.2. Android 8 ou plus, en paysage, sans connexion.

![Écran titre](rendus/titre.jpg)

## Jouer
- **Android** : installer `export/LaLoiDuJade.apk`.
- **Navigateur** : servir le dossier `web/` (three.js 0.170 est chargé par `index.html`), par exemple `python3 -m http.server -d web`.

## Dossiers

- `godot/` : la version Godot 4.8, jeu complet (3.2.1) (voir `godot/CAHIER.md`, `godot/CAHIER_3_1.md` et `godot/CAHIER_3_2.md`). Ouvrir le dossier dans Godot, ou `godot --path godot`.
- `web/` : le jeu (JavaScript, three.js, WebGL2) et ses données dans `web/data/`
- `src/` : scripts Blender et Python qui fabriquent personnages, bâtiments, gestes et textures
- `textures/` : textures sources
- `android/` : l'enveloppe Android et son script de construction
- `CAHIER_DES_CHARGES.md`, `CDC_V2_VALLEE.md` : cahiers des charges

## Construire l'APK
```
cd android
CLE_PASSE=... ANDROID_JAR=/chemin/android.jar THREE=/chemin/three/build bash construit.sh
```
La clé de signature n'est pas dans le dépôt. Sans elle, une nouvelle clé est créée et l'APK obtenu ne peut pas remplacer celui déjà installé.

## Crédits
- Corps : MakeHuman (CC0). Textures : ambientCG et Poly Haven (CC0).
- Mouvements : The data used in this project was obtained from mocap.cs.cmu.edu. The database was created with funding from NSF EIA-0196217.
