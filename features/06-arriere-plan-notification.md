# 06 — Téléchargement en arrière-plan avec notification

## Besoin
Si Android ferme l'application, le téléchargement s'arrête sans prévenir.

## Existant
- Téléchargement en Dart dans `HttpDownloadRepository`, pont natif `reeldrop/android` dans `MainActivity.kt`.
- Manifeste : seule la permission `INTERNET`.

## À faire
- Service Android au premier plan (`foregroundServiceType="dataSync"`) démarré pendant la file de téléchargement, arrêté à la fin.
- Notification avec titre de la vidéo et progression, mise à jour au plus une fois par seconde.
- Permissions `FOREGROUND_SERVICE`, `FOREGROUND_SERVICE_DATA_SYNC`, `POST_NOTIFICATIONS` (demandée au premier téléchargement sur Android 13+).

## Hors périmètre
Téléchargement planifié, file persistée après redémarrage du téléphone.

## Critères d'acceptation
- Lancer un téléchargement puis quitter l'app → il se termine et la vidéo est dans la galerie.
- Notification visible avec progression, disparaît à la fin.
- Notifications refusées → le téléchargement fonctionne quand même.

## Tests
Vérification manuelle sur Android 10 et 14 ; test unitaire de la limitation de fréquence des mises à jour.
