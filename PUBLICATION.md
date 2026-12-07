# Publier Mahara sur Google Play et l'App Store

## 0. Avant tout
1. Remplacez l'email de contact dans `lib/config.dart` (`supportEmail`).
2. Activez le site (qui contient aussi la page de confidentialité) : dépôt GitHub › **Settings › Pages** › Source **« GitHub Actions »**. Voir `SITE-WEB.md`. La page sera en ligne à `https://athiri78.github.io/mahara-app/privacy.html` (puis `https://mahara.ma/privacy.html` une fois le domaine branché).
3. Faites des captures d'écran de l'application installée (fil, offres, messagerie, régions).

## 1. Google Play (Android)

### Une seule fois
1. Créez un compte sur https://play.google.com/console (25 $ une fois, pièce d'identité demandée).
2. Ajoutez les 4 secrets de signature dans GitHub (fichier `SECRETS_GITHUB.txt` fourni à part) : dépôt › **Settings › Secrets and variables › Actions › New repository secret**.
3. Relancez la compilation (onglet **Actions** › « Compiler Mahara » › **Run workflow**). La release contiendra **Mahara-GooglePlay.aab**, signé avec votre clé.

### Dans la Play Console
1. **Créer une application** : nom « Mahara – Emploi en vidéo », langue par défaut français, application gratuite.
2. **Fiche du Store** : textes et visuels de `store/fiche-stores.md`.
3. **Contenu de l'application** : politique de confidentialité (lien ci-dessus), accès (aucun identifiant requis), annonces (non), classification du contenu, public cible (18 ans et plus), sécurité des données (voir la fiche).
4. **Test fermé** : envoyez `Mahara-GooglePlay.aab`, acceptez « Play App Signing », ajoutez au moins **12 testeurs** (adresses Gmail) qui restent inscrits **14 jours de suite** : c'est obligatoire pour les comptes personnels créés après le 13 novembre 2023.
5. Après les 14 jours : **Demander l'accès à la production**, puis publier.

## 2. App Store (iPhone)

### Une seule fois
1. Inscrivez-vous au programme Apple Developer : https://developer.apple.com/programs (99 $ par an).
2. Dans **App Store Connect** › Mes apps › **+** : nom « Mahara – Emploi en vidéo », identifiant de lot **ma.mahara.mahara**, SKU `mahara`.
3. Dans App Store Connect › Utilisateurs et accès › **Intégrations** : créez une clé API (rôle « App Manager ») et téléchargez le fichier `.p8`.
4. Créez un compte gratuit sur https://codemagic.io, connectez le dépôt GitHub `mahara-app`, puis dans **Teams › Integrations › App Store Connect** ajoutez la clé API sous le nom **Mahara ASC**.

### Compiler et envoyer
1. Dans Codemagic, lancez le workflow **Mahara iOS – App Store** (fichier `codemagic.yaml`) : il compile, signe et envoie l'application sur **TestFlight**.
2. Dans App Store Connect : remplissez la fiche (textes de `store/fiche-stores.md`, captures iPhone 6,7 et 6,5 pouces), la confidentialité, la classification (17+ conseillé pour une messagerie entre adultes), et collez la « Note pour la revue ».
3. Sélectionnez la version TestFlight et cliquez sur **Soumettre pour vérification**.

## 3. Points d'attention pour la validation
- Version actuelle en **mode démonstration** (données sur le téléphone) : idéale pour le test fermé. Pour la mise en production, prévoir le serveur (comptes, vidéos partagées, modération), sinon les stores peuvent juger l'application trop limitée.
- Modération exigée par Apple pour les contenus des utilisateurs : signalement, blocage et conditions acceptées à l'inscription sont en place ; il faudra traiter les signalements sous 24 heures une fois le serveur en service.
