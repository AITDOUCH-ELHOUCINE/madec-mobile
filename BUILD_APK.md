# Créer l'APK Android (My Madec)

## Prérequis (une seule fois)

* Flutter 3.38.x (`flutter --version`) et JDK 17.
* Android SDK : installer **Android Studio** (le plus simple), ou seulement les *command-line tools* puis :
  ```powershell
  sdkmanager "platform-tools" "platforms;android-36" "build-tools;36.0.0" "ndk;28.2.13676358"
  flutter doctor --android-licenses     # répondre y à tout
  flutter doctor                        # Android toolchain doit être coché
  ```
* Le dossier du projet et les caches doivent se trouver sur un disque avec **au moins 8 Go libres**.
* `android/app/google-services.json` du projet Firebase de **l'app `com.mymadec.mobile`**
  (voir `FIREBASE_SETUP.md`). Ce fichier n'est pas versionné. Sans lui, le build échoue.
  Le `package_name` du fichier doit être exactement `com.mymadec.mobile`, sinon les notifications push ne marcheront pas.

## Commande rapide (PowerShell, depuis le dossier du projet)

```powershell
.\scripts\build_apk.ps1 -ApiBaseUrl "http://194.164.72.226:8000" -MediaBaseUrl "http://194.164.72.226:8034"
```

Le script lance `flutter pub get`, `flutter analyze` (les erreurs bloquent), puis construit l'APK et affiche son chemin :

```
build\app\outputs\flutter-apk\myMadec.apk
```

Copier ce fichier sur le téléphone (câble, WhatsApp, Drive…) et l'ouvrir ; autoriser « installer des applications
inconnues » si Android le demande. Si l'app MyMadec est déjà installée avec une **autre signature**, la désinstaller d'abord.

## Commande Flutter équivalente

```powershell
flutter pub get
flutter build apk --release --split-per-abi --obfuscate --split-debug-info=build\debug-info `
  --dart-define=API_BASE_URL=http://194.164.72.226:8000 `
  --dart-define=MEDIA_BASE_URL=http://194.164.72.226:8034 `
  --dart-define=ALLOW_INSECURE_HTTP=true
# APK téléphone récent (arm64) : build\app\outputs\flutter-apk\app-arm64-v8a-release.apk
```

* `API_BASE_URL` / `MEDIA_BASE_URL` : adresses du backend et des images. **Toujours les définir** : sans elles l'app vise
  le serveur par défaut du code.
* En *release*, l'app exige **HTTPS**. Tant que le serveur est en HTTP, ajouter `ALLOW_INSECURE_HTTP=true`
  (et la sécurité réseau Android doit autoriser l'IP : `android/app/src/main/res/xml/network_security_config.xml`).
  Avec HTTPS : mettre `https://...` et retirer `ALLOW_INSECURE_HTTP`.
* Pour une publication Play Store : créer `android/key.properties` (modèle `android/key.properties.example`) avec votre
  keystore, puis `flutter build appbundle --release` (+ les mêmes `--dart-define`). Sans `key.properties`, l'APK est signé
  avec la clé de debug : suffisant pour des tests, **pas** pour le store.
* Version : modifier `version:` dans `pubspec.yaml` (ex. `1.0.1+8` ; le nombre après `+` doit augmenter à chaque envoi).

## Vérifier avant d'envoyer l'APK

```powershell
flutter analyze            # aucune erreur ("error -") ; les avertissements/infos existent déjà
flutter test               # 6 tests échouaient déjà avant cette version (api_error_mapper x3, home_page, promotions_page, widget_test)
```

Puis sur le téléphone : connexion avec un compte test, catégories (images visibles), un produit, panier → commande,
historique, profil → numéro de téléphone, mot de passe.

## Problèmes fréquents

| Message | Cause / solution |
|---------|------------------|
| `No matching client found for package name` | le `package_name` de `google-services.json` ≠ `com.mymadec.mobile` |
| `Release build requires HTTPS` | ajouter `--dart-define=ALLOW_INSECURE_HTTP=true` ou utiliser une URL `https://` |
| `Failed to install the following Android SDK packages … licenses` | `flutter doctor --android-licenses` |
| `No space left on device` | libérer du disque ; Gradle + SDK demandent plusieurs Go (variable `GRADLE_USER_HOME` pour le déplacer) |
| « Pas de connexion » dans l'app | `API_BASE_URL` inaccessible depuis le téléphone (mauvaise IP, pare-feu, mobile hors du réseau) |
