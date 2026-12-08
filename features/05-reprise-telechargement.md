# 05 — Reprise d'un téléchargement coupé

## Besoin
Une coupure réseau supprime le `.part` : il faut tout retélécharger.

## Existant
- `lib/data/http_download_repository.dart` : supprime le `.part` dans le `catch`.
- Dépend de 01 (« Réessayer »).

## À faire
- Conserver le `.part` en cas d'erreur réseau (le supprimer seulement sur annulation ou fichier invalide).
- Au nouvel essai : en-tête `Range: bytes=<taille>-` ; si le serveur répond `206`, ajouter à la fin du fichier ; si `200`, repartir de zéro.
- Les URL Facebook expirent : re-résoudre le lien avant de reprendre.
- Nettoyer au démarrage les `.part` de plus de 24 h.

## Hors périmètre
Reprise automatique sans action de l'utilisateur.

## Critères d'acceptation
- Couper le Wi-Fi à 50 % puis « Réessayer » → la progression repart d'environ 50 %.
- Fichier final validé par `verifyMp4`.
- Serveur sans `Range` → téléchargement complet, sans erreur.

## Tests
Test avec un `HttpServer` local : réponses 206, 200 et coupure en cours de flux.
