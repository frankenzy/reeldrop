# 10 — Instagram Reels

## Besoin
Télécharger aussi les Reels Instagram publics depuis le même partage Android.

## Existant
- Interface `VideoSourceResolver` et `ResolverRegistry` (`lib/domain/video_source.dart`), inscription dans `lib/main.dart`.
- Session Facebook par WebView (`login_page.dart`) réutilisable comme modèle.

## À faire
- Spike d'une demi-journée d'abord : vérifier si un Reel public est récupérable sans connexion. Conclure par go / no-go dans cette spec.
- Si go : `InstagramProvider` (URL `instagram.com/reel/…` et `/p/…`), métadonnées titre/auteur, erreurs `ResolveException` cohérentes.
- Si connexion nécessaire : réutiliser le schéma cookies WebView, avec un écran de connexion distinct.

## Hors périmètre
Stories, carrousels photo, comptes privés.

## Critères d'acceptation
- Partager un Reel Instagram public vers ReelDrop → vidéo dans la galerie.
- Lien de compte privé → message « Vidéo non accessible ».
- Liens Facebook toujours fonctionnels.

## Tests
`supports()` sur des URL variées ; parsing sur une page HTML enregistrée en fixture.
