# My Madec Mobile — Backlog MOB

| ID | Titre | Statut | Notes |
|----|-------|--------|-------|
| MOB-16 | Écran Profil — informations personnelles + paramètres | ✅ Fait | `profile_page`, `personal_info_page`, `change_password_page` |
| MOB-17 | Intégration FCM — réception notifications push | 🟡 Code prêt | `PushNotificationService` + FCM + badge — config Firebase requise (`FIREBASE_SETUP.md`) |
| MOB-18 | Écran hors ligne — détection perte connexion + message bloquant | ✅ Fait | `ConnectivityService` + `OfflineOverlay` |
| MOB-19 | Architecture i18n-ready (préparation arabe V2) | ✅ Fait | `AppStrings` + `fr.json` / `ar.json` |
| MOB-25 | Intégration API payment-methods | ✅ Fait | `PaymentRemoteDataSource` + checkout |
| MOB-26 | Écran Checkout — sélection mode paiement | ✅ Fait | `checkout_page.dart` |
| MOB-27 | Workflow commande espèces — statut En attente validation | ✅ Fait | Backend `pending` + UI thank-you / détail |
| MOB-28 | Écran détail commande — statut + historique | ✅ Fait | `OrderDetailPage` + `OrderDetailCubit` |
| MOB-29 | Polling statut commande en attente validation | ✅ Fait | Poll 30s dans `OrderDetailCubit` |
| MOB-30 | Écran Notifications — inbox, marquer lu | ✅ Fait | `notifications_page` + bloc |
| MOB-31 | Badge compteur notifications non lues bottom nav | ✅ Fait | Badge sur icône Profil |
| MOB-32 | Deep link notification push → commande | 🟡 Partiel | `PushNotificationService.handleRemoteMessage` + go_router |
| MOB-33 | Notification locale — commande validée / rejetée / prête | ✅ Fait | `LocalNotificationService` |
| MOB-34 | Gestion token FCM — enregistrement backend | ✅ Fait | `FcmTokenService` → `PATCH /users/me/fcm-token` |
| MOB-35 | Écran paiement carte — passerelle V2 | 🟡 UI only | `saved_cards_page` / `add_card_page` (sans passerelle) |
| MOB-36 | Affichage récapitulatif taxes FIXEDTAX | ✅ Fait | Checkout recap + `AppConfig.fixedTaxRate` |

## Bug corrigé — commande ne part pas au backend

**Cause :** le panier envoyait `product_code: "<id numérique>"` au lieu du vrai code produit API (ex. `AMADA001`).

**Fix :** `MockProduct.productCode` + utilisation de `product.productCode` dans `product_card_item` et `promo_card_item`.

## Prérequis test commande

1. Se connecter avec un compte **acheteur** (pas admin/gestionnaire → sinon 403).
2. Vider le panier si des articles ont été ajoutés avant le fix.
3. Ré-ajouter des produits depuis le catalogue API.
4. Valider la commande.

## Firebase (MOB-17 complet)

1. Créer projet Firebase et ajouter l'app Android/iOS.
2. Placer `google-services.json` (Android) et `GoogleService-Info.plist` (iOS).
3. Ajouter `firebase_core` + `firebase_messaging` au `pubspec.yaml`.
4. Appeler `FirebaseMessaging.instance.getToken()` puis `PushNotificationService.onTokenRefresh(token)`.
