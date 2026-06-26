# Firebase — notifications push (FCM)

Pour recevoir des **notifications systeme** sur le telephone (barre de notifications + badge icone), meme quand l'app est fermee :

## 1. Creer un projet Firebase

1. [Console Firebase](https://console.firebase.google.com/) → **Ajouter une app**
2. **Android** : package `com.example.my_madec`
3. Telecharger `google-services.json` → remplacer `android/app/google-services.json` (le fichier actuel est un **placeholder**)
4. **iOS** : bundle ID de l'app → telecharger `GoogleService-Info.plist` → `ios/Runner/GoogleService-Info.plist`
5. iOS : activer **Push Notifications** + **Background Modes → Remote notifications** dans Xcode

## 2. Backend (serveur API)

Configurer Firebase Admin sur le serveur :

```env
FIREBASE_CREDENTIALS_PATH=firebase-credentials.json
# ou
FIREBASE_CREDENTIALS_JSON={"type":"service_account",...}
```

Cle **Service account** : Firebase → Parametres projet → Comptes de service → Generer une cle privee.

Redemarrer l'API apres configuration.

## 3. Tester

1. Installer l'APK avec le vrai `google-services.json`
2. Lancer l'app, se connecter → autoriser les notifications
3. Verifier dans les logs : `FCM token synced`
4. Valider une commande cote admin → notification systeme + son + vibration + badge

## Comportement implemente

| Situation | Resultat |
|-----------|----------|
| App fermee | Notification systeme via FCM (si Firebase configure) |
| App en arriere-plan | Notification systeme FCM + badge |
| App ouverte (foreground) | Notification locale systeme + badge |
| Nouvelle notif detectee (polling) | Notification systeme si l'app tourne |
| Marquer comme lu | Badge diminue |
| Tout marquer lu | Badge = 0 |

## Permissions Android

- `POST_NOTIFICATIONS` (Android 13+)
- `VIBRATE`
- Canal `my_madec_orders` : priorite haute, son, vibration

## Sans Firebase configure

- Les notifications **in-app** (liste) fonctionnent via l'API
- Le **polling** affiche une notification systeme si l'app est ouverte/en arriere-plan
- Les push **a distance** (app fermee) necessitent Firebase mobile + backend
