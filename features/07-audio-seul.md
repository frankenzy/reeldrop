# 07 — Audio seul (M4A)

## Besoin
Garder uniquement le son d'un Reel (musique, voix).

## Existant
- MP4 vérifié dans le cache avant `saveVideo`.
- Pas de FFmpeg ; l'APK doit rester léger.

## À faire
- Méthode native `extractAudio(path) → path` avec `MediaExtractor` + `MediaMuxer` (copie de la piste AAC, sans réencodage).
- Enregistrement dans `Music/ReelDrop` via MediaStore Audio.
- Choix « Vidéo / Audio » au moment du téléchargement ; type affiché dans l'historique.

## Hors périmètre
MP3, découpage, réglage du débit.

## Critères d'acceptation
- Reel avec son → fichier `.m4a` lisible dans un lecteur audio.
- Reel sans piste audio → message clair, rien n'est enregistré.
- Taille de l'APK augmentée de moins de 100 Ko.

## Tests
Test manuel sur 3 Reels ; test unitaire du champ « type » dans l'historique JSON (compatibilité avec l'ancien format).
