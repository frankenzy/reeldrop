# 09 — Alerte « Facebook a changé »

## Besoin
Quand Facebook modifie son HTML, l'extraction casse et on ne le découvre qu'en voulant télécharger.

## Existant
- `FacebookProvider` lève `ResolveFailure.formatChanged` quand la structure attendue manque.

## À faire
- Test `integration`/réseau séparé (exclu de `flutter test test`) qui résout 2 ou 3 Reels publics stables.
- GitHub Action quotidienne qui le lance ; en cas d'échec, ouvre (ou commente) une issue « Extraction Facebook cassée » avec le type d'échec.
- Liste des URL de référence dans un fichier, faciles à remplacer.

## Hors périmètre
Correction automatique du parser.

## Critères d'acceptation
- Extraction OK → aucune issue.
- Parser volontairement cassé sur une branche → issue créée au run suivant.
- Un Reel de référence supprimé (`notAccessible`) est signalé différemment d'un `formatChanged`.

## Tests
Le test de sonde lui-même ; vérifier le workflow avec un déclenchement manuel (`workflow_dispatch`).
