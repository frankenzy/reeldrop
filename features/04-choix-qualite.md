# 04 — Choix HD / SD

## Besoin
La HD est toujours prise, ce qui coûte cher en données mobiles.

## Existant
- `lib/providers/facebook_provider.dart` : `hd ?? sd`, `quality` renseigné dans `ResolvedVideoSource`.

## À faire
- Réglage global « Qualité préférée : HD / SD », stocké localement (pas de nouvelle dépendance : fichier JSON comme l'historique).
- Le provider reçoit la préférence et retombe sur l'autre qualité si la préférée manque.
- Afficher la qualité obtenue dans l'historique.

## Hors périmètre
Choix à chaque lien, conversion de résolution.

## Critères d'acceptation
- Préférence SD → fichier SD téléchargé (taille nettement inférieure).
- Préférence SD sur un Reel sans SD → HD téléchargée, sans erreur.
- Le réglage survit au redémarrage de l'app.

## Tests
Cas ajoutés dans `test/resolver_test.dart` (HD seule, SD seule, les deux, selon la préférence).
