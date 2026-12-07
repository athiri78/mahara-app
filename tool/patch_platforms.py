"""Complète les fichiers Android et iOS générés par `flutter create` :
nom affiché, permissions, requêtes d'intentions (appel, email) et textes d'autorisation iOS."""
import re, pathlib

man = pathlib.Path("android/app/src/main/AndroidManifest.xml")
m = man.read_text()
m = re.sub(r'android:label="[^"]*"', 'android:label="Mahara"', m, count=1)
perms = ['android.permission.INTERNET', 'android.permission.CAMERA', 'android.permission.RECORD_AUDIO']
for p in perms:
    if p not in m:
        m = m.replace("<application", f'<uses-permission android:name="{p}"/>\n    <application', 1)
intents = """        <intent><action android:name="android.intent.action.DIAL"/><data android:scheme="tel"/></intent>
        <intent><action android:name="android.intent.action.SENDTO"/><data android:scheme="mailto"/></intent>
        <intent><action android:name="android.intent.action.VIEW"/><data android:scheme="https"/></intent>"""
if "android.intent.action.DIAL" not in m:
    if "<queries>" in m:
        m = m.replace("<queries>", "<queries>\n" + intents, 1)
    else:
        m = m.replace("</manifest>", "    <queries>\n" + intents + "\n    </queries>\n</manifest>")
man.write_text(m)

plist = pathlib.Path("ios/Runner/Info.plist")
if plist.exists():
    p = plist.read_text()
    p = re.sub(r"(<key>CFBundleDisplayName</key>\s*<string>)[^<]*(</string>)", r"\1Mahara\2", p)
    extra = {
        "NSCameraUsageDescription": "Mahara utilise l'appareil photo pour filmer vos compétences.",
        "NSMicrophoneUsageDescription": "Mahara utilise le micro pour enregistrer le son de vos vidéos.",
        "NSPhotoLibraryUsageDescription": "Mahara accède à vos photos et vidéos pour les publier.",
    }
    for k, v in extra.items():
        if k not in p:
            p = p.replace("<dict>", f"<dict>\n\t<key>{k}</key>\n\t<string>{v}</string>", 1)
    if "LSApplicationQueriesSchemes" not in p:
        p = p.replace("<dict>", "<dict>\n\t<key>LSApplicationQueriesSchemes</key>\n\t<array><string>tel</string><string>mailto</string></array>", 1)
    plist.write_text(p)
print("plates-formes complétées")

# ---------------------------------------------------------------- signature Android (clé d'envoi Google Play)
# La clé est fournie par variables d'environnement (secrets GitHub) ; sans elles, signature de débogage.
kts = pathlib.Path("android/app/build.gradle.kts")
groovy = pathlib.Path("android/app/build.gradle")
if kts.exists():
    g = kts.read_text()
    if "MAHARA_KEYSTORE" not in g:
        block = '''    signingConfigs {
        create("release") {
            val ks = System.getenv("MAHARA_KEYSTORE")
            if (ks != null) {
                storeFile = file(ks)
                storePassword = System.getenv("MAHARA_KEYSTORE_PASSWORD")
                keyAlias = System.getenv("MAHARA_KEY_ALIAS")
                keyPassword = System.getenv("MAHARA_KEY_PASSWORD")
            }
        }
    }

    buildTypes {'''
        g = g.replace("    buildTypes {", block, 1)
        g = g.replace('signingConfig = signingConfigs.getByName("debug")',
                      'signingConfig = if (System.getenv("MAHARA_KEYSTORE") != null) signingConfigs.getByName("release") else signingConfigs.getByName("debug")', 1)
        kts.write_text(g)
elif groovy.exists():
    g = groovy.read_text()
    if "MAHARA_KEYSTORE" not in g:
        block = '''    signingConfigs {
        release {
            if (System.getenv("MAHARA_KEYSTORE") != null) {
                storeFile file(System.getenv("MAHARA_KEYSTORE"))
                storePassword System.getenv("MAHARA_KEYSTORE_PASSWORD")
                keyAlias System.getenv("MAHARA_KEY_ALIAS")
                keyPassword System.getenv("MAHARA_KEY_PASSWORD")
            }
        }
    }

    buildTypes {'''
        g = g.replace("    buildTypes {", block, 1)
        g = g.replace("signingConfig = signingConfigs.debug", 'signingConfig = System.getenv("MAHARA_KEYSTORE") != null ? signingConfigs.release : signingConfigs.debug', 1)
        g = g.replace("signingConfig signingConfigs.debug", 'signingConfig System.getenv("MAHARA_KEYSTORE") != null ? signingConfigs.release : signingConfigs.debug', 1)
        groovy.write_text(g)
print("signature configurée")
