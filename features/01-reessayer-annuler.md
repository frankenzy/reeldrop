# 01 — Réessayer et annuler

## Besoin
Quand un téléchargement échoue, le lien est perdu : il faut le recoller. On ne peut pas non plus retirer un lien de la file d'attente ni arrêter le téléchargement en cours.

## Existant
- `lib/ui/app_controller.dart` : file `_queue`, boucle de `add()`, message dans `error`.
- `lib/data/http_download_repository.dart` : flux `download()` sans annulation.

## À faire
- Garder le dernier lien en échec (`failedLink`) et afficher un bouton « Réessayer » à côté du message d'erreur.
- Bouton « Annuler » pendant le téléchargement : interrompt le flux, supprime le `.part`, passe au lien suivant.
- Liste des liens en attente avec possibilité d'en retirer un.

## Hors périmètre
Reprise du fichier partiel (voir 05).

## Critères d'acceptation
- Erreur réseau → « Réessayer » relance le même lien sans le recoller.
- « Annuler » pendant un téléchargement → aucun fichier dans la galerie ni dans le cache, le lien suivant démarre.
- Retirer un lien en attente → il n'est jamais téléchargé.

## Tests
Test unitaire de `AppController` avec des faux `DownloadRepository` / resolver : échec puis retry, annulation, retrait de la file.
