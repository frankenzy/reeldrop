# 08 — Mise à jour via GitHub Releases

## Besoin
Les APK sont construits et copiés à la main ; le téléphone ne sait pas qu'une nouvelle version existe.

## Existant
- Signature avec `~/.android/debug.keystore` (voir README).
- Version dans `pubspec.yaml`.

## À faire
- GitHub Action : sur un tag `v*`, `flutter test`, build APK, publication en Release.
- Signature : passer à une clé de release dédiée stockée en secret GitHub. Décision à valider : changer de clé impose une désinstallation unique.
- Dans l'app : au démarrage (au plus une fois par jour), lire `releases/latest` de l'API GitHub, comparer à la version installée, proposer « Télécharger la mise à jour » qui ouvre l'installateur Android (`REQUEST_INSTALL_PACKAGES`).

## Hors périmètre
Mise à jour silencieuse, canal bêta.

## Critères d'acceptation
- Pousser un tag → Release avec APK en moins de 15 min.
- App en version N, Release N+1 → proposition de mise à jour ; l'APK s'installe par-dessus.
- Pas de réseau ou API GitHub indisponible → aucun message d'erreur à l'utilisateur.

## Tests
Test unitaire de la comparaison de versions ; recette manuelle d'une mise à jour complète.
