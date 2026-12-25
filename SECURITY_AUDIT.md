# Audit de sécurité : application mobile MyMadec

Date : 25/12/2026. Version : 1.0.0+9.

Revue interne du code de l'application (Flutter, Android, iOS). Ce n'est pas un
audit externe ni un test d'intrusion, et le serveur n'est pas couvert.

## Corrigé

| Sujet | Correction |
|---|---|
| Trafic réseau | HTTPS uniquement (Android et iOS), plus aucune exception HTTP |
| Déconnexion | L'état utilisateur est entièrement réinitialisé |
| Téléphone partagé | Panier, cartes, commandes, notifications, recherches effacés à la déconnexion |
| Notifications push | Jeton retiré du serveur avant la fermeture de la session |
| Journaux | Désactivés en release (Dart et `Log.v` / `Log.d` Android) |
| Saisie de carte | Suggestions et apprentissage du clavier désactivés |
| Suppression de carte | La carte reste affichée si le serveur refuse la suppression |
| Épinglage TLS (inactif) | Vérifie désormais aussi les certificats valides |
| iOS | Manifeste de confidentialité ajouté, mode d'arrière-plan inutile retiré |

## Vérifié

- Aucun mot de passe ni clé privée repéré dans les fichiers suivis par Git.
- Jetons de session dans le stockage sécurisé (Keystore / Keychain).
- Sauvegarde Android désactivée (`allowBackup="false"`).
- Mot de passe jamais enregistré par l'application.
- Identifiants de commande venant des notifications validés avant navigation.
- Liens de mise à jour limités à `https`, `market` et `itms-apps`.

## Reste à faire avant publication

| Priorité | Sujet |
|---|---|
| Haute | Signer avec une clé de publication (les APK actuels utilisent la clé de debug) |
| Haute | Formulaire de carte : retirer les champs que l'application n'utilise pas |
| Haute | Auditer le serveur : contrôle d'accès, limitation des tentatives, durée des sessions |
| Moyenne | Publier la politique de confidentialité et remplir les formulaires des stores |
| Moyenne | iOS : configurer Firebase et les notifications, puis compiler et tester |
| Basse | Décider si les captures d'écran doivent être bloquées |

## Non testé

- Les derniers correctifs de déconnexion et de carte n'ont pas été essayés sur téléphone
  (couverture par tests automatiques pour la déconnexion uniquement).
- Aucune compilation iOS.
- `flutter analyze` : aucune erreur. `flutter test` : 15 réussis, 6 en échec
  (`api_error_mapper`, `widget_test`, `promotions_page_test`, `home_page_test`),
  déjà en échec avant ces changements.
