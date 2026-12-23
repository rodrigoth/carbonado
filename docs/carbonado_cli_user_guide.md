# Guide utilisateur de la ligne de commande Carbonado

La ligne de commande Carbonado permet d'utiliser Carbonado depuis un terminal. Les groupes de commandes fonctionnent comme des dossiers, et chaque commande est un élément d'un dossier.

La ligne de commande a deux modes :
- **Shell interactif :** tapez les commandes une par une et voyez le résultat immédiatement.
- **Mode script :** exécutez un fichier texte, une commande par ligne, du début à la fin.

La ligne de commande est toujours en anglais. L'application de bureau est toujours en français.

---

## 1. Démarrer la ligne de commande

Lancez l'exécutable du CLI depuis un terminal :

```text
carbonado-cli
```

Pour le lancer depuis le code source, utilisez `tool/run-cli.ps1` à la racine du dépôt. Il accepte les mêmes options :

```powershell
./tool/run-cli.ps1
./tool/run-cli.ps1 --script november.txt
```

La base de données est stockée dans le dossier de données de l'utilisateur. Utilisez `--data-dir <folder>` pour la stocker dans un autre dossier.

Le programme affiche une bannière avec l'avertissement et demande votre mot de passe Carbonado.

Au premier lancement, il demande votre nom et un nouveau mot de passe, puis affiche une seule fois un code de récupération. Enregistrez le code de récupération, puis tapez ses 4 derniers caractères pour confirmer. C'est le seul moyen de revenir si vous oubliez le mot de passe. L'application de bureau utilise le même mot de passe.

Si les données sont dans le dossier mais que leur fichier de mot de passe manque, il demande le code de récupération et un nouveau mot de passe. Il affiche ensuite un nouveau code de récupération à confirmer.

Pour rejoindre des données existantes, démarrez avec `--join` et `--join-user`. Cela ne fonctionne que si l'appareil n'a pas encore de mot de passe. Le CLI demande le mot de passe d'application WebDAV, puis votre mot de passe Carbonado. Avec un jeton d'agent, le jeton remplace le mot de passe.

Les agents se connectent avec un jeton. Voir [Lancer un agent](#lancer-un-agent).

### Options de démarrage

| Option                             | Ce qu'elle fait                                                           |
| ---------------------------------- | ------------------------------------------------------------------------- |
| `--script <file>`                  | Exécute les commandes d'un fichier. Voir Mode script.                     |
| `--token-file <file>`              | Se connecte avec le jeton d'agent contenu dans le fichier.                |
| `--data-dir <folder>`              | Utilise la base de données d'un autre dossier.                            |
| `--join <address>`                 | Adresse WebDAV du dossier à rejoindre. Exige `--join-user`.               |
| `--join-user <user>`               | Nom d'utilisateur sur le serveur WebDAV, avec `--join`.                   |
| `--join-certificate <fingerprint>` | Empreinte SHA-256 du certificat du serveur à approuver, avec `--join`.    |
| `--debug`                          | Écrit les messages du journal sur la sortie d'erreur.                     |
| `--version`                        | Affiche la version et l'avertissement, puis quitte.                       |
| `-h`, `--help`                     | Affiche l'aide et quitte.                                                 |

---

## 2. Se déplacer

| Commande         | Ce qu'elle fait                                                                                                          |
| ---------------- | ------------------------------------------------------------------------------------------------------------------------ |
| `ls`             | Affiche les dossiers et les commandes du dossier actuel.                                                                 |
| `cd <folder>`    | Ouvre un dossier. `cd ..` remonte d'un niveau, `cd /` va à la racine et `cd -` revient au dossier précédent.             |
| `pwd`            | Affiche le dossier actuel.                                                                                               |
| `tree`           | Affiche l'arborescence sous le dossier actuel.                                                                           |
| `help`           | Liste les commandes intégrées.                                                                                           |
| `help .`         | Décrit le dossier actuel et son contenu.                                                                                 |
| `help <command>` | Affiche ce que fait une commande et les paramètres qu'elle accepte.                                                      |
| `find <text>`    | Cherche un mot dans tous les dossiers et commandes, et affiche le chemin complet de chaque résultat.                     |
| `status`         | Affiche l'état de la session et le type de connexion : mot de passe ou jeton d'agent.                                    |
| `exit` ou `quit` | Ferme le programme.                                                                                                      |

---

## 3. Exécuter des commandes

- Tapez le nom de la commande et ses arguments, séparés par des espaces.
- Les arguments peuvent être passés par position ou par nom d'option.
- Mettez entre guillemets les valeurs qui contiennent des espaces.
- Passez `?` à la place d'une valeur pour lister les choix possibles, sans exécuter la commande.
- Les commandes destructrices demandent une confirmation (`[y/N]`). Passez `--yes` pour l'ignorer. Ce sont : `accounts/delete`, `categories/delete`, `transactions/delete`, `investments/delete`, `import/discard`, `import/discard-all`, `import/discard-duplicates`, `sync/remove-account` et `sync/rebuild`.
- Les résultats s'affichent en tableaux. Un message ou une erreur est une ligne `Result` dans un tableau `Field` et `Value`. Les exemples ci-dessous montrent les messages sur une seule ligne courte.

---

## 4. Commandes de session

| Commande                | Ce qu'elle fait                                                                          |
| ----------------------- | ---------------------------------------------------------------------------------------- |
| `session/logout`        | Ferme la session actuelle et revient à la connexion.                                     |
| `session/password`      | Change le mot de passe. Demande l'actuel et le nouveau.                                  |
| `session/recovery-code` | Affiche la date du code actuel et en crée un nouveau. Demande le mot de passe actuel. Tapez les 4 derniers caractères du nouveau code pour confirmer. L'ancien code ne fonctionne plus. |
| `tokens/create <name>`  | Crée un jeton d'agent. Le jeton n'est affiché qu'une fois.                               |
| `tokens/list`           | Liste les jetons d'agent.                                                                |
| `tokens/revoke <id>`    | Révoque un jeton d'agent.                                                                |

Les sessions d'agent ne peuvent pas utiliser les commandes `tokens`, `session/password`, `session/recovery-code`, `ai/ask`, `ai/key`, `ai/remove-key`, `ai/use` ni `ai/limit`.

---

## 5. Commandes du budget

### Valeurs

| Valeur      | Format                                                                                   | Exemple              |
| ----------- | ---------------------------------------------------------------------------------------- | -------------------- |
| Date        | `YYYY-MM-DD`                                                                             | `2026-11-05`         |
| Mois        | `YYYY-MM`                                                                                | `2026-11`            |
| Montant     | Jusqu'à deux décimales, avec `.` ou `,`. Négatif pour une sortie, positif pour une entrée. | `-12.50`, `2500`     |
| Compte      | Nom du compte. `?` liste les noms.                                                       | `Checking`           |
| Catégorie   | Nom de la catégorie. `?` liste les noms.                                                 | `Groceries`          |
| Transaction | ID de la transaction, affiché par `transactions/list`.                                   | `85afe844f1eca01b…`  |

Les paramètres facultatifs sont indiqués `[entre crochets]`. Passez-les par position ou par nom, par exemple `--payee ACME` ou `--payee=ACME`.

### Comptes

| Commande                                                                  | Ce qu'elle fait                                                        |
| ------------------------------------------------------------------------- | ---------------------------------------------------------------------- |
| `accounts/list`                                                           | Liste les comptes avec le type, le solde, la note, les transactions, la dernière utilisation et les transactions non rapprochées. |
| `accounts/create <name> <start-date> [balance] [on-budget] [closing-day] [--note] [--show-in-budget] [--type] [--institution] [--owner] [--opening-date] [--prior-deposits]` | Crée un compte. `on-budget` et `--show-in-budget` valent `true` par défaut. Le nom et la note ont jusqu'à 30 caractères. |
| `accounts/update <account> [--name] [--balance] [--note] [--show-in-budget] [--type] [--institution] [--owner] [--opening-date] [--prior-deposits]` | Change les informations d'un compte. `--balance` est le solde initial. |
| `accounts/set-closing-day <account> [closing-day]`                        | Définit le jour de clôture d'une carte de crédit. Sans jour, il est effacé. |
| `accounts/reconcile <account> <balance> <date> [--adjust]`                | Compare le compte avec un relevé. Voir Rapprochement.                  |
| `accounts/delete <account>`                                               | Supprime un compte. Un compte avec des transactions ne peut pas être supprimé. |
| `accounts/net-worth`                                                      | Affiche le patrimoine actuel des comptes courants et des placements.                     |
| `accounts/net-worth-year <year>`                                          | Affiche le patrimoine à la fin de chaque mois d'une année.             |

```text
carbonado> accounts/create Checking 2026-10-01 1000.00
Account Checking created.
carbonado> accounts/create Visa 2026-10-01 --closing-day 23
Account Visa created.
carbonado> accounts/create Savings 2026-10-01 500 false
Account Savings created.
carbonado> accounts/list

Name      Budget  Initial balance  Balance     Start       Note  Type  Transactions  Last used  Last imported  Unreconciled  Closing day
--------  ------  ---------------  ----------  ----------  ----  ----  ------------  ---------  -------------  ------------  -----------
Checking  on      1 000,00 €       1 000,00 €  2026-10-01              0                                       0
Visa      on      0,00 €           0,00 €      2026-10-01              0                                       0             23
Savings   off     500,00 €         500,00 €    2026-10-01              0                                       0
```

Chaque compte du groupe Placements est une ligne d'épargne du budget. `--show-in-budget false` la masque.

Pour un compte du groupe Placements :

- `--type` vaut `pea`, `peaPme`, `cto`, `assuranceVie`, `livret`, `scpi` ou `other`.
- `--institution` et `--owner` indiquent où se trouve le compte et à qui il appartient.
- `--opening-date` est la date du premier versement d'un PEA ou d'un PEA-PME.
- `--prior-deposits` est le total des versements faits avant la date de début du compte dans Carbonado.

### Catégories

| Commande                                         | Ce qu'elle fait                                                                        |
| ------------------------------------------------ | -------------------------------------------------------------------------------------- |
| `categories/list [--month]`                      | Liste les catégories avec leur utilisation : transactions, dernière utilisation, moyenne par mois sur les 12 derniers mois et total de l'année. `--month` vaut le mois actuel par défaut. |
| `categories/create <name> <type> [recurrent] [--note]` | Crée une catégorie. Le type est `income`, `debt`, `expense` ou `saving`. `recurrent` vaut `false` par défaut. Le nom et la note ont jusqu'à 30 caractères. |
| `categories/update <category> [--name] [--recurrent] [--note]` | Change le nom, l'indicateur récurrent ou la note.                     |
| `categories/rename <category> <name>`            | Renomme une catégorie.                                                                 |
| `categories/delete <category>`                   | Supprime une catégorie. Une catégorie utilisée par des transactions ou des prévisions ne peut pas être supprimée. |

La System Envelope est cachée. Elle n'est pas listée et ne peut pas être modifiée, supprimée ni planifiée.

```text
carbonado> categories/create Groceries expense true
Category Groceries created.
carbonado> categories/create Salary income
Category Salary created.
carbonado> categories/create Emergency saving
Category Emergency created.
carbonado> categories/update Emergency --recurrent true
Category Emergency updated.
```

### Transactions

| Commande                                                                               | Ce qu'elle fait                                                 |
| -------------------------------------------------------------------------------------- | --------------------------------------------------------------- |
| `transactions/list <account>`                                                          | Liste les transactions d'un compte.                             |
| `transactions/create <account> <amount> <date> [category] [payee] [notes] [month]`     | Crée une transaction.                                           |
| `transactions/transfer <from> <to> <amount> <date> [category] [payee] [notes] [month]` | Déplace un montant positif d'un compte à un autre.              |
| `transactions/update <id> [--amount] [--date] [--category] [--payee] [--notes] [--month]` | Modifie une transaction. Les deux côtés d'un virement changent ensemble, sauf la date : elle change seulement du côté modifié. |
| `transactions/unlock <id>`                                                             | Déverrouille une transaction rapprochée. Les deux côtés d'un virement sont déverrouillés. |
| `transactions/delete <id>`                                                             | Supprime une transaction. Les deux côtés d'un virement sont supprimés. |

- Les transactions des comptes courants ont besoin d'une catégorie. Les transactions des comptes du groupe Placements n'en ont pas.
- Un virement entre un compte courant et un compte du groupe Placements compte sur sa catégorie, ou sinon sur la ligne de ce compte. Les autres virements n'ont pas de catégorie.
- Le mois du budget vient de la date et du jour de clôture du compte. Passez `--month` pour le choisir.
- Les transactions rapprochées ne peuvent changer ni de montant ni de date, et ne peuvent pas être supprimées. Déverrouillez-les d'abord.

```text
carbonado> transactions/create Checking 2500 2026-10-25 Salary --payee ACME --month 2026-11
Transaction 85afe844f1eca01bf4d682145ff93b4e created.
carbonado> transactions/create Visa -45.30 2026-11-24 Groceries --payee Market
Transaction 4c13e14ac85c2ceb5fddc55388b912d0 created.
carbonado> transactions/create Checking -12.50 2026-11-05 Groceries
Transaction 67860b038054685fcde61c7ee94ca3ed created.
carbonado> transactions/transfer Checking Savings 200 2026-11-10 Emergency
Transfer created: 9c5ac27153edf12fc4d50452b1a777f4 and df250961a92f33afc9b00780e6ad043f.
carbonado> transactions/update 4c13e14ac85c2ceb5fddc55388b912d0 --amount -47.80
Transaction 4c13e14ac85c2ceb5fddc55388b912d0 updated.
carbonado> transactions/list Visa

Id                                Date        Month    Payee   Category   Transfer  Amount    Reconciled
--------------------------------  ----------  -------  ------  ---------  --------  --------  ----------
4c13e14ac85c2ceb5fddc55388b912d0  2026-11-24  2026-12  Market  Groceries            -47,80 €
```

Le jour de clôture de Visa est le 23, donc l'achat du 2026-11-24 compte en 2026-12.

### Rapprochement

Le rapprochement vérifie un compte par rapport à votre relevé bancaire. Il utilise la date de la transaction, pas le mois du budget.

- Le solde du compte est le solde initial plus toutes les transactions jusqu'à la date du relevé.
- Si les soldes correspondent, toutes les transactions jusqu'à cette date sont verrouillées.
- S'ils diffèrent, rien n'est verrouillé et la commande échoue avec le code de sortie 4. Corrigez les transactions, ou passez `--adjust true`.
- `--adjust true` ajoute un `Reconciliation Adjustment` verrouillé pour la différence, daté du jour du relevé. Les comptes courants utilisent la catégorie System Envelope.
- Ajouter une transaction, ou en déplacer une, à une date antérieure ou égale à la date du dernier relevé affiche un avertissement.

```text
carbonado> accounts/reconcile Checking 640.00 2026-11-30
The balances do not match. Statement 640,00 €, account 650,00 €, difference -10,00 €. Fix the transactions, or run again with --adjust true.
carbonado> accounts/reconcile Checking 650.00 2026-11-30
Account Checking reconciled through 2026-11-30. Transactions locked: 3.
carbonado> accounts/reconcile Savings 1000.00 2026-11-30 --adjust true
Account Savings reconciled through 2026-11-30. Transactions locked: 2. Adjustment added: 351,00 €.
```

### Placements

| Commande | Ce qu'elle fait |
| --- | --- |
| `investments/list [month] [--sold]` | Liste les placements avec leur compte, leur risque et leur dernier montant connu. Le mois actuel par défaut. `--sold true` affiche aussi les placements vendus. |
| `investments/create <account> <name> <class> [isin]` | Ajoute un placement à un compte. |
| `investments/update <account> <holding> [--name] [--class] [--isin]` | Change le nom, la classe ou le code ISIN. |
| `investments/delete <account> <holding>` | Supprime un placement et ses montants passés. |
| `investments/set-amount <account> <holding> <month> <amount>` | Définit le montant total d'un placement pour un mois. |
| `investments/sell <account> <holding> <month> <received> [--part]` | Vend un placement d'un PEA, PEA-PME ou CTO. L'argent va dans les liquidités du compte. `--part true` vend seulement une partie. |
| `investments/allocation` | Affiche le montant, la part, le risque et la cible de chaque classe d'actifs. |
| `investments/set-target [--crypto] [--equities] [--realEstate] [--bonds] [--fondsEuros] [--cash]` | Définit la cible en pourcentages entiers. Le total doit être 100. Une classe omise vaut 0. |
| `investments/use-current-target` | Enregistre la répartition actuelle comme cible. |
| `investments/split <amount>` | Répartit un montant à investir entre les classes sous leur cible. |
| `investments/limits` | Affiche les versements, les plafonds et la date des 5 ans des PEA et PEA-PME. |
| `investments/status` | Affiche l'épargne de sécurité, les comptes mis à jour ce mois-ci et les mois verrouillés dont le solde diffère du total des placements. |
| `investments/classes` | Liste les classes d'actifs avec leur risque et une explication. |

```text
carbonado> accounts/create PEA 2026-10-01 0 false --type pea --institution Fortuneo --owner Ana --opening-date 2022-03-15 --prior-deposits 40000
Account PEA created.
carbonado> investments/create PEA "ETF World" equities
Holding ETF World created.
carbonado> investments/set-amount PEA "ETF World" 2026-11 1500
Amount of ETF World for 2026-11 saved. Balance of PEA for 2026-11: 1 500,00 €.
carbonado> investments/set-target --equities 60 --bonds 20 --cash 20
Target saved: equities 60%, bonds 20%, cash 20%.
```

- Le solde du compte suit le total de ses placements. Carbonado ajoute un ajustement par mois saisi. Seuls ses notes, son bénéficiaire et son mois de budget peuvent être modifiés.
- Un mois sans montant garde le dernier montant connu.
- Un mois rapproché est verrouillé, ainsi que les mois précédents. Pour les modifier, déverrouillez avec `transactions/unlock` l'ajustement de chaque mois rapproché à partir du mois à modifier.
- Un placement vendu affiche 0 dans le mois de la vente, puis il est masqué.

**Plafonds du PEA**

- 150 000 € pour un PEA, 225 000 € pour un PEA-PME, et 225 000 € pour les deux ensemble, par titulaire.
- Les versements sont les virements depuis un autre compte et `--prior-deposits`. Une opération sans virement, un gain ou un ajustement ne compte pas.
- Un retrait ne libère pas de plafond.
- Un virement entre deux comptes du même type et du même titulaire n'est pas un nouveau versement.
- Le plafond réduit d'un jeune adulte rattaché au foyer fiscal de ses parents n'est pas vérifié.

**Épargne de sécurité**

- Elle compare le solde des comptes de type `livret` à la moyenne mensuelle des dépenses et des dettes, sur 6 mois complets au plus.
- Un remboursement de prêt a besoin d'une catégorie de type `debt` ou `expense` pour être compté.
- Les dépenses corrigées par un ajustement de rapprochement ne sont pas comptées.

### Prévisions

| Commande                                  | Ce qu'elle fait                                                                     |
| ----------------------------------------- | ----------------------------------------------------------------------------------- |
| `plans/set <category> <month> <amount>`   | Définit le montant prévu d'une catégorie ou d'un compte du groupe Placements pour un mois.   |
| `plans/copy <from> <to>`                  | Copie les prévisions des catégories récurrentes et des comptes du groupe Placements vers un autre mois. Les prévisions existantes restent. |

```text
carbonado> plans/set Groceries 2026-11 300
Plan for Groceries in 2026-11 saved.
carbonado> plans/copy 2026-11 2026-12
Plans copied from 2026-11 to 2026-12: 1.
```

### Budget

| Commande                      | Ce qu'elle fait                                                       |
| ----------------------------- | --------------------------------------------------------------------- |
| `budget/categories <month>`   | Affiche les montants prévus, réels et restants par catégorie, avec les totaux. |
| `budget/summary <month>`      | Affiche le report, les totaux, les ajustements et le solde d'un mois. |
| `budget/year <year>`          | Affiche les montants prévus, réels et restants par catégorie et par mois, avec les totaux. |
| `budget/years`                | Liste les années qui ont des prévisions ou des transactions.          |

```text
carbonado> budget/categories 2026-11

Category       Type     Planned   Real        Remaining
-------------  -------  --------  ----------  -----------
Salary         income   0,00 €    2 500,00 €  -2 500,00 €
Groceries      expense  300,00 €  12,50 €     287,50 €
Emergency      saving   0,00 €    200,00 €    -200,00 €
Savings        saving   0,00 €    0,00 €      0,00 €
Total income            0,00 €    2 500,00 €  -2 500,00 €
Total debt              0,00 €    0,00 €      0,00 €
Total expense           300,00 €  12,50 €     287,50 €
Total saving            0,00 €    200,00 €    -200,00 €

carbonado> budget/summary 2026-11

Field              Value
-----------------  ----------
Month              2026-11
Carry in           1 000,00 €
Starting balances  0,00 €
Income             2 500,00 €
Debt               0,00 €
Expenses           12,50 €
Savings            200,00 €
Adjustments        0,00 €
Leftover           3 287,50 €
```

### Import

Les fichiers CSV des banques et des cartes passent d'abord par une zone d'attente. Enregistrez chaque ligne avec sa catégorie, ou rejetez-la.

| Commande | Ce qu'elle fait |
| -------- | --------------- |
| `import/profile <account> <delimiter> <date-column> <date-format> <amount> [--payee] [--notes] [--decimal] [--encoding] [--skip] [--invert]` | Définit la correspondance des colonnes des fichiers CSV du compte. Les colonnes commencent à 1. Dans la colonne du montant, négatif est une sortie. `--decimal` vaut `,` ou `.`, par défaut `,`. `--encoding` vaut `utf8` ou `latin1`, par défaut `utf8`. `--skip` est le nombre de lignes d'en-tête, par défaut 1. `--invert true` inverse les montants, pour les fichiers où les sorties sont positives. |
| `import/preview <account> <file>` | Montre comment le fichier est lu, avec les lignes illisibles. Rien n'est mis en attente. |
| `import/stage <account> <file>` | Ajoute les lignes du fichier à la zone d'attente. Les lignes déjà importées ou liées sont ajoutées et signalées. Les lignes déjà en attente sont relues avec le profil actuel. |
| `import/list [account]` | Liste les lignes en attente avec leur catégorie et les doublons possibles. |
| `import/post <id> [category] [--transfer] [--notes] [--month]` | Enregistre une ligne comme transaction avec sa catégorie, ou comme virement vers un autre compte. `--month` vaut par défaut le mois de la date. La ligne quitte la zone d'attente. |
| `import/link <id> [transaction]` | Lie une ligne à une transaction du même compte, par défaut sa correspondance possible. La transaction prend la date de la ligne, et sa description et ses notes si elles sont vides. Une transaction rapprochée ne change pas. La ligne quitte la zone d'attente. |
| `import/discard <id>` | Retire une ligne de la zone d'attente. Importer à nouveau le fichier la ramène. |
| `import/discard-all [account]` | Retire toutes les lignes en attente du compte, ou de tous les comptes. Importer à nouveau le fichier les ramène. |
| `import/discard-duplicates [account]` | Retire les doublons possibles du compte, ou de tous les comptes. Importer à nouveau le fichier les ramène. |

Les ID des lignes peuvent être raccourcis à leurs premiers caractères, comme dans `import/list`.

La colonne Match affiche :

- **possible duplicate :** la même ligne CSV a déjà été importée, ou une transaction du même compte a le même montant, à 3 jours près.

```text
carbonado> import/profile Checking ; 1 dd/MM/yyyy 3 --payee 2
Column mapping of Checking saved.

carbonado> import/stage Checking ~/Downloads/november.csv
Staged 3 new rows.

carbonado> import/list Checking

Id        Account   Date        Payee    Amount      Match
--------  --------  ----------  -------  ----------  -----
973b93c8  Checking  2026-11-05  MERCADO  -12,50 €
949d71fd  Checking  2026-11-06  CAFE     -3,50 €
17cdfcf9  Checking  2026-11-07  SALARIO  2 500,00 €

carbonado> import/post 973b93c8 Groceries
Transaction 0dc8937035080d4d15190880377f0e5e created.
```

### Paramètres

Les montants sont toujours en euros, au format français. La déconnexion automatique se règle par appareil.

| Commande                         | Ce qu'elle fait                                                     |
| -------------------------------- | ------------------------------------------------------------------- |
| `settings/auto-logoff <minutes>` | Définit le nombre de minutes sans activité avant la déconnexion. De 1 à 120. |

Le shell interactif se déconnecte après ce délai sans commande. Par défaut, 10 minutes. Les sessions avec un jeton d'agent et les scripts ne se déconnectent pas.

### Chat IA

| Commande                    | Ce qu'elle fait                                                               |
| --------------------------- | ----------------------------------------------------------------------------- |
| `ai/ask "<question>"`       | Pose une question sur le budget.                                              |
| `ai/new`                    | Commence une nouvelle conversation.                                           |
| `ai/models`                 | Liste les modèles de Scaleway et leurs prix hors taxes par million de tokens. |
| `ai/refresh`                | Télécharge de nouveau la liste.                                               |
| `ai/key`                    | Demande la clé API Scaleway et l'enregistre.                                  |
| `ai/remove-key`             | Supprime la clé API de l'appareil.                                            |
| `ai/use <model>`            | Choisit le modèle du chat.                                                    |
| `ai/limit <limit> <number>` | Change une limite du chat.                                                    |
| `ai/status`                 | Affiche le modèle, les limites et indique si une clé est enregistrée.         |

Le chat peut lire le budget, mais pas le modifier. Il faut d'abord une clé API et un modèle :

```text
ai/key
ai/use <model>
ai/ask "Combien ai-je dépensé en courses ce mois-ci ?"
```

Chaque question est facturée par Scaleway sur votre clé. Les données utiles à la réponse sont envoyées à Scaleway : noms et soldes des comptes, catégories, montants prévus et réels, patrimoine, et transactions avec leur date, leur mois budgétaire et leur bénéficiaire. Les notes ne sont pas envoyées. La conversation n'est pas enregistrée : elle se termine avec la session ou avec `ai/new`. Vérifiez les réponses, le modèle peut se tromper.

Pour répondre, le modèle demande des recherches dans le budget. Il peut en demander plusieurs à chaque tour. `ai/limit` change les limites :

| Limite         | Par défaut | Valeurs   | Ce qu'elle limite                                              |
| -------------- | ---------- | --------- | -------------------------------------------------------------- |
| `transactions` | 100        | 10 à 1000 | Transactions envoyées par recherche, les plus récentes d'abord |
| `lookups`      | 20         | 1 à 100   | Recherches par question                                        |
| `rounds`       | 8          | 1 à 20    | Tours de recherches par question                               |
| `seconds`      | 120        | 10 à 600  | Durée totale d'une question, en secondes                       |

Des limites plus hautes peuvent coûter plus cher. Si une question dépasse `lookups`, `rounds` ou `seconds`, elle s'arrête sans réponse. Le nombre et le total des transactions portent toujours sur toutes celles trouvées.

La liste des modèles est enregistrée sur l'appareil et reste disponible hors ligne. `ai/models` la télécharge si elle est vide. `Prices from` est la date du téléchargement. `Cached input` est le prix des tokens d'entrée déjà en cache ; il est vide quand Scaleway n'en indique pas.

La clé API, le modèle choisi et les limites sont enregistrés dans la base chiffrée de l'appareil. Ils ne sont pas synchronisés. La clé n'est jamais affichée.

---

## 6. Synchronisation

Synchronise les données avec vos autres appareils via un serveur WebDAV.

| Commande                                        | Ce qu'elle fait                                                                     |
| ----------------------------------------------- | ----------------------------------------------------------------------------------- |
| `sync/account <address> <user> [--certificate]` | Vérifie et enregistre le compte WebDAV. Demande le mot de passe d'application. `--certificate` est l'empreinte SHA-256 d'un certificat de serveur à approuver. |
| `sync/remove-account`                           | Supprime le compte WebDAV enregistré.                                               |
| `sync/presets`                                  | Liste les modèles d'adresse des fournisseurs connus.                                |
| `sync/status`                                   | Affiche le serveur, cet appareil et les modifications à synchroniser.               |
| `sync/run`                                      | Envoie et reçoit les modifications maintenant.                                      |
| `sync/repair`                                   | Envoie au serveur les modifications qui y manquent, y compris celles des autres appareils. |
| `sync/check`                                    | Télécharge toutes les modifications du serveur et répare les fichiers endommagés.   |
| `sync/rebuild-preview`                          | Compte les valeurs de la base locale qui diffèrent des modifications enregistrées.  |
| `sync/rebuild`                                  | Reconstruit la base locale à partir des modifications enregistrées.                 |

---

## 7. Historique

Carbonado garde chaque modification pour toujours : quand, qui, l'élément, le champ, et la valeur avant et après. Utilisez-le pour voir ce qu'un agent a modifié.

| Commande                                       | Ce qu'elle fait                                                     |
| ---------------------------------------------- | ------------------------------------------------------------------- |
| `history/list [--source] [--table] [--limit]`  | Liste les derniers enregistrements, du plus récent au plus ancien. 50 par défaut. |
| `history/item <id>`                            | Liste toutes les modifications d'un élément, de la plus ancienne à la plus récente. |

- `--source` vaut `user` ou `agent`.
- `--table` vaut `accounts`, `import_profiles`, `categories`, `category_periods`, `transactions`, `budget_settings`, `investments` ou `investment_amounts`.
- Une ligne par élément enregistré. `Added` liste ses champs. `Changed` liste les champs modifiés, avant → après.
- La colonne `Id` affiche les 8 premiers caractères de l'ID de l'élément. `history/item` accepte ce début ou l'ID complet.
- Les montants, dates, comptes et catégories s'affichent comme vous les saisissez.

### Lancer un agent

Un agent IA se connecte avec un jeton d'agent. Chaque modification faite dans une session avec un jeton est marquée `agent`.

1. Créez un jeton avec `tokens/create <name>`, ou dans l'application, depuis le menu utilisateur, **Jetons d'agent**.
2. Copiez le jeton. Il n'est affiché qu'une fois.
3. Donnez-le à l'agent dans un fichier avec `--token-file`, ou dans la variable d'environnement `CARBONADO_TOKEN`.

```powershell
./tool/run-cli.ps1 --token-file $env:APPDATA\carbonado\agent.token --script agent_task.txt
$env:CARBONADO_TOKEN = '<token>'; carbonado-cli --script agent_task.txt
```

Chaque jeton déverrouille les données avec son propre emplacement de clé. Un appareil déjà joint reçoit un nouveau jeton à son prochain `sync/run`. S'il ne peut plus se connecter, démarrez avec un nouveau dossier de données et faites à nouveau `--join`.

Révoquez un jeton avec `tokens/revoke <id>` quand l'agent n'en a plus besoin.

```text
carbonado> history/list --source agent

When                 Who    Id        What
-------------------  -----  --------  ------------------------------------------------------------------------------------------
2026-11-17 20:58:15  agent  fbb951b8  Added transaction "Cafe" of 2026-11-17: account: Visa · category: Dining · amount: -12,80 €
2026-11-17 20:58:14  agent  e8b1942d  Changed transaction "Market" of 2026-11-14: amount: -54,20 € → -45,20 €
2026-11-17 20:58:14  agent  25d19534  Changed transaction of 2026-11-05: category: Groceries → Dining
```

---

## 8. Mode script

Exécutez un fichier de script avec `--script` :

```text
carbonado-cli --script <file>
```

Ou envoyez les commandes par l'entrée standard (`stdin`) :

```bash
cat commands.txt | carbonado-cli
```

- Le mode script demande le mot de passe, ou se connecte avec un jeton d'agent.
- Les lignes qui commencent par `#` et les lignes vides sont ignorées.
- Les commandes destructrices exigent `--yes` en mode script.
- L'exécution s'arrête à la première commande qui échoue.

Exemple de script `november.txt` :

```text
# Plan November and record the first expenses
plans/set Groceries 2026-11 300
plans/copy 2026-11 2026-12
transactions/create Checking -12.50 2026-11-05 Groceries --payee Market
transactions/create Visa -45.30 2026-11-24 Groceries --payee Market
budget/summary 2026-11
```

```text
carbonado-cli --script november.txt
```

### Codes de sortie

| Code | Signification                                                                                     |
| ---- | ------------------------------------------------------------------------------------------------- |
| 0    | Succès.                                                                                           |
| 1    | L'exécution de la commande a échoué.                                                              |
| 2    | Syntaxe invalide, commande inconnue, ou confirmation `--yes` manquante en mode script.            |
| 3    | Échec de la connexion.                                                                            |
| 4    | Action refusée. Par exemple : une commande de jetons dans une session d'agent, des soldes différents au rapprochement, ou un certificat non approuvé. |
