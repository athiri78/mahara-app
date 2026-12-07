# Mahara en site web — mise en ligne sur mahara.ma

La même application Flutter est compilée pour le web et publiée automatiquement sur
**GitHub Pages** à chaque envoi sur `main` (workflow `.github/workflows/web.yml`).

- Adresse provisoire : `https://athiri78.github.io/mahara-app/`
- Page de téléchargement : `…/telecharger.html` (navigateur + APK Android)
- Confidentialité : `…/privacy.html`

## 1. Activer GitHub Pages (une fois)

Dépôt › **Settings › Pages** › *Build and deployment* › Source : **GitHub Actions**.
Puis onglet **Actions** › « Site web Mahara » › **Run workflow**.

## 2. Acheter le domaine mahara.ma

Le `.ma` est géré par l'ANRT (registre.ma) et s'achète chez un **prestataire agréé**
(liste sur registre.ma). Vérifier d'abord que `mahara.ma` est libre (WHOIS sur registre.ma).
Si le nom est pris : `mahara-job.ma`, `maharajob.ma`, `mahara.co.ma`…

## 3. Enregistrements DNS (chez le prestataire)

| Type  | Nom / Hôte | Valeur |
|-------|-----------|--------|
| A     | @   | 185.199.108.153 |
| A     | @   | 185.199.109.153 |
| A     | @   | 185.199.110.153 |
| A     | @   | 185.199.111.153 |
| AAAA  | @   | 2606:50c0:8000::153 |
| AAAA  | @   | 2606:50c0:8001::153 |
| AAAA  | @   | 2606:50c0:8002::153 |
| AAAA  | @   | 2606:50c0:8003::153 |
| CNAME | www | athiri78.github.io |

Supprimer les autres enregistrements A / AAAA « parking » du prestataire.

## 4. Brancher le domaine sur le dépôt

1. **Settings › Pages › Custom domain** : `mahara.ma` › Save.
2. **Settings › Secrets and variables › Actions › onglet Variables › New repository variable** :
   nom `CUSTOM_DOMAIN`, valeur `mahara.ma`.
3. **Actions › Site web Mahara › Run workflow** (recompile avec la bonne adresse de base).
4. Quand la vérification DNS est verte, cocher **Enforce HTTPS** (le certificat peut
   prendre de quelques minutes à 24 h).

Conseillé : **Settings (du compte) › Pages › Add a domain** pour vérifier `mahara.ma`
et empêcher qu'un autre compte l'utilise.

## Limite actuelle

Comme l'application mobile, le site fonctionne en **mode démonstration** : les données
restent dans le navigateur de chaque visiteur. Une vidéo publiée depuis le web n'est
visible que pendant la session. Pour un vrai service partagé, il faut un serveur
(Firebase ou Supabase).
