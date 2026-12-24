# Carbonado

Un outil de budget personnel pour planifier chaque mois et le comparer avec vos dépenses réelles.

## Qu'est-ce que Carbonado

Carbonado repose sur la méthode des enveloppes.

Contrairement au budget base zéro, Carbonado ne vous demande pas d'affecter chaque centime de vos revenus avant le début du mois. Vous prévoyez un montant pour chaque catégorie et le comparez avec ce que vous dépensez réellement. Le solde de fin de mois, positif ou négatif, est reporté sur le mois suivant.

Les catégories n'ont pas leur propre solde. Chaque mois fonctionne comme une seule enveloppe : seul le solde total du mois est reporté, et chaque catégorie repart de zéro le mois suivant.

## Fonctionnalités

- Vues mensuelle et annuelle des montants prévus et réels.
- Import CSV avec des paramètres enregistrés par compte.
- Rapprochement des comptes avec le solde d'un relevé bancaire.
- Un historique de chaque modification des comptes, catégories, prévisions, transactions et paramètres.
- Une base de données locale chiffrée, déverrouillée par un mot de passe. Un code de récupération permet de réinitialiser un mot de passe perdu.
- Synchronisation facultative entre appareils via un serveur WebDAV : votre propre NAS ou un fournisseur en ligne. Les données sont chiffrées, le serveur ne peut pas les lire.
- Une interface graphique de bureau et une interface en ligne de commande qui partagent les mêmes données.
- Un chat IA facultatif, avec votre propre clé Scaleway, pour poser des questions sur votre budget. Il ne peut rien modifier.
- Des jetons d'agent pour les agents IA et les scripts, dont les modifications sont signalées dans l'historique.
- Fonctionne sous Windows, installé à partir d'un paquet MSIX, et sous Linux, à partir d'un paquet deb.

## Fonctionnement

1. **Ajoutez vos comptes.** Chaque compte, par exemple un compte bancaire, des espèces ou une carte de crédit, a un solde initial. Les comptes courants comptent dans votre budget. Les placements sont suivis mais n'affectent pas le budget. Un virement vers ou depuis un placement peut avoir une catégorie, et compte alors dans le budget.
2. **Définissez un jour de clôture si besoin.** Tout compte peut avoir un jour de clôture. Les transactions datées après le jour de clôture comptent pour le mois suivant. Utilisez-le pour les cartes de crédit.
3. **Créez des catégories.** Chaque catégorie est de l'un des quatre types : revenu, dette (comme les remboursements de prêt), dépense ou épargne.
4. **Planifiez chaque mois.** Définissez un montant prévu pour chaque catégorie. Les prévisions sont seulement des objectifs et ne déplacent pas d'argent.
5. **Enregistrez les transactions.** Saisissez-les à la main ou importez un fichier CSV de votre banque. Les paramètres d'import sont enregistrés par compte. Les transactions sans catégorie, comme les virements entre comptes courants, ne modifient pas le budget.
6. **Comparez prévu et réel.** Pour chaque catégorie, Carbonado affiche le montant prévu, le montant réel et ce qui reste. Une vue annuelle présente les mêmes chiffres mois par mois.
7. **Reportez le reste.** Le reste est ce qui demeure du mois après les revenus et les dépenses réels :

   ```text
   Reste = report + soldes initiaux + revenus − dettes − dépenses − épargne + ajustements
   ```

   - **Report :** le reste du mois précédent.
   - **Soldes initiaux :** les soldes initiaux des comptes courants ouverts ce mois-ci.
   - **Ajustements :** les corrections que vous choisissez d'ajouter lorsqu'un compte courant ne correspond pas au relevé bancaire lors du rapprochement.

   Le reste devient le report du mois suivant. Un reste négatif est reporté comme un solde négatif.

## Plusieurs appareils

Vous pouvez utiliser le même budget sur plusieurs appareils. Les appareils se synchronisent via un dossier WebDAV accessible à tous, par exemple sur Nextcloud ou un NAS.

- Chaque appareil garde une copie locale complète et fonctionne hors ligne.
- La synchronisation est manuelle. Appuyez sur **Synchroniser maintenant** pour envoyer et recevoir les modifications.
- Les données sur le serveur sont chiffrées. Le serveur ne peut pas lire votre budget.
- Les modifications sont fusionnées champ par champ. Lorsque deux appareils modifient le même champ, la modification la plus récente l'emporte. Gardez l'horloge des appareils à l'heure.

### Ajouter un nouvel appareil

Sur le nouvel appareil, choisissez **Rejoindre mes données existantes** à la connexion. Saisissez le compte WebDAV et le mot de passe que vous utilisez sur votre autre appareil.

Un appareil peut déjà avoir ses propres données, protégées par un autre mot de passe. Dans ce cas, **Synchroniser maintenant** propose **Rejoindre ces données**. Saisissez le mot de passe de votre autre appareil :

- L'appareil garde ses données et les envoie au serveur à la prochaine synchronisation.
- Il utilise ensuite le mot de passe de votre autre appareil.
- Son ancien mot de passe, son code de récupération et ses jetons d'agent ne fonctionnent plus.

## Interface en ligne de commande

`carbonado-cli` permet de travailler sur le même budget depuis un terminal. Il utilise les mêmes données et les mêmes règles que l'interface graphique. Consultez le [guide utilisateur du CLI](docs/carbonado_cli_user_guide.md).

- **Shell interactif :** les commandes sont organisées comme des dossiers. Parcourez-les avec `cd` et `ls`, ou exécutez un chemin complet comme `/budget/summary 2026-12`.
- **Mode script :** exécutez les commandes d'un fichier avec `--script <file>`, ou envoyez des commandes par l'entrée standard.
- **Rejoindre à la première connexion :** `--join <address> --join-user <user>` configure un nouvel appareil depuis WebDAV. Il demande le mot de passe d'application WebDAV et votre mot de passe. Avec un jeton d'agent, le jeton remplace le mot de passe. Ajoutez `--join-certificate <fingerprint>` pour faire confiance à un certificat de serveur par son empreinte SHA-256.
- **Dossier de données :** `--data-dir <folder>` utilise une base de données dans un autre dossier.

## Chat IA

Posez des questions sur votre budget, par exemple « Combien ai-je dépensé en courses ce mois-ci ? ». Le chat est facultatif et utilise les modèles de [Scaleway](https://www.scaleway.com) avec votre propre clé API.

1. Créez une clé API dans la console Scaleway, avec accès aux Generative APIs.
2. Dans **Paramètres**, enregistrez la clé secrète et choisissez un modèle.
3. Posez vos questions dans **Chat IA**, ou avec `ai/ask` dans le CLI.

- **Lecture seule :** le modèle ne peut pas modifier votre budget.
- **Données envoyées à Scaleway :** vos questions, la conversation en cours et les données utiles à la réponse. Ce sont les noms et soldes des comptes, les catégories, les montants prévus et réels, le patrimoine, et les opérations avec leur date, leur mois budgétaire, leur montant et leur bénéficiaire.
- **Données non envoyées :** vos notes, l'historique des modifications, les imports en attente et votre mot de passe.
- **Conversation :** elle n'est pas enregistrée. Elle disparaît avec une nouvelle conversation, à la déconnexion ou à la fermeture de l'application.
- **Clé API :** elle est enregistrée dans la base chiffrée de l'appareil et n'est pas synchronisée.
- **Coût :** Scaleway facture chaque question sur votre clé. Les limites dans **Paramètres** réduisent le coût d'une question.

Sans clé API, aucune donnée du budget n'est envoyée à Scaleway.

## Agents IA

Les agents IA et les scripts peuvent travailler sur votre budget via le CLI.

- Créez un jeton d'agent dans l'interface graphique ou dans le CLI. Le jeton n'est affiché qu'une fois.
- L'agent transmet le jeton avec `--token-file <file>` ou la variable d'environnement `CARBONADO_TOKEN`. Aucun mot de passe n'est nécessaire.
- Les modifications faites avec un jeton sont enregistrées comme modifications d'agent dans l'historique, pour que vous puissiez voir ce qu'un agent a fait.
- Les sessions d'agent ne peuvent pas changer le mot de passe, créer un code de récupération, gérer les jetons, poser des questions au chat IA ni modifier sa clé, son modèle ou ses limites.
- Vous pouvez révoquer un jeton à tout moment.
- Les jetons atteignent vos autres appareils par la synchronisation. Synchronisez les deux appareils avant d'utiliser un nouveau jeton sur un autre appareil, et après en avoir révoqué un.

---

## Installation

### Paquet MSIX

`tool/build-msix.ps1` génère `dist\carbonado-<version>.msix` avec l'interface graphique et le CLI. La version provient de `AppVersion.current` dans `packages/carbonado_platform/lib/config/app_version.dart`.

1. Exécutez `./tool/new-msix-certificate.ps1 <folder>` une fois, en tant qu'administrateur. Il crée `carbonado-msix.pfx` et l'approuve sur ce PC. Gardez le `.pfx` en dehors du dépôt et signez chaque version avec lui.
2. Exécutez `./tool/build-msix.ps1 <folder>\carbonado-msix.pfx`. Le mot de passe du certificat provient de `MSIX_CERT_PASSWORD`, ou d'une invite.
3. Ouvrez le `.msix` pour installer ou mettre à jour Carbonado.
4. Exécutez `carbonado-cli` dans un terminal pour utiliser le CLI.

L'application installée garde ses données dans `%LOCALAPPDATA%\Packages\org.carbonadobudget.carbonado_<id>\LocalCache\Roaming\carbonado\carbonado`. Les mises à jour les conservent. La désinstallation les supprime.

`tool/generate-icons.py` génère l'icône de l'application Windows, le logo MSIX et le logo de connexion à partir de `assets/logo/carbonado.svg`.

### Paquet deb

`tool/build-deb.sh` génère `dist/carbonado_<version>_amd64.deb` avec l'interface graphique et le CLI. Il nécessite Ubuntu 22.04, Debian 12 ou une version plus récente.

1. Exécutez `./tool/build-deb.sh`. Les prérequis sont ceux de l'[exécution depuis les sources](#exécuter-depuis-les-sources).
2. Exécutez `sudo apt install ./dist/carbonado_<version>_amd64.deb` pour installer ou mettre à jour Carbonado.
3. Lancez **Carbonado** depuis le menu des applications, ou `carbonado-cli` dans un terminal.

L'application installée garde ses données dans `~/.local/share/carbonado/carbonado`. La désinstallation les conserve.

Chaque release GitHub contient le deb et sa somme de contrôle. Téléchargez les deux fichiers dans le même dossier, puis vérifiez le deb :

```bash
sha256sum -c carbonado_<version>_amd64.deb.sha256
```

### Dépôt APT

Chaque release Gitea publie aussi le deb dans le registre de paquets Debian du serveur, qui le signe. Le secret `PACKAGES_TOKEN` du dépôt contient un jeton d'accès Gitea avec la permission d'écriture sur les paquets.

Sur chaque PC, ajoutez la clé et le dépôt une seule fois. Remplacez `<gitea>` par l'adresse du serveur et `<owner>` par le propriétaire du dépôt :

```bash
sudo curl -fsS <gitea>/api/packages/<owner>/debian/repository.key -o /etc/apt/keyrings/carbonado.asc
echo "deb [arch=amd64 signed-by=/etc/apt/keyrings/carbonado.asc] <gitea>/api/packages/<owner>/debian stable main" | sudo tee /etc/apt/sources.list.d/carbonado.list
sudo apt update
sudo apt install carbonado
```

Ensuite, `sudo apt upgrade` met à jour Carbonado.

### Exécuter depuis les sources

Prérequis sous Windows : Flutter et Visual Studio avec la charge de travail **Desktop development with C++**.

Prérequis sous Linux : Flutter et les paquets de compilation. Sous Ubuntu ou Debian :

```bash
sudo apt install clang cmake ninja-build pkg-config libgtk-3-dev
```

Sous Windows :

- `./tool/run-gui.ps1` lance l'interface graphique. `--seed` ajoute d'abord des données de démonstration à la base de développement.
- `./tool/run-cli.ps1` lance le CLI.
- `flutter build windows --release` dans `carbonado_gui/` génère `carbonado_gui\build\windows\x64\runner\Release\carbonado.exe`.

Sous Linux :

- `./tool/run-gui.sh` lance l'interface graphique, avec les mêmes options.
- `./tool/run-cli.sh` lance le CLI.
- `flutter build linux --release` dans `carbonado_gui/` génère `carbonado_gui/build/linux/x64/release/bundle/carbonado`.

Les exécutions depuis les sources gardent leurs données dans `%APPDATA%\carbonado\carbonado-dev`. Les versions release hors MSIX utilisent `%APPDATA%\carbonado\carbonado`. Sous Linux, `$XDG_DATA_HOME` remplace `%APPDATA%`, avec `~/.local/share` par défaut.

---

## Architecture

### Structure du dépôt

```text
carbonado/
 ├── carbonado_gui/                 # Application graphique Flutter
 ├── carbonado_cli/                 # Application CLI en Dart pur
 │
 ├── packages/
 │     ├── carbonado_domain/        # Logique métier en Dart pur (cœur)
 │     ├── carbonado_platform/      # Interfaces et services d'abstraction de la plateforme
 │     └── carbonado_ui/            # Composants d'interface et navigation Flutter partagés
 │
 ├── assets/logo/                   # Source SVG du logo
 ├── docs/                          # Documentation utilisateur et développeur
 ├── packaging/linux/               # Entrée de menu Linux
 └── tool/                          # Scripts d'outillage de l'espace de travail
```

### Description des projets

#### carbonado_gui

Une application de bureau Flutter (`lib/main.dart`). Fournit l'écran de connexion, la structure de navigation et les pages du budget.

Dépend de `carbonado_domain`, `carbonado_platform` et `carbonado_ui`.

#### carbonado_cli

Une application en ligne de commande en Dart pur. Consultez [Interface en ligne de commande](#interface-en-ligne-de-commande).

Dépend de `carbonado_domain` et `carbonado_platform`.

#### carbonado_domain

Logique métier indépendante du framework : connexion et emplacements de clés, services, définitions de l'arborescence des commandes, base de données locale chiffrée, dépôts, synchronisation et modèles du domaine.

Dépend de `carbonado_platform`. Ce paquet n'introduit aucune dépendance à Flutter ni à l'interface.

#### carbonado_platform

Interfaces et implémentations des services de plateforme :
- `ApplicationPaths`
- `AppVersion`
- `SystemUserName`
- `PlatformNotifier`
- `LogService`

Utilisé par `carbonado_domain`, `carbonado_gui` et `carbonado_cli`.

#### carbonado_ui

Code Flutter partagé : les widgets, dialogues et champs de formulaire des pages, les traductions, les couleurs d'état et la navigation (`PageNavController`, `PageNavigator`). Une autre application, comme une version Android, peut le réutiliser.

Dépend de `carbonado_domain`. Utilisé par `carbonado_gui`.

### Objectifs d'architecture

- La logique métier reste en Dart pur (`carbonado_domain`) pour pouvoir être testée sans Flutter.
- Les services propres à la plateforme sont isolés dans `carbonado_platform`.
- Les widgets et la navigation Flutter partagés se trouvent dans `carbonado_ui`.
- L'interface graphique et le CLI partagent les mêmes couches domaine et plateforme, et peuvent être développés et testés indépendamment.

---

## Problèmes et contributions

Signalez les bugs et les idées dans les [GitHub Issues](https://github.com/rodrigoth/carbonado/issues).

Le projet n'accepte pas de pull requests ni d'autres contributions.

---

## Avertissement

Carbonado est un outil de suivi budgétaire personnel. Il ne fournit pas de conseils financiers, comptables ou fiscaux.

- Les montants affichés peuvent contenir des erreurs. Vérifiez vos soldes et vos transactions avec les relevés officiels de votre banque.
- Les réponses du chat IA peuvent être fausses. Vérifiez-les dans l'application.
- Vous êtes responsable de vos données, de vos sauvegardes et des décisions que vous prenez à partir de l'application.
- Vous êtes responsable des modifications faites par les agents IA et les scripts auxquels vous donnez un jeton.
- **Si vous perdez à la fois votre mot de passe et votre code de récupération, vos données ne peuvent pas être récupérées.** Personne, y compris les auteurs, ne peut les déchiffrer ni réinitialiser l'accès. Conservez le code de récupération en lieu sûr.

Carbonado est fourni « en l'état », sans aucune garantie. Dans les limites permises par la loi, les auteurs ne sont pas responsables des pertes ou dommages liés à son utilisation. Consultez les articles 15 et 16 de la [LICENSE](LICENSE).

---

## Licence

Carbonado est distribué sous la licence GNU General Public License v3.0 ou ultérieure (`GPL-3.0-or-later`). Consultez [LICENSE](LICENSE).

Vous êtes libre de créer un fork, mais ne le publiez pas sous le nom Carbonado.
