# Mettre à jour l'application mobile (nouvelle version APK)

À faire **après** la mise à jour du backend (`madec-front-et-back/MISE_A_JOUR_SERVEUR_SANS_DOCKER.md`) : cette version
utilise les cartes enregistrées, la politique de mise à jour (`/mobile/app-update`) et l'erreur 400 sur un mauvais mot de
passe actuel.

Principaux changements : déconnexion corrigée, « Recommander » remet les articles au panier, détail de commande et fiche
produit, numéro de téléphone enregistré directement (plus de code SMS/WhatsApp), mot de passe oublié, recherche sans
accents, arrondis, « Se souvenir de moi », accueil plus rapide.

## 1. Récupérer le code

```powershell
cd <mobile>
git pull origin main
```

## 2. Préparer le build

1. **Version** : augmenter `version:` dans `pubspec.yaml` (`1.0.0+7` → `1.0.1+8`). Le nombre après `+` doit croître à
   chaque APK distribué.
2. **Firebase** : placer `android/app/google-services.json` du projet Firebase de l'app `com.mymadec.mobile`
   (fichier non versionné ; son `package_name` doit être exactement `com.mymadec.mobile`, sinon le build échoue et les
   notifications ne marchent pas). Voir `FIREBASE_SETUP.md`.
3. **Adresse du serveur** : en HTTP, l'adresse doit être autorisée dans
   `android/app/src/main/res/xml/network_security_config.xml` (seule `194.164.72.226` l'est aujourd'hui). Sans cela l'app
   ne peut pas se connecter. HTTPS est préférable.

## 3. Construire l'APK

```powershell
.\scripts\build_apk.ps1 -ApiBaseUrl "http://<serveur>:8000" -MediaBaseUrl "http://<serveur>:<port-media>"
```

Résultat : `build\app\outputs\flutter-apk\myMadec.apk`. Prérequis, commande Flutter équivalente et dépannage :
`BUILD_APK.md`.

## 4. Installer

Copier l'APK sur les téléphones et l'ouvrir (autoriser « installer des applications inconnues »). Si l'ancienne version a
été signée avec une autre clé, la désinstaller d'abord.

## 5. Inviter les utilisateurs à mettre à jour (optionnel)

Avec un jeton administrateur :

```
PUT /api/v1/settings/app-update
{"latest_version": "1.0.1", "min_version": "1.0.0", "force_update": false, "message_fr": "Nouvelle version disponible"}
```

`force_update: true` bloque l'ancienne version. Par défaut (`0.0.0`) aucune mise à jour n'est demandée.

## 6. Vérifier sur un téléphone

Connexion avec un compte test, catégories (images visibles), produit, panier → commande, historique, profil → numéro de
téléphone et mot de passe, moyens de paiement (ajout et suppression d'une carte), « Mot de passe oublié » (l'e-mail
ouvre l'application).
