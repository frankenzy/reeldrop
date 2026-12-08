# 03 — Recherche et tri de l'historique

## Besoin
L'historique grandit ; retrouver une vidéo demande de faire défiler toute la liste.

## Existant
- `DownloadRecord` : `title`, `author`, `downloadedAt`, `sizeBytes`.
- `lib/ui/home_page.dart` affiche `controller.records`.

## À faire
- Champ de recherche (titre ou auteur, insensible à la casse et aux accents).
- Tri : plus récent (défaut), plus ancien, plus lourd.
- Filtrage et tri en mémoire, sans modifier le stockage JSON.

## Hors périmètre
Dossiers, tags, favoris.

## Critères d'acceptation
- Taper « eleve » trouve « Élève ».
- Recherche sans résultat → message « Aucune vidéo » et pas de liste vide muette.
- Le tri choisi reste actif pendant la recherche.

## Tests
Test unitaire de la fonction de filtrage/tri ; test widget du champ de recherche.
