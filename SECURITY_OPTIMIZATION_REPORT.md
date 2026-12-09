# Rapport d'Analyse — Sécurité & Optimisation
### Application Mobile My Madec (Flutter)

**Date :** 15 juillet 2026
**Périmètre :** Application mobile Flutter (`my_madec/`) uniquement — code Dart, configuration Android/iOS, réseau et build. Le backend et le frontend web ne sont pas couverts.
**Méthode :** Revue statique du code source, de la configuration des plateformes et de la chaîne de build.

---

## 1. Résumé Exécutif

L'architecture de l'application est **solide** : gestion des tokens sécurisée, aucun secret en dur, build de release durci (obfuscation, minification, R8). Le point faible **critique et unique** concerne le **transport réseau en clair (HTTP)**, qui expose l'ensemble du trafic (identifiants, tokens JWT, données client) à une interception de type *Man-in-the-Middle*.

Côté performance, l'application est bien structurée (Bloc, séparation en couches), mais souffre de deux points impactant l'expérience utilisateur et la consommation de données : **absence de cache disque des images** et **plusieurs mécanismes de polling** consommateurs de batterie/réseau alors que les notifications push (FCM) sont déjà en place.

| Domaine | Niveau global | Points bloquants |
|---|---|---|
| Sécurité — Transport | 🔴 Critique | 4 |
| Sécurité — Stockage / Secrets | 🟢 Bon | 0 |
| Optimisation — Images | 🟡 Moyen | 2 |
| Optimisation — Réseau / Batterie | 🟡 Moyen | 1 |
| Qualité du code (analyzer) | 🟢 Bon | 0 erreur, 39 infos/warnings |

---

## 2. Sécurité

### 🔴 CRITIQUE

#### S-1. Tout le trafic transite en HTTP (sans TLS)
**Fichier :** `lib/core/config/app_config.dart:7-8`
```dart
static const String _defaultServer = 'http://194.164.72.226:8000';
static const String _defaultMedia  = 'http://194.164.72.226:8034';
```
L'authentification (email + mot de passe), les tokens JWT (access + refresh) et les données sensibles (plafond de crédit, informations client) transitent **en clair**. Tout attaquant sur le même réseau (Wi-Fi public, opérateur) peut lire **et modifier** le trafic.
**Recommandation :** Migrer le serveur vers **HTTPS** avec un certificat valide. Priorité absolue — toutes les autres failles de transport en découlent.

#### S-2. iOS — App Transport Security entièrement désactivé
**Fichier :** `ios/Runner/Info.plist:57-61`
```xml
<key>NSAppTransportSecurity</key>
<dict>
    <key>NSAllowsArbitraryLoads</key><true/>
</dict>
```
Neutralise ATS globalement : le HTTP en clair est autorisé même en build de production. Risque de rejet App Store.
**Recommandation :** Supprimer cette clé une fois le serveur en HTTPS. Si une exception temporaire est nécessaire, la restreindre à un domaine précis via `NSExceptionDomains`.

#### S-3. Android — Cleartext autorisé globalement, config de sécurité non appliquée
**Fichier :** `android/app/src/main/AndroidManifest.xml`
- `android:usesCleartextTraffic="true"` autorise le HTTP pour **tous** les domaines.
- Un fichier `res/xml/network_security_config.xml` existe et restreint correctement le cleartext à l'IP de dev, **mais il n'est jamais référencé** dans le manifest (`android:networkSecurityConfig="..."` absent). Cette bonne configuration est donc **morte / inactive**.
**Recommandation :** Référencer le fichier dans la balise `<application>` et retirer `usesCleartextTraffic="true"` (ou le passer à `false`), en laissant le `network_security_config` gérer les exceptions.

#### S-4. Certificate pinning optionnel et désactivé par défaut
**Fichiers :** `lib/core/config/app_config.dart:23` · `lib/core/network/secure_http_client.dart:18`
`TLS_PIN_SHA256` vaut `''` par défaut et le pinning ne s'active qu'en HTTPS. Même après passage en HTTPS, aucune protection contre un certificat frauduleux tant que l'empreinte n'est pas fournie au build.
**Recommandation :** Fournir `--dart-define=TLS_PIN_SHA256=<empreinte>` dans le script de build de release.

### 🟡 MOYEN

#### S-5. URL de mise à jour issue du serveur, ouverte sans validation de schéma
**Fichier :** `lib/core/services/app_update_service.dart:103-107`
Les URL `playStoreUrl` / `appStoreUrl` proviennent de la réponse serveur et sont passées à `launchUrl(externalApplication)` sans vérifier que le schéma est `https`. Combiné à S-1, un attaquant MITM peut injecter une URL malveillante.
**Recommandation :** N'autoriser que les schémas `https` (et éventuellement `market:` / `itms-apps:`) avant l'appel à `launchUrl`.

### 🟢 Points conformes (à conserver)
- ✅ Tokens stockés dans `flutter_secure_storage` (EncryptedSharedPreferences Android / Keychain `first_unlock_this_device` iOS) — `lib/core/security/saved_credentials_service.dart:39`.
- ✅ Mots de passe **jamais persistés** (purge du legacy password).
- ✅ `allowBackup=false` + `fullBackupContent=false` → empêche l'extraction via `adb backup`.
- ✅ Aucun secret / clé d'API en dur ; aucun log de tokens ou mots de passe.
- ✅ Rotation du refresh token + refresh *single-flight* (pas de race condition) — `lib/core/network/refresh_token_interceptor.dart`.
- ✅ Validation des identifiants issus des push / deep links (`^\d{1,9}$`) — `lib/core/security/order_id_validator.dart`.
- ✅ Le Bearer token n'est attaché qu'au client API, pas au client média.
- ✅ Aucun WebView ; aucun contournement de validation TLS (`badCertificateCallback` limité au pinning).

---

## 3. Optimisation & Performance

### 🟡 MOYEN

#### O-1. Aucun cache disque des images produits
**Fichiers :** `lib/core/widgets/product_image_provider.dart:109` · `lib/features/home/presentation/widgets/home_slider.dart:158`
L'app utilise `Image.network` (le paquet `cached_network_image` **n'est pas** dans `pubspec.yaml`). Le cache de Flutter est uniquement en mémoire : les images produits sont **re-téléchargées à chaque lancement**, ce qui augmente la consommation de données et ralentit l'affichage sur réseau lent.
**Recommandation :** Adopter `cached_network_image` (cache disque persistant + placeholder/erreur intégrés) pour tous les visuels produits et bannières.

#### O-2. Aucun redimensionnement (downsampling) à l'affichage
**Fichier :** `lib/core/widgets/product_image_provider.dart:109`
Aucune utilisation de `cacheWidth` / `cacheHeight` / `ResizeImage`. Les images pleine résolution sont décodées en mémoire même pour des vignettes, provoquant une **surconsommation mémoire** et des à-coups (jank) au défilement des grilles.
**Recommandation :** Passer `cacheWidth`/`cacheHeight` adaptés à la taille d'affichage réelle (× devicePixelRatio).

#### O-3. Polling multiple alors que FCM est disponible
**Fichiers :** `lib/core/widgets/app_lifecycle_sync.dart:67` · `lib/features/orders/presentation/cubit/order_detail_cubit.dart:50` · `lib/features/notifications/presentation/bloc/notifications_bloc.dart:105`
Trois `Timer.periodic` (synchro données + statut commande + notifications) tournent toutes les 30 s (`AppConfig.dataSyncInterval`, `orderStatusPollInterval`). Cela sollicite batterie et réseau en continu, alors que **Firebase Messaging est déjà intégré**.
**Recommandation :** Remplacer le polling des statuts de commande / notifications par des messages push FCM ; suspendre systématiquement les timers quand l'app passe en arrière-plan.

### 🟢 Points conformes (à conserver)
- ✅ Build de release durci et optimisé : `isMinifyEnabled = true`, `isShrinkResources = true`, ProGuard (`proguard-android-optimize.txt`), `--obfuscate`, `--split-debug-info`, `--split-per-abi` (`scripts/build_release_secure.sh`).
- ✅ Utilisation de `ListView.builder` / `GridView.builder` pour les listes dynamiques.
- ✅ Gestion d'état structurée (Bloc/Cubit) et architecture en couches (data / domain / presentation).
- ✅ `gaplessPlayback: true` sur les images (évite le clignotement au rechargement).

### Qualité du code
`flutter analyze` : **0 erreur**, 39 remontées (infos de lint + quelques `unused_import` / `unused_local_variable`). Nettoyage recommandé mais sans impact fonctionnel.

---

## 4. Plan d'Action Priorisé

| # | Action | Priorité | Effort |
|---|---|---|---|
| 1 | Migrer le serveur en **HTTPS** (S-1) | 🔴 P0 | Serveur |
| 2 | Retirer `NSAllowsArbitraryLoads` iOS (S-2) | 🔴 P0 | Faible |
| 3 | Référencer `network_security_config` + retirer `usesCleartextTraffic` Android (S-3) | 🔴 P0 | Faible |
| 4 | Activer le certificate pinning au build (S-4) | 🟠 P1 | Faible |
| 5 | Valider le schéma de l'URL de mise à jour (S-5) | 🟠 P1 | Faible |
| 6 | Intégrer `cached_network_image` + downsampling (O-1, O-2) | 🟡 P2 | Moyen |
| 7 | Basculer le polling vers FCM (O-3) | 🟡 P2 | Moyen |
| 8 | Nettoyer les warnings de l'analyzer | 🟢 P3 | Faible |

> Les points 2, 3 et 5 sont des correctifs de configuration rapides et peuvent être appliqués immédiatement, indépendamment de la migration HTTPS côté serveur.
