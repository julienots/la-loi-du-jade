#!/bin/bash
# Assemble l'APK. Besoin de : aapt, dalvik-exchange, zipalign, apksigner, javac, android.jar (chemin dans $ANDROID_JAR), three (dossier build dans $THREE)
set -e; cd "$(dirname "$0")"; T=$(mktemp -d); A=$T/assets/web; mkdir -p $A $T/cls ../export
cp -r ../web/. $A/; mkdir -p $A/polices; cp polices/* $A/polices/; cp "$THREE/three.module.min.js" $A/three.module.min.js
python3 - "$A/index.html" <<'P'
import re,sys
f=sys.argv[1];t=open(f).read();t,a=re.subn(r'<link rel="stylesheet" href="https://fonts[^>]*>','<link rel="stylesheet" href="polices/polices.css">',t);t,b=re.subn(r'https://cdn\.jsdelivr\.net/npm/three@[^"]*','./three.module.min.js',t);assert a==1 and b==1 and 'https://' not in t;open(f,'w').write(t)
P
javac -nowarn --release 8 -cp "$ANDROID_JAR" -d $T/cls java/*.java 2>&1 | grep -v "^Picked\|warning\|^Note" || true
(cd $T/cls && dalvik-exchange --dex --min-sdk-version=26 --output=$T/classes.dex . )
aapt package -f -M AndroidManifest.xml -S res -A $T/assets -I "$ANDROID_JAR" -0 arsc -0 webp -0 woff2 -0 png -F $T/a.apk
(cd $T && aapt add a.apk classes.dex >/dev/null); zipalign -f -p 4 $T/a.apk $T/b.apk
# la meme cle doit servir a chaque mise a jour
export CLE_PASSE
: "${CLE_PASSE:?mot de passe de la cle : CLE_PASSE=... bash construit.sh}"
[ -f cle.jks ] || keytool -genkeypair -keystore cle.jks -storepass "$CLE_PASSE" -keypass "$CLE_PASSE" -alias jeu -keyalg RSA -keysize 3072 -validity 12000 -dname "CN=La Loi du Jade" 2>/dev/null
apksigner sign --ks cle.jks --ks-pass env:CLE_PASSE --min-sdk-version 26 --out ../export/LaLoiDuJade.apk $T/b.apk
rm -rf "$T" ../export/*.idsig; ls -la ../export
