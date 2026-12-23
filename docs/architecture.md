# Vue d'ensemble de l'architecture de Carbonado

Architecture de Carbonado au niveau du système.

## Structure du dépôt

```text
root/
 ├── carbonado_gui/            # Interface graphique de bureau Flutter
 ├── carbonado_cli/            # CLI en Dart pur
 ├── packages/
 │     ├── carbonado_domain/   # Logique métier, base de données locale, moteur de synchronisation
 │     ├── carbonado_platform/ # Abstractions de plateforme et intégrations au système
 │     └── carbonado_ui/       # Widgets et navigation Flutter partagés
 ├── tool/                     # Scripts de l'espace de travail
 └── docs/                     # Documentation de contexte et documentation utilisateur
```

## Objectifs et contraintes du produit

- **Public :** d'abord les utilisateurs non techniques (pas de serveur ni de Docker, un compte WebDAV choisi dans une liste de fournisseurs). Le CLI sert les utilisateurs avancés et les agents IA.
- **Plateforme :** Flutter desktop sous Windows. Le cœur en Dart pur est réutilisable sur d'autres systèmes.
- **Installation :** droits de l'utilisateur uniquement. Les données sont dans le dossier de données de l'utilisateur.
- **Synchronisation :** manuelle uniquement, depuis le bouton de synchronisation de l'interface graphique ou une commande du CLI.
- **Langue :** l'interface graphique est en français. Le CLI passe `language: english` à `SettingsService` pour ses textes.
- **Montants :** toujours en euros, au format français (`1 234,56 €`), dans l'interface graphique et le CLI.

## Paquets

### carbonado_gui

`lib/main.dart`. La connexion, la structure de navigation et une page par module : `dashboard`, `budget`, `transactions`, `ai_chat`, `import`, `accounts`, `categories`, `sync`, `history`, `settings`.

Chaque module se trouve dans `lib/view/<module>/` :

```text
<module>_controller.dart          ChangeNotifier, créé par la vue avec Provider
<module>_view.dart                Mise en page : en-tête et contenu
widgets/<module>_header_bar.dart
widgets/<module>_content.dart
widgets/*_dialog.dart             Formulaires du module
```

- Les widgets, dialogues et traductions partagés viennent de `carbonado_ui`.
- Les pages restent actives. Chaque contrôleur se recharge quand sa page est affichée.

### carbonado_cli

`bin/carbonado_cli.dart`, compilé avec `dart compile exe`. Un REPL interactif et un mode script, avec la même base de données et les mêmes services que l'interface graphique.

### carbonado_domain

- `ai/` : catalogue et client de chat de Scaleway, et recherches en lecture seule que le modèle peut demander (`AiLookups`).
- `api/` : services pour l'interface graphique et le CLI (`AccountService`, `CategoryService`, `TransactionService`, `ReconciliationService`, `PlanService`, `BudgetService`, `HistoryService`, `ImportService`, `InvestmentService`, `AllocationService`, `InvestmentStatusService`, `DepositLimitService`, `SettingsService`, `AgentTokenService`, `VaultService`, `WebDavAccountService`, `RebuildService`, `AiModelService`, `AiSettingsService`, `AiChatService`) et le type de résultat `OpResult`.
- `auth/` : connexion avec un mot de passe ou un jeton d'agent (`LoginService`).
- `vault/` : emplacements de clés qui verrouillent la clé maître, et le chiffrement par blocs.
- `command/` : descripteurs typés de l'arborescence des commandes, liaison des arguments, contrôles d'accès et modèles de sortie. Utilisé par le CLI.
- `core/` : configuration et constantes du domaine.
- `database/` : schéma et connexion SQLite (`AppDatabase`).
- `dto/` : résultats typés des services (`BudgetMonth`, `MonthSummary`, `ReconciliationResult`, `SyncReport`, `HistoryLine`, `ImportProfile`, `ImportPreview`, `StagedTransaction`, `YearOverview`, `NetWorth`). Les résultats des placements sont dans `dto/investment/`.
- `entities/` : entités du domaine synchronisées.
- `repository/` : dépôts SQLite, l'écrivain de blocs et le point d'entrée `LocalStore`.
- `strings/` : textes affichés à l'utilisateur en anglais et en français, aussi utilisés par les descriptions de l'historique.
- `sync/` : horloge de l'appareil (`SyncClock`), client WebDAV, moteur de synchronisation manuelle (`SyncService`).
- `util/` : lecture des dates et des montants, lecture CSV, génération d'identifiants.

### carbonado_platform

- `ApplicationPaths` : dossier de données sous `%APPDATA%`.
- `SystemUserName` : nom complet de l'utilisateur Windows, ou son identifiant de connexion s'il n'en a pas. Nom par défaut au premier lancement.
- `LogService`, `PlatformNotifier`.
- `AppVersion` : le seul endroit où la version est écrite. L'interface graphique, le CLI et les builds la lisent.

### carbonado_ui

Code Flutter partagé, pour qu'une autre application (comme Android) puisse le réutiliser :
- `lib/view/common/` : widgets, dialogues, champs de formulaire, libellés et `ViewSettings` partagés par les pages.
- `lib/widgets/` : barre de panneau, liste déroulante, boutons, bouton bascule, messages snack.
- `lib/l10n/` : traductions en anglais et en français (`AppLocalizations`). Après la modification d'un fichier `.arb`, exécutez `flutter gen-l10n` dans `packages/carbonado_ui`.
- Couleurs d'état et navigation (`PageNavController`, `PageNavigator`).

## Règles de dépendance

```text
carbonado_gui    -> carbonado_ui, carbonado_domain, carbonado_platform
carbonado_cli    -> carbonado_domain, carbonado_platform
carbonado_ui     -> carbonado_domain
carbonado_domain -> carbonado_platform
```

- `carbonado_domain` et `carbonado_platform` restent en Dart pur.
- `carbonado_cli` ne dépend jamais de Flutter ni de `carbonado_ui`.

## Base de données locale (`app.db`)

- Chemin : `%APPDATA%\carbonado\carbonado\app.db` pour les builds release, `%APPDATA%\carbonado\carbonado-dev\app.db` pour les builds debug.
- Chiffrée avec la clé maître (SQLite3 Multiple Ciphers, ChaCha20-Poly1305), sélectionné par le define utilisateur `hooks` dans le `pubspec.yaml` racine.
- `LoginService` ouvre `LocalStore` après le déverrouillage et le ferme à la déconnexion. Pendant ce temps, il garde un verrou exclusif sur `app.db.lock`. Une deuxième connexion de l'interface graphique ou du CLI est refusée avec `VaultStrings.databaseInUse`.
- Données de démonstration : `dart run tool/seed_dev_data.dart <folder>` depuis `carbonado_cli` (le dossier doit contenir `keys/`), ou `./tool/run-gui.ps1 --seed` pour `carbonado-dev` (pas avec `--release`).
- **Tables du domaine :** `accounts`, `import_profiles` (id = id du compte), `categories`, `category_periods` (id = `<category_id>:<YYYY-MM>`, pour que deux appareils qui planifient le même mois écrivent la même ligne), `transactions`, `investments` (un placement d'un compte), `investment_amounts` (id = `<investment_id>:<YYYY-MM>`, montant total d'un placement pour un mois), `budget_settings` (une ligne par paramètre partagé, id = clé ; `allocation_target` est la cible de répartition ; ancienne devise, plus utilisée).
  - Les montants sont des centimes entiers. Les dates sont des millisecondes à minuit UTC. Les services prennent des dates `YYYY-MM-DD` et des mois `YYYY-MM`.
  - `accounts.reconciled_through` est la date du dernier relevé rapproché.
  - `accounts.account_type`, `institution`, `owner`, `opening_date` et `prior_deposits_cents` décrivent un compte de placement.
  - `deleted` (`0`/`1`) est un marqueur de suppression logique.
  - `transactions.import_fingerprint` est le SHA-256 de la ligne CSV source. Il est synchronisé, donc un fichier importé sur deux appareils est détecté.
- **`blocks` :** une ligne par bloc de chaque appareil : hash, ID de l'appareil, index, hash parent, horodatage, auteur (`user`/`agent`), indicateur d'envoi pour les blocs propres, et `content`. Les blocs sont l'historique et les données de synchronisation, conservés pour toujours.
- **Tables locales :** `local_meta` (ID de l'appareil, déconnexion automatique) et `staged_transactions` (lignes importées jusqu'à leur enregistrement, leur liaison ou leur rejet ; les lignes rejetées sont supprimées et ne sont jamais dans un bloc).
- **Version du schéma :** `PRAGMA user_version`, actuellement 3. `AppDatabase` exécute les migrations manquantes dans l'ordre et refuse une version plus élevée sans toucher au fichier.
- **Ajustements des placements :** `InvestmentAdjustments` écrit une transaction par mois saisi, pour que le solde du compte soit égal au total des placements. Elle est recalculée après une modification des montants, des transactions ou du solde initial, et après une synchronisation complète. Un ajustement rapproché ne change pas.
- **Écritures :** chaque transaction SQLite qui modifie les tables du domaine ajoute un bloc dans la même transaction. Son horodatage vient de `SyncClock`, toujours postérieur à tout horodatage vu par l'appareil.
- **Auteur :** `LocalStore` prend un `ChangeSource` qui signe chaque bloc. L'interface graphique utilise `user`. Le CLI utilise `agent` avec un jeton d'agent, sinon `user`.
- **Démarrage :** `LocalStore` ouvre `app.db`, charge l'ID de l'appareil, crée les dépôts et crée la System Envelope si elle manque.
- **Pas de clés étrangères :** la synchronisation livre les lignes dans n'importe quel ordre. Les services vérifient les références lors des écritures locales et refusent de supprimer les comptes ou catégories utilisés.

## Emplacements de clés (`keys/`)

Un emplacement chiffre la clé maître avec un secret : mot de passe, code de récupération ou jeton d'agent.

### Fichiers

- Un fichier `keys/<slot id>.json` par emplacement, en local à côté de `app.db` et à la racine WebDAV. `<slot id>` : 32 caractères hexadécimaux aléatoires, identique sur tous les appareils.
- Contenu : la clé maître de 32 octets, chiffrée en XChaCha20-Poly1305 avec une clé dérivée du secret. Un mauvais secret échoue à la vérification du tag.
  - **Mot de passe :** Argon2id (64 Mio, 3 itérations). Contient aussi le nom de la personne.
  - **Récupération :** HKDF-SHA-256, code de 24 caractères.
  - **Agent :** HKDF-SHA-256, un par jeton. Format du jeton : `cbd_<slot id>.<secret>`.
- Signature HMAC-SHA-256 (clé dérivée de la clé maître). Un fichier mal signé, ou dont le nom ne correspond pas à son ID, est ignoré. `keyId` distingue les clés maîtres.
- La synchronisation échange les fichiers : le `updatedMs` le plus récent l'emporte. Une suppression écrit un fichier signé sans emplacement.

### Opérations

- **Premier lancement :** crée les emplacements et affiche le code de récupération une fois. Si `app.db` existe sans mot de passe, demande le code de récupération ou une jonction.
- **Déverrouillage :** le mot de passe ouvre l'emplacement de mot de passe le plus récent, pour qu'un ancien fichier revenu par la synchronisation ne fonctionne pas. La clé maître reste en mémoire jusqu'à la déconnexion.
- **Récupération :** remplace les emplacements de mot de passe et de récupération de la clé.
- **Nouveau code de récupération :** demande le mot de passe et remplace les autres emplacements de récupération.
- **Changement de mot de passe :** remplace l'emplacement de mot de passe sous le même ID. Rien n'est rechiffré.
- **Jonction (`LoginService.join`) :** ouvre un emplacement du serveur avec un mot de passe ou un jeton, puis chiffre ou rechiffre `app.db` avec cette clé.
- **Autres appareils :** un nouveau mot de passe, un nouveau jeton ou une révocation ne les atteint qu'à leur prochaine synchronisation. Jusque-là, ils acceptent l'ancien mot de passe et le jeton révoqué.
- Une copie d'un fichier d'emplacement avec son secret donne toujours la clé maître.

## Compte WebDAV

- Adresse du serveur, utilisateur et mot de passe d'application, enregistrés dans `webdav_account.json` à côté de `app.db`, chiffrés avec `VaultKeys.accountKey`. Jamais dans `app.db`, `keys/` ni sur le serveur. Lu et enregistré seulement quand la base est déverrouillée ; la jonction l'enregistre après sa réussite.
- Préréglages : Nextcloud, Koofr, kDrive, pCloud, Synology (`WebDavPreset`).
- Un certificat de serveur non approuvé est affiché par son empreinte SHA-256. Une fois confirmé, le compte garde l'empreinte et n'approuve que ce certificat.
- La configuration vérifie qu'un deuxième `PUT` avec `If-None-Match: *` est refusé. Les serveurs qui l'acceptent (comme Koofr) sont gardés avec un avertissement, et la synchronisation lit chaque chemin de bloc avant de l'envoyer.

## Structure WebDAV

```text
<webdav root>/
 ├── heads/<device id>.<index>.<hash>
 ├── blocks/<device id>/<index / 1000>/<index>.blk
 ├── blocks/<device id>/<index / 1000>.pack
 └── keys/<slot id>.json
```

- Chaque appareil écrit seulement ses propres fichiers sur le serveur : ses blocs, dans `blocks/<device id>/`, et sa tête, dans `heads/`. Les blocs d'un appareil forment sa chaîne : chacun pointe vers le précédent par son hash parent.
- Exception : **Réparer le stockage**. Chaque appareil garde une copie des blocs de tous les appareils. La réparation renvoie au serveur ceux qui y manquent, y compris les blocs des autres appareils, et met à jour leur tête.
- **Tête :** fichier vide nommé avec l'ID de l'appareil, le dernier index et le dernier hash. Un seul listage de `heads/` donne tous les appareils. Avec deux têtes, l'index le plus élevé l'emporte et la plus ancienne est supprimée à la prochaine synchronisation.
- **Fichier de bloc :** contenu compressé en gzip, puis chiffré avec XChaCha20-Poly1305 (clé de synchronisation dérivée de la clé maître). 1000 blocs par dossier : le bloc 1234 de `pc` est `blocks/pc/1/1234.blk`.
- **Fichier pack :** un dossier complet en JSON (format, ID de l'appareil, dossier, contenus dans l'ordre des index), compressé et chiffré comme un bloc. Le dossier 1 de `pc` est `blocks/pc/1.pack`.

## Blocs et fusion

- Un bloc par transaction SQLite qui modifie les tables du domaine. Contenu : format, ID de l'appareil, index, hash parent, horodatage, auteur et modifications (table, ID de ligne, colonne, valeur).
- Le contenu est écrit une seule fois sous une forme fixe (ordre des champs, format des nombres, encodage), stocké tel quel et jamais modifié. L'envoi et la réparation chiffrent le contenu stocké.
- **Hash :** SHA-256 du contenu entier, jamais d'une partie. **Hash parent :** hash du bloc précédent de l'appareil ; le premier bloc n'en a pas.
- **Fusion :** l'heure d'un champ est l'horodatage du bloc le plus récent qui l'a modifié. La valeur la plus récente l'emporte ; en cas d'égalité, l'ID de l'appareil départage. L'ordre de fusion n'a pas d'importance, et fusionner à nouveau un bloc connu ne change rien. La fusion et l'historique lisent les modifications dans `blocks.content` avec les fonctions JSON de SQLite.

## Déroulement de la synchronisation (`SyncService.run`)

1. **Clés :** échanger `keys/`. Refuser un serveur dont les clés ouvrent d'autres données.
2. **Têtes :** lister `heads/` pour connaître le dernier bloc de chaque appareil.
3. **Réception :** télécharger les blocs manquants des autres appareils, vérifier leurs hash, puis les appliquer dans l'ordre. Si aucun bloc ne manque, recalculer ensuite les ajustements des placements.
4. **Envoi :** envoyer les blocs propres en attente, puis la nouvelle tête. Une tête n'est jamais écrite avant ses blocs.
5. **Pack :** regrouper chaque dossier de 1000 blocs complet en un seul fichier, puis supprimer le dossier.

Cas particuliers :

- **Sauvegarde restaurée :** l'appareil restaure une ancienne copie de `app.db`, qui s'arrête au bloc 100 alors que le serveur en a déjà 120 de cet appareil. Les blocs 101 à 120 sont téléchargés avant tout envoi, avec un avertissement.
- **Fork :** deux copies de la même base (dossier copié au lieu de rejoindre) écrivent chacune un bloc 101. Le serveur refuse le second. Cette copie passe ses blocs non envoyés à un nouvel ID d'appareil et relance la synchronisation. Les deux modifications sont gardées.

Compteurs : **modifications en attente** (pas encore envoyées), **modifications reçues** (lors de la dernière synchronisation) et **appareils avec des modifications** (à recevoir).

## Erreurs de synchronisation

- Bloc ou pack manquant ou endommagé : cet appareil est ignoré avec un avertissement et réessayé à la prochaine synchronisation.
- Format plus récent, table ou colonne inconnue, ou nom de tête inconnu : cet appareil est ignoré, ses blocs ne sont pas enregistrés, et l'avertissement de mise à jour s'affiche.
- Erreur réseau ou délai dépassé : la synchronisation s'arrête. Les blocs déjà appliqués restent.

## Réparation et reconstruction

- **Vérification des blocs propres :** chaque synchronisation liste le dossier propre actuel et renvoie les blocs manquants depuis `blocks`.
- **Réparer le stockage :** envoie chaque bloc de `blocks` absent du serveur, de n'importe quel appareil (les blocs en pack comptent comme présents), rechiffré avec le même hash. Écrit une tête quand le serveur n'en a pas ou en a une plus basse. Une réparation depuis un appareil complet remplit un nouveau serveur.
- **Vérification complète :** télécharge et vérifie chaque bloc. Renvoie les blocs endommagés que cet appareil possède, et réécrit un pack endommagé quand il a le dossier entier.
- **Reconstruire la base de données locale :** reconstruit les tables du domaine à partir du contenu des blocs, affiche les différences et remplace les tables après confirmation.
- **Base de données locale perdue :** rejoindre à nouveau avec un mot de passe ou un jeton d'agent.
