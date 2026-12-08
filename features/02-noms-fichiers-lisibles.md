# 02 — Noms de fichiers lisibles

## Besoin
Les vidéos arrivent dans la galerie sous le nom `ReelDrop_<id>.mp4`, impossible à retrouver dans un gestionnaire de fichiers.

## Existant
- `lib/ui/app_controller.dart` : `android.saveVideo(file.path, 'ReelDrop_…')`.
- `VideoMetadata` fournit `title` et `author` (peuvent être `null`).
- `MainActivity.kt` : `DISPLAY_NAME` dans `Movies/ReelDrop`.

## À faire
- Fonction pure `galleryFileName(VideoMetadata, DateTime)` → `Auteur – Titre (AAAA-MM-JJ).mp4`.
- Nettoyer les caractères interdits (`/ \ : * ? " < > |`, retours ligne, emojis conservés si Android les accepte), limiter à ~100 caractères.
- Repli sur `ReelDrop_<id>.mp4` si titre et auteur sont absents.

## Hors périmètre
Renommer les vidéos déjà téléchargées.

## Critères d'acceptation
- Reel avec titre et auteur → nom lisible dans la galerie.
- Titre de 300 caractères ou avec `/` → nom tronqué et valide.
- Deux vidéos au même titre → Android ajoute son suffixe, aucune n'est écrasée.

## Tests
Tests unitaires de `galleryFileName` (cas nominal, caractères interdits, troncature, métadonnées absentes).
