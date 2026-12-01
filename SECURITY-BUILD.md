# Branche `security/audit-fixes` : à lire avant de compiler

Ces changements **n'ont pas été compilés ni testés** (SDK Flutter absent du poste d'audit).
Lancer `flutter analyze`, `flutter test`, un build debug et un build release avant fusion.

- L'application release exige HTTPS : ne pas la publier tant que le serveur n'a pas de certificat.
- Android bloque tout HTTP en release ; les builds debug l'autorisent.
- iOS : HTTP limité au réseau local. Pour développer contre une IP publique, utiliser HTTPS ou un tunnel.
- Un build release sans `android/key.properties` échoue.
- Pinning facultatif : `TLS_PINNED_CA_B64` (bundle PEM encodé en base64, certificat actuel et secours).
  `TLS_PIN_SHA256` n'existe plus. Les images mises en cache ne passent pas par ce client épinglé.
- La commande envoie un en-tête `Idempotency-Key` (le backend de la même branche le gère).
- Reste à faire : App Links vérifiés (`assetlinks.json`, `apple-app-site-association`) puis
  abandon du schéma `mymadec://` ; retrait des écrans de démonstration (carte bancaire, téléphone).
