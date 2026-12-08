# Feuille de route ReelDrop

Une spec par feature, livrées dans l'ordre. Ce tableau est la source de vérité du suivi : le mettre à jour à chaque démarrage et à chaque livraison.

Statuts : `à faire` · `en cours` · `en recette` · `livré` · `bloqué`

| # | Feature | Effort | Statut | Démarré | Cible | Livré | Commit |
|---|---------|--------|--------|---------|-------|-------|--------|
| 01 | [Réessayer et annuler](01-reessayer-annuler.md) | S | à faire | | | | |
| 02 | [Noms de fichiers lisibles](02-noms-fichiers-lisibles.md) | S | à faire | | | | |
| 03 | [Recherche et tri de l'historique](03-recherche-tri-historique.md) | S | à faire | | | | |
| 04 | [Choix HD / SD](04-choix-qualite.md) | S–M | à faire | | | | |
| 05 | [Reprise d'un téléchargement coupé](05-reprise-telechargement.md) | M | à faire | | | | |
| 06 | [Téléchargement en arrière-plan](06-arriere-plan-notification.md) | M | à faire | | | | |
| 07 | [Audio seul (M4A)](07-audio-seul.md) | M | à faire | | | | |
| 08 | [Mise à jour via GitHub Releases](08-mise-a-jour-github.md) | M–L | à faire | | | | |
| 09 | [Alerte « Facebook a changé »](09-sonde-facebook.md) | M | à faire | | | | |
| 10 | [Instagram Reels](10-instagram.md) | L | à faire | | | | |

Dates au format AAAA-MM-JJ. La colonne « Cible » est fixée par le développeur au démarrage ; une feature est en retard quand la date du jour dépasse la cible sans livraison.

Effort : S ≈ une demi-journée, M ≈ 1 à 2 jours, L ≈ 3 jours ou plus.

## Règles communes

- Branche de travail : `dev-fraken`, un commit par feature (format du CLAUDE.md global).
- Chaque feature ajoute ou met à jour ses tests dans `test/` ; `flutter test test` doit passer avant « livré ».
- Pas de nouvelle dépendance sans justification écrite dans la spec.
