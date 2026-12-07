# Mahara · مهارة

**Montrez votre savoir-faire, trouvez un travail.** Mahara est une application mobile où travailleuses, travailleurs et employeurs marocains publient de courtes vidéos et des photos de compétences, des offres d'emploi et des annonces de disponibilité, pour un travail permanent, saisonnier ou ponctuel, dans tous les secteurs : agriculture, construction, plomberie, électricité, bricolage, jardinage, services, sécurité, enseignement.

## Télécharger l'APK

Ouvrez l'onglet **Releases** du dépôt, puis téléchargez `Mahara.apk` sur un téléphone Android et ouvrez-le pour l'installer. Chaque envoi sur la branche `main` compile une nouvelle version (onglet **Actions**).

## Fonctionnalités de la version 1.0

- Fil vidéo vertical plein écran, filtré par secteur et par région ; « j'aime », contact, signalement.
- Publication d'une vidéo (90 s maximum) ou d'une photo, d'une offre d'emploi ou d'une annonce de disponibilité.
- Annonces avec recherche et filtres : secteur, région, type de contrat. **Aucun filtre par sexe** : le choix se fait sur les compétences (Code du travail, art. 9) ; les annonces qui écartent un sexe sont refusées.
- Candidature en un geste et suivi de son statut.
- Signalement des contenus et blocage des utilisateurs.
- Messagerie ; numéro et email masqués jusqu'à l'accord des deux parties, puis appel ou email.
- Carte des tensions : postes proposés et travailleurs disponibles par région.
- Interface en français et en arabe (affichage de droite à gauche).
- Comptes réservés aux 18 ans et plus ; consentement (loi 09-08) ; suppression du compte et des données.

## Mode démonstration

Cette version enregistre tout **sur le téléphone** (profils et annonces d'exemple inclus). Pour que les utilisateurs se voient entre eux, il faut un serveur : la classe `AppState` (`lib/state.dart`) est le seul endroit à relier à un service distant (Firebase ou Supabase), avec authentification par SMS, stockage des vidéos et notifications.

## Publication sur les stores

- **Google Play** : compte Google Play Console, clé de signature, puis `flutter build appbundle`.
- **App Store** : compte Apple Developer, Mac avec Xcode (ou service de compilation en ligne), certificat et profil de provisionnement.

## Développement

```bash
flutter create --platforms=android,ios --org ma.mahara --project-name mahara .
python3 tool/patch_platforms.py
flutter pub get
flutter run
```

## Publication

Voir [PUBLICATION.md](PUBLICATION.md) et les fiches dans `store/`.
