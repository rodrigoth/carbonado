import 'package:carbonado_domain/dto/budget_month.dart';
import 'package:carbonado_domain/strings/domain_strings.dart';
import 'package:carbonado_domain/util/day_date.dart';

// ---------------------------------------------------------------------------
// French domain strings
// ---------------------------------------------------------------------------

class DomainStringsFr implements DomainStrings {
  const DomainStringsFr();

  // ---------------------------------------------------------------------------
  // Category
  // ---------------------------------------------------------------------------

  @override
  String get categoryNameEmpty => 'Le nom de la catégorie ne peut pas être vide.';

  @override
  String get categoryNotFound => 'La catégorie n’existe pas.';

  @override
  String get categoryInUse =>
      'La catégorie est utilisée par des opérations ou des prévisions et ne peut pas être supprimée.';

  @override
  String get categorySystemLocked => 'La catégorie « System Envelope » ne peut être ni modifiée ni supprimée.';

  @override
  String categoryNameTooLong(int maxLength) => 'Le nom de la catégorie peut contenir jusqu’à $maxLength caractères.';

  @override
  String categoryNoteTooLong(int maxLength) => 'La note de la catégorie peut contenir jusqu’à $maxLength caractères.';

  @override
  String categoryUnknownType(String value, List<String> validValues) =>
      'Le type de catégorie « $value » ne fait pas partie de ${validValues.join(', ')}.';

  // ---------------------------------------------------------------------------
  // Account
  // ---------------------------------------------------------------------------

  @override
  String get accountNameEmpty => 'Le nom du compte ne peut pas être vide.';

  @override
  String get accountNotFound => 'Le compte n’existe pas.';

  @override
  String get accountInUse => 'Le compte contient des opérations et ne peut pas être supprimé.';

  @override
  String get accountNameDuplicate => 'Un compte actif avec ce nom existe déjà dans ce type de compte.';

  @override
  String accountClosingDayInvalid(int min, int max) => 'Le jour de clôture doit être compris entre $min et $max.';

  @override
  String accountNameTooLong(int maxLength) => 'Le nom du compte peut contenir jusqu’à $maxLength caractères.';

  @override
  String accountNoteTooLong(int maxLength) => 'La note du compte peut contenir jusqu’à $maxLength caractères.';

  @override
  String accountDetailTooLong(int maxLength) => 'L’établissement et le titulaire peuvent contenir jusqu’à $maxLength caractères.';

  @override
  String get accountPriorDepositsNegative => 'Les versements antérieurs ne peuvent pas être négatifs.';

  @override
  String accountUnknownType(String value, List<String> validValues) =>
      'Le type de compte « $value » ne fait pas partie de ${validValues.join(', ')}.';

  // ---------------------------------------------------------------------------
  // Transaction
  // ---------------------------------------------------------------------------

  @override
  String get transactionNotFound => 'L’opération n’existe pas.';

  @override
  String get transactionAmountZero => 'Le montant ne peut pas être nul.';

  @override
  String get transactionTransferAmountNotPositive => 'Le montant du virement doit être supérieur à zéro.';

  @override
  String get transactionSameAccount => 'Un virement nécessite deux comptes différents.';

  @override
  String transactionBalanceTooLow(String account, String balance, String date) =>
      'Le solde de $account est de $balance au $date. Si le compte valait plus, mettez d’abord ses montants à jour.';

  @override
  String transactionSellFirst(String account, String cash) =>
      'Les liquidités de $account sont de $cash. Vendez d’abord, puis faites le virement.';

  @override
  String transactionAmountsOutdated(String account) =>
      'Les liquidités de $account ne suffisent pas pour ce virement. Mettez ses montants à jour.';

  @override
  String transactionLaterAmounts(String account) =>
      'Les montants de $account déjà saisis pour un mois suivant n’ont pas changé. Vérifiez-les.';

  @override
  String get transactionCategoryRequired => 'Cette opération nécessite une catégorie.';

  @override
  String get transactionCategoryNotAllowed => 'Cette opération ne peut pas avoir de catégorie.';

  @override
  String get transactionLocked =>
      'L’opération est rapprochée. Déverrouillez-la pour modifier le montant ou la date, ou pour la supprimer.';

  @override
  String transactionBackdated(String account, String date) =>
      'Attention : cette date est antérieure ou égale au dernier rapprochement de $account le $date.';

  // ---------------------------------------------------------------------------
  // Reconciliation
  // ---------------------------------------------------------------------------

  @override
  String get reconciliationAdjustmentPayee => 'Ajustement de rapprochement';

  // ---------------------------------------------------------------------------
  // Holdings
  // ---------------------------------------------------------------------------

  @override
  String get investmentNameEmpty => 'Le nom du placement ne peut pas être vide.';

  @override
  String investmentNameTooLong(int maxLength) => 'Le nom du placement peut contenir jusqu’à $maxLength caractères.';

  @override
  String get investmentNameDuplicate =>
      'Un placement avec ce nom existe déjà dans ce compte. Il est peut-être dans les placements vendus.';

  @override
  String get investmentNotFound => 'Le placement n’existe pas dans ce compte.';

  @override
  String get investmentAccountOnBudget => 'Seuls les comptes du groupe Placements peuvent contenir des placements.';

  @override
  String investmentUnknownAssetClass(String value, List<String> validValues) =>
      'La classe d’actifs « $value » ne fait pas partie de ${validValues.join(', ')}.';

  @override
  String investmentIsinInvalid(String value) =>
      'Le code ISIN « $value » n’est pas valide. Il contient 12 caractères, par exemple FR0000120271.';

  @override
  String get investmentAmountsDuplicate => 'Le même placement est indiqué plusieurs fois.';

  @override
  String get investmentAmountNegative => 'Le montant d’un placement ne peut pas être négatif.';

  @override
  String investmentAmountMissing(String name) => 'Saisissez un montant pour « $name », par exemple 1200,50.';

  @override
  String get investmentAmountsEmpty => 'Saisissez le montant d’au moins un placement.';

  @override
  String investmentMonthInFuture(String month) => '$month n’a pas encore commencé.';

  @override
  String investmentMonthBeforeStart(String month, String start) => '$month est avant le début du compte en $start.';

  @override
  String get investmentMonthLocked =>
      'Un ajustement du solde à modifier est rapproché. Déverrouillez-le d’abord.';

  @override
  String get investmentSellNotAvailable =>
      'La vente est disponible pour les placements d’un PEA, PEA-PME ou CTO, sauf les liquidités. Pour les autres, saisissez les nouveaux montants.';

  @override
  String get investmentSellAmountNotPositive => 'Le montant reçu doit être supérieur à zéro.';

  @override
  String get investmentSellNothingOwned => 'Ce placement n’a aucun montant à vendre.';

  @override
  String get investmentSellTooMuch =>
      'Le montant reçu doit être inférieur au montant du placement. Pour tout céder, choisissez de tout vendre.';

  @override
  String get investmentSellLaterAmounts =>
      'Des montants plus récents sont déjà saisis pour ce placement ou les liquidités. Vendez dans le dernier mois saisi, ou corrigez les montants à la main.';

  @override
  String investmentCashNameOf(String account) => 'Liquidités $account';

  @override
  String get investmentCashName => 'Liquidités';

  @override
  String get investmentBalancesOutdated => 'Les soldes de vos placements ne sont peut-être pas à jour.';

  @override
  String get investmentAdjustmentCalculated =>
      'Cette ligne est calculée à partir de vos placements. Modifiez plutôt leurs montants.';

  @override
  String get investmentAdjustmentPayee => 'Ajustement des placements';

  @override
  String get investmentTargetDuplicate => 'La même classe d’actifs est indiquée plusieurs fois.';

  @override
  String get investmentTargetOutOfRange => 'Un pourcentage cible doit être compris entre 0 et 100.';

  @override
  String investmentTargetTotal(int total) => 'La cible doit totaliser 100 %. Elle totalise $total %.';

  @override
  String get investmentTargetMissing => 'Définissez d’abord une cible.';

  @override
  String get investmentSplitAmountNotPositive => 'Le montant à investir doit être supérieur à zéro.';

  @override
  String investmentRiskSummary(int low, int medium, int high) =>
      '$low % de vos placements sont à risque faible, $medium % à risque moyen et $high % à risque élevé.';

  @override
  String investmentSafetyCushion(int months, int tenths) =>
      'Vos livrets couvrent $months,$tenths mois de dépenses et de remboursements de prêt.';

  @override
  String investmentCushionBasis(int months) => 'Calculé sur $months mois.';

  @override
  String investmentMonthlyReminder(String month, int updated, int total) =>
      '$month : $updated ${updated < 2 ? 'compte mis' : 'comptes mis'} à jour sur $total.';

  @override
  String investmentLockedMonth(String account, String month, String balance, String holdings) =>
      '$account, $month est verrouillé : le solde est de $balance, mais le total des placements est de $holdings.';

  @override
  String investmentDepositLeft(String amount) => '$amount disponibles';

  @override
  String investmentDepositOver(String amount) => '$amount au-dessus du plafond';

  @override
  String get investmentDepositOwnerNeeded =>
      'Indiquez le titulaire de chaque PEA et PEA-PME pour vérifier les plafonds communs.';

  @override
  String get investmentPriorDepositsNeeded =>
      'Indiquez les versements faits avant Carbonado pour chaque PEA et PEA-PME, ou 0 s’il n’y en a pas.';

  @override
  String get investmentFiveYearsReached => 'atteints';

  @override
  String investmentFiveYearsIn(int months) => 'dans $months mois';

  @override
  Map<String, String> get investmentRiskLevels => const {
    'veryLow': 'très faible',
    'low': 'faible',
    'medium': 'moyen',
    'high': 'élevé',
    'veryHigh': 'très élevé',
  };

  @override
  Map<String, String> get investmentRiskExplanations => const {
    'crypto': 'Peut perdre presque toute sa valeur, très vite.',
    'equities': 'Peut baisser de moitié en mauvaise période. Pour l’argent dont vous n’avez pas besoin avant de nombreuses années.',
    'realEstate': 'La valeur peut baisser, et la vente peut prendre du temps.',
    'bonds': 'Varie en général moins que les actions, mais peut perdre de la valeur.',
    'fondsEuros': 'Capital garanti par l’assureur. Selon le contrat, les frais peuvent le réduire un peu.',
    'cash': 'Le montant ne baisse pas, mais la hausse des prix réduit sa valeur. Le retrait dépend du compte.',
  };

  // ---------------------------------------------------------------------------
  // Plan
  // ---------------------------------------------------------------------------

  @override
  String get planAmountNegative => 'Le montant prévu ne peut pas être négatif.';

  @override
  String get planSystemEnvelope => 'La catégorie « System Envelope » ne peut pas avoir de prévision.';

  @override
  String get planLineNotFound => 'La catégorie ou le compte hors budget n’existe pas.';

  // ---------------------------------------------------------------------------
  // Date
  // ---------------------------------------------------------------------------

  @override
  String dateOf(int ms) => DayDate.formatFr(ms);

  @override
  String dateMonthOf(BudgetMonth month) => month.formatFr();

  @override
  String dateInvalid(String value) => 'Date « $value » invalide. Utilisez JJ/MM/AAAA.';

  @override
  String dateInvalidBudgetMonth(String value) => 'Mois du budget « $value » invalide. Utilisez MM/AAAA.';

  @override
  String dateInvalidYear(String value) => 'Année « $value » invalide. Utilisez AAAA.';

  // ---------------------------------------------------------------------------
  // Money
  // ---------------------------------------------------------------------------

  @override
  String moneyInvalidAmount(String value) => 'Montant « $value » invalide. Utilisez un nombre comme 12,50 ou -12,50.';

  // ---------------------------------------------------------------------------
  // History
  // ---------------------------------------------------------------------------

  @override
  String get historyYes => 'oui';

  @override
  String get historyNo => 'non';

  @override
  String get historyUnknownItem => 'élément';


  @override
  String historyAdded(String item) => 'Ajout : $item';

  @override
  String historyChanged(String item) => 'Modification : $item';

  @override
  String historyDeleted(String item) => 'Suppression : $item';

  @override
  String historyRestored(String item) => 'Restauration : $item';

  @override
  String historyWithDetails(String sentence, String details) => '$sentence — $details';

  @override
  String historyField(String label, String value) => '$label : $value';

  @override
  String historyFieldChange(String label, String before, String after) => '$label : $before → $after';

  @override
  String historyAccount(String name) => 'compte « $name »';

  @override
  String historyCategory(String name) => 'catégorie « $name »';

  @override
  String historyTransactionOf(String payee, String date) => 'opération « $payee » du $date';

  @override
  String historyTransactionOn(String date) => 'opération du $date';

  @override
  String historyPlan(String category, String month) => 'prévision de « $category » pour $month';

  @override
  String historyImportProfile(String account) => 'correspondance des colonnes de « $account »';

  @override
  String historySetting(String name) => 'paramètre « $name »';

  @override
  String historyInvestment(String name) => 'placement « $name »';

  @override
  String historyInvestmentAmount(String name, String month) => 'montant de « $name » pour $month';

  @override
  String historyUnknownSource(String value, List<String> validValues) =>
      'La source « $value » ne fait pas partie de ${validValues.join(', ')}.';

  @override
  String historyUnknownTable(String value, List<String> validValues) =>
      'La table « $value » ne fait pas partie de ${validValues.join(', ')}.';

  @override
  String historyLimitInvalid(int min) => 'La limite doit être d’au moins $min.';

  @override
  String historyItemNotFound(String id) => 'Aucun historique de modifications pour « $id ».';

  @override
  String historyItemAmbiguous(String id) =>
      '« $id » correspond à plusieurs éléments. Saisissez davantage de caractères.';

  // ---------------------------------------------------------------------------
  // Storage
  // ---------------------------------------------------------------------------

  @override
  String get storageWriteFailed =>
      'La modification n’a pas pu être enregistrée. Consultez le journal pour plus de détails.';

  // ---------------------------------------------------------------------------
  // Login
  // ---------------------------------------------------------------------------

  @override
  String get loginPasswordWrong => 'Le mot de passe n’est pas correct.';

  @override
  String get loginRecoveryCodeWrong => 'Le code de récupération n’est pas correct.';

  @override
  String get loginTokenInvalid => 'Le jeton d’agent n’est pas valide.';

  // ---------------------------------------------------------------------------
  // Key file
  // ---------------------------------------------------------------------------

  @override
  String get vaultNameRequired => 'Saisissez votre nom.';

  @override
  String vaultPasswordTooShort(int minLength) => 'Le mot de passe doit contenir au moins $minLength caractères.';

  @override
  String vaultPasswordTooLong(int maxLength) => 'Le mot de passe peut contenir au plus $maxLength caractères.';

  @override
  String get vaultPasswordMismatch => 'Les mots de passe ne correspondent pas.';

  @override
  String get vaultExists => 'Un mot de passe est déjà défini.';

  @override
  String get vaultMissing => 'Aucun mot de passe n’est encore défini.';

  @override
  String get vaultFileUnreadable => 'Le fichier de clés ne peut pas être lu. Consultez le journal pour plus de détails.';

  @override
  String get vaultFileWriteFailed => 'Le fichier de clés n’a pas pu être enregistré. Consultez le journal pour plus de détails.';

  @override
  String get vaultLocked => 'Connectez-vous d’abord.';

  @override
  String get databaseOpenFailed => 'Vos données n’ont pas pu être ouvertes. Consultez le journal pour plus de détails.';

  @override
  String get databaseInUse => 'Carbonado est déjà ouvert sur cet ordinateur. Fermez-le, puis réessayez.';

  @override
  String get vaultDataExists => 'Vos données sont déjà sur cet ordinateur, mais leur fichier de mot de passe manque. Utilisez votre code de récupération ou rejoignez vos données depuis WebDAV.';

  @override
  String get vaultRecoveryOtherData => 'Ce code de récupération n\'ouvre pas les données de cet ordinateur. Utilisez le code de récupération enregistré pour ces données.';

  @override
  String get databaseNewer => 'Vos données ont été créées par une version plus récente de Carbonado. Mettez à jour l’application pour les ouvrir.';

  @override
  String get databaseOld => 'Vos données viennent de Carbonado 1.x, que cette version ne peut pas ouvrir. Sauvegardez le dossier de données, supprimez app.db et keys, puis recommencez.';

  @override
  String get vaultNoSharedKeys => 'Ce serveur ne contient aucune donnée partagée. Synchronisez d’abord votre premier appareil avec lui.';

  @override
  String get vaultDataOtherKey => 'Les données de cet appareil sont protégées par un autre mot de passe. Connectez-vous d’abord, puis rejoignez le serveur.';

  @override
  String get databaseEncryptFailed => 'Vos données n’ont pas pu être chiffrées. Le fichier d’origine a été conservé. Consultez le journal pour plus de détails.';

  // ---------------------------------------------------------------------------
  // Agent token
  // ---------------------------------------------------------------------------

  @override
  String get agentTokenNameRequired => 'Saisissez un nom pour le jeton.';

  @override
  String get agentTokenNotFound => 'Aucun jeton d’agent avec cet identifiant.';

  // ---------------------------------------------------------------------------
  // WebDAV account
  // ---------------------------------------------------------------------------

  @override
  String get webDavUrlInvalid => 'Saisissez une adresse de serveur qui commence par https:// ou http://.';

  @override
  String get webDavLoginFailed => 'Le serveur a refusé le nom d’utilisateur ou le mot de passe d’application.';

  @override
  String get webDavRequestFailed => 'Le serveur a refusé la requête. Vérifiez l’adresse du serveur.';

  @override
  String get webDavUnreachable => 'Le serveur est injoignable. Vérifiez l’adresse et le réseau.';

  @override
  String get webDavCheckBeforeWrite => 'Ce serveur remplace des fichiers qui devraient être conservés. Carbonado vérifie le serveur avant chaque envoi.';

  @override
  String get webDavCertificateUntrusted => 'Le certificat du serveur n’est pas approuvé ou il a changé. Configurez de nouveau le compte WebDAV.';

  // ---------------------------------------------------------------------------
  // Sync
  // ---------------------------------------------------------------------------

  @override
  String get syncNoAccount => 'Configurez d’abord le compte WebDAV.';

  @override
  String get syncForked => 'Une autre copie des données de cet appareil a déjà envoyé des modifications. La synchronisation s’est arrêtée.';

  @override
  String get syncDamaged => 'Certaines modifications d’un autre appareil n’ont pas pu être lues. La prochaine synchronisation réessaiera.';

  @override
  String get syncCancelled => 'Synchronisation annulée. La prochaine synchronisation reprend là où elle s’est arrêtée.';

  @override
  String get syncMovedDevice => 'Cette copie des données a été restaurée depuis une sauvegarde ou utilisée sur un autre ordinateur. Elle se synchronise maintenant comme un nouvel appareil, et rien n’a été perdu.';

  @override
  String get syncUpdateNeeded => 'Un autre appareil utilise une version plus récente de Carbonado. Mettez à jour cette application pour recevoir ses modifications.';

  @override
  String get syncRestored => 'Les données de cet appareil étaient plus anciennes que ce qu’il avait envoyé. Les modifications manquantes ont été téléchargées.';

  @override
  String get syncOtherKey => 'Ce serveur contient des données protégées par un autre mot de passe. Rejoignez-le avec ce mot de passe.';

  // ---------------------------------------------------------------------------
  // Import
  // ---------------------------------------------------------------------------

  @override
  String get importProfileNotFound => 'Configurez d’abord la correspondance des colonnes de ce compte.';

  @override
  String get importDelimiterInvalid => 'Le séparateur de colonnes doit être un seul caractère.';

  @override
  String get importSkipLinesInvalid => 'Le nombre de lignes à ignorer ne peut pas être négatif.';

  @override
  String get importColumnInvalid => 'Les numéros de colonne commencent à 1.';

  @override
  String get importFileUnreadable => 'Le fichier n’a pas pu être lu avec cet encodage.';

  @override
  String get importAmountZero => 'Le montant est nul.';

  @override
  String get importNoMatch => 'Cette ligne n’a aucune correspondance possible.';

  @override
  String get importTransactionNotLinkable => 'Cette transaction ne peut pas être liée à cette ligne.';

  @override
  String importEncodingInvalid(String value, List<String> validValues) =>
      'L’encodage « $value » ne fait pas partie de ${validValues.join(', ')}.';

  @override
  String importDecimalSeparatorInvalid(String value, List<String> validValues) =>
      'Le séparateur décimal « $value » ne fait pas partie de ${validValues.join(' ')}.';

  @override
  String importDateFormatInvalid(String value) =>
      'Le format de date « $value » doit contenir un jour, un mois et une année, comme dd/MM/yyyy.';

  @override
  String importLineDateInvalid(String value) => 'Date « $value » invalide.';

  @override
  String importLineAmountInvalid(String value) => 'Montant « $value » invalide.';

  @override
  String importLineMissingColumn(int column) => 'La colonne $column est manquante.';

  @override
  String get importNoLineReadableGeneric =>
      'Aucune ligne n’a pu être lue. Vérifiez la correspondance des colonnes du compte.';

  @override
  String importNoLineDate(String value, String format) =>
      'Aucune ligne n’a pu être lue. La date « $value » ne correspond pas au format « $format ». Vérifiez la correspondance des colonnes du compte.';

  @override
  String importNoLineAmount(String value, String decimalSeparator) =>
      'Aucune ligne n’a pu être lue. Le montant « $value » ne peut pas être lu avec le séparateur décimal « $decimalSeparator ». Vérifiez la correspondance des colonnes du compte.';

  @override
  String importNoLineColumn(String column) =>
      'Aucune ligne n’a pu être lue. La colonne $column est absente des lignes. Vérifiez le séparateur de colonnes et les numéros de colonne dans la correspondance des colonnes du compte.';

  @override
  String importStagedNotFound(String id) => 'Aucune ligne en attente ne commence par « $id ».';

  @override
  String importStagedAmbiguous(String id) =>
      '« $id » correspond à plusieurs lignes en attente. Saisissez davantage de caractères.';

  // ---------------------------------------------------------------------------
  // Settings
  // ---------------------------------------------------------------------------

  @override
  String settingsAutoLogoffRange(String value, int min, int max) =>
      'La déconnexion automatique « $value » n’est pas valide. Saisissez un nombre de minutes de $min à $max.';

  // ---------------------------------------------------------------------------
  // AI
  // ---------------------------------------------------------------------------

  @override
  String get aiModelsDownloadFailed => 'La liste des modèles d’IA n’a pas pu être téléchargée. Vérifiez le réseau et réessayez.';

  @override
  String aiApiKeyRequired(String provider) => 'Saisissez la clé API $provider.';

  @override
  String aiModelNotFound(String id) =>
      'Le modèle d’IA « $id » n’est pas dans la liste. Choisissez un modèle de la liste.';

  @override
  String get aiQuestionRequired => 'Saisissez une question.';

  @override
  String aiApiKeyMissing(String provider) => 'Aucune clé API $provider n’est enregistrée sur cet appareil. Ajoutez-en une d’abord.';

  @override
  String get aiModelMissing => 'Aucun modèle d’IA n’est choisi. Choisissez d’abord un modèle.';

  @override
  String aiApiKeyRefused(String provider) => '$provider a refusé la clé API. Vérifiez la clé et ses autorisations.';

  @override
  String get aiChatFailed => 'Le modèle d’IA n’a pas répondu. Vérifiez le réseau et le modèle choisi, ou commencez une nouvelle conversation.';

  @override
  String get aiTooManyLookups => 'Le modèle d’IA a demandé trop de recherches. Posez une question plus précise ou augmentez les limites.';

  @override
  String get aiChatTimeout => 'Le modèle d’IA a mis trop de temps. Réessayez ou augmentez la limite de temps.';

  @override
  String get aiChatCancelled => 'Question annulée.';

  @override
  String aiProviderUnknown(String value, List<String> validValues) =>
      'Le fournisseur d’IA « $value » ne fait pas partie de ${validValues.join(', ')}.';

  @override
  String aiLimitUnknown(String value, List<String> validValues) =>
      'La limite « $value » ne fait pas partie de ${validValues.join(', ')}.';

  @override
  String aiLimitRange(String value, int min, int max) =>
      'La limite « $value » n’est pas valide. Saisissez un nombre de $min à $max.';

  // ---------------------------------------------------------------------------
  // History labels
  // ---------------------------------------------------------------------------

  @override
  Map<String, String> get historyFieldLabels => const {
    'name': 'nom',
    'on_budget': 'inclus dans le budget',
    'show_in_budget': 'afficher dans le budget',
    'initial_balance_cents': 'solde initial',
    'start_date': 'date de début',
    'closing_day': 'jour de clôture',
    'reconciled_through': 'rapproché jusqu’au',
    'icon_code': 'icône',
    'color_value': 'couleur',
    'note': 'note',
    'delimiter': 'séparateur de colonnes',
    'encoding': 'encodage',
    'skip_lines': 'lignes à ignorer',
    'date_column': 'colonne de la date',
    'date_format': 'format de date',
    'amount_column': 'colonne du montant',
    'decimal_separator': 'séparateur décimal',
    'invert_sign': 'inverser les montants',
    'payee_columns': 'colonnes du bénéficiaire',
    'notes_columns': 'colonnes des notes',
    'is_recurrent': 'récurrente',
    'type': 'type',
    'category_id': 'catégorie',
    'planned_cents': 'prévu',
    'account_id': 'compte',
    'transfer_account_id': 'compte de virement',
    'payee': 'bénéficiaire',
    'amount_cents': 'montant',
    'notes': 'note',
    'date_occurred': 'date',
    'is_reconciled': 'rapproché',
    'value': 'valeur',
    'account_type': 'type de compte',
    'opening_date': 'date d’ouverture',
    'prior_deposits_cents': 'versements antérieurs',
    'institution': 'établissement',
    'owner': 'titulaire',
    'investment_id': 'placement',
    'asset_class': 'classe d’actifs',
    'isin': 'ISIN',
  };

  @override
  Map<String, String> get historyCategoryTypes => const {
    'income': 'revenu',
    'debt': 'dette',
    'expense': 'dépense',
    'saving': 'épargne',
  };

  @override
  Map<String, String> get historySettingNames => const {'currency': 'devise', 'allocation_target': 'répartition cible'};

  @override
  Map<String, String> get historyAssetClasses => const {
    'crypto': 'crypto',
    'equities': 'actions',
    'realEstate': 'immobilier',
    'bonds': 'obligations',
    'fondsEuros': 'fonds euros',
    'cash': 'liquidités',
  };

  @override
  String historyTargetPercent(String assetClass, int percent) => '$assetClass $percent %';

  @override
  Map<String, String> get historyAccountTypes => const {
    'pea': 'PEA',
    'peaPme': 'PEA-PME',
    'cto': 'CTO',
    'assuranceVie': 'assurance-vie',
    'livret': 'livret',
    'scpi': 'SCPI',
    'other': 'autre',
  };
}
