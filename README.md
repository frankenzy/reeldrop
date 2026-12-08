# ReelDrop

Télécharge des Reels Facebook publics dans la galerie Android. Usage personnel, APK installé directement (Android 10 ou plus récent).

    flutter test test                              # tests hors ligne
    flutter build apk --release --split-per-abi    # APK par architecture

L'APK est signé avec la clé de debug de cette machine (`~/.android/debug.keystore`). Conservez ce fichier : sans lui, une mise à jour impose de désinstaller l'application.

Si Facebook change son site, le code à corriger est `lib/providers/facebook_public_provider.dart`.
