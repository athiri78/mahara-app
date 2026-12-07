"""Complète le dossier web/ généré par `flutter create` : titre, langue, description, manifeste.

Usage : python3 tool/patch_web.py
"""
import json
import pathlib
import re

WEB = pathlib.Path("web")
TITLE = "Mahara – Emploi en vidéo au Maroc"
DESC = ("Mahara : montrez votre savoir-faire en vidéo et trouvez un travail permanent ou "
        "saisonnier partout au Maroc. Agriculture, BTP, plomberie, électricité, services, "
        "enseignement…")

index = WEB / "index.html"
html = index.read_text(encoding="utf-8")
html = re.sub(r"<html[^>]*>", '<html lang="fr">', html, count=1)
html = re.sub(r"<title>.*?</title>", f"<title>{TITLE}</title>", html, count=1, flags=re.S)
html = re.sub(r'<meta name="description" content="[^"]*">',
              f'<meta name="description" content="{DESC}">', html, count=1)
extra = (
    f'  <meta property="og:title" content="{TITLE}">\n'
    f'  <meta property="og:description" content="{DESC}">\n'
    '  <meta property="og:image" content="icons/Icon-512.png">\n'
    '  <meta name="theme-color" content="#1B2A4E">\n'
)
if "og:title" not in html:
    html = html.replace("</head>", extra + "</head>", 1)
html = re.sub(r'<meta name="apple-mobile-web-app-title" content="[^"]*">',
              '<meta name="apple-mobile-web-app-title" content="Mahara">', html)
index.write_text(html, encoding="utf-8")

manifest = WEB / "manifest.json"
m = json.loads(manifest.read_text(encoding="utf-8"))
m.update({
    "name": "Mahara – Emploi en vidéo",
    "short_name": "Mahara",
    "description": DESC,
    "lang": "fr",
    "start_url": ".",
    "display": "standalone",
    "background_color": "#0E9C8F",
    "theme_color": "#1B2A4E",
})
manifest.write_text(json.dumps(m, ensure_ascii=False, indent=2), encoding="utf-8")
print("web/ complété")
