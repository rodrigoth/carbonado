import 'package:carbonado_domain/dto/asset_class.dart';
import 'package:carbonado_domain/strings/demo_text.dart';
import 'package:carbonado_domain/strings/domain_strings.dart';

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
  String get categoryArchived => 'La catégorie est archivée. Restaurez-la pour l’utiliser à nouveau.';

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
  String get accountArchived => 'Le compte est archivé. Restaurez-le pour l’utiliser à nouveau.';

  @override
  String get accountArchiveBalanceNotZero => 'Seul un compte dont le solde est de 0 peut être archivé.';

  @override
  String get accountArchiveStagedRows => 'Le compte a des opérations importées à vérifier. Enregistrez-les ou ignorez-les d’abord.';

  @override
  String get accountArchivedBalanceLocked => 'Cette action modifie le solde d’un compte archivé. Restaurez d’abord le compte.';

  @override
  String get accountNameDuplicate => 'Un compte actif ou archivé avec ce nom existe déjà dans ce type de compte.';

  @override
  String get accountPerformanceInvestmentsOnly => 'Seuls les placements ont une performance.';

  @override
  String accountClosingDayInvalid(int min, int max) => 'Le jour de clôture doit être compris entre $min et $max.';

  @override
  String accountNameTooLong(int maxLength) => 'Le nom du compte peut contenir jusqu’à $maxLength caractères.';

  @override
  String accountNoteTooLong(int maxLength) => 'La note du compte peut contenir jusqu’à $maxLength caractères.';

  // ---------------------------------------------------------------------------
  // Asset class
  // ---------------------------------------------------------------------------

  @override
  String get assetUnclassified => 'Non classé';

  @override
  String get assetInvestmentsOnly => 'Seuls les placements ont des classes d’actifs.';

  @override
  String get assetAmountNegative => 'Le montant d’une classe d’actifs ne peut pas être négatif.';

  @override
  String get assetTotalZero => 'Le total des classes d’actifs doit être supérieur à zéro.';

  @override
  String assetClassName(AssetClass assetClass) => switch (assetClass) {
    AssetClass.stocks => 'Actions',
    AssetClass.bonds => 'Obligations',
    AssetClass.realEstate => 'Immobilier',
    AssetClass.crypto => 'Crypto',
    AssetClass.guaranteedFunds => 'Fonds euros',
    AssetClass.savings => 'Livrets et épargne',
    AssetClass.cash => 'Liquidités',
    AssetClass.other => 'Autre',
  };

  @override
  String assetUnknownClass(String value, List<String> validValues) =>
      'La classe d’actifs « $value » ne fait pas partie de ${validValues.join(', ')}.';

  @override
  String assetDuplicateClass(String name) => 'La classe d’actifs $name est indiquée plusieurs fois.';

  @override
  String assetTotalMismatch(String total, String balance) =>
      'Le total des classes d’actifs est de $total, mais le solde du compte est de $balance.';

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
  String dateInvalid(String value) => 'Date « $value » invalide. Utilisez YYYY-MM-DD.';

  @override
  String dateInvalidBudgetMonth(String value) => 'Mois du budget « $value » invalide. Utilisez YYYY-MM.';

  @override
  String dateInvalidYear(String value) => 'Année « $value » invalide. Utilisez YYYY.';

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

  @override
  String get historyNothingToDiscard => 'Aucune modification depuis votre connexion.';

  @override
  String historyNotDiscardable(int change) =>
      'La modification $change n’est pas dans la liste des modifications non synchronisées.';

  // ---------------------------------------------------------------------------
  // Storage
  // ---------------------------------------------------------------------------

  @override
  String get storageWriteFailed =>
      'La modification n’a pas pu être enregistrée. Consultez le journal pour plus de détails.';

  // ---------------------------------------------------------------------------
  // Backup
  // ---------------------------------------------------------------------------

  @override
  String get backupSaveFailed => 'La sauvegarde n’a pas pu être enregistrée. Choisissez un autre dossier ou consultez le journal pour plus de détails.';

  @override
  String get backupDataExists => 'Cet appareil contient déjà des données. Restaurez la sauvegarde sur un appareil sans données.';

  @override
  String get backupReadFailed => 'Le fichier de sauvegarde n’a pas pu être lu. Consultez le journal pour plus de détails.';

  @override
  String get backupFileInvalid => 'Ce fichier est endommagé, n’est pas une sauvegarde ou vient d’une version plus récente de Carbonado.';

  @override
  String get backupSecretWrong => 'Le mot de passe ou le code de récupération n’est pas correct.';

  @override
  String get backupFileMissing => 'Il n’y a pas encore de sauvegarde, ou son fichier est introuvable. Enregistrez-en une nouvelle.';

  @override
  String get backupVerifyFailed => 'La sauvegarde est endommagée ou appartient à d’autres données. Enregistrez-en une nouvelle.';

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
  String get notInDemo => 'Ce n’est pas disponible dans la démo.';

  @override
  String demoName(DemoText text) => text.french;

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
  String get webDavUrlInvalid => 'Saisissez l’adresse complète, par exemple https://serveur/dossier, sans nom d’utilisateur ni mot de passe.';

  @override
  String get webDavLoginFailed => 'Le serveur a refusé le nom d’utilisateur ou le mot de passe d’application.';

  @override
  String get webDavRequestFailed => 'Le serveur a refusé la requête. Vérifiez l’adresse du serveur.';

  @override
  String get webDavUnreachable => 'Le serveur est injoignable. Vérifiez l’adresse et le réseau.';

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
  String get importAmountColumnRequired => 'Choisissez au moins une colonne : montant, sortie ou entrée d’argent.';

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
  String settingsLanguageUnknown(String value, List<String> validValues) =>
      'La langue « $value » ne fait pas partie de ${validValues.join(', ')}.';

  @override
  String settingsCurrencyUnknown(String value, List<String> validValues) =>
      'La devise « $value » ne fait pas partie de ${validValues.join(', ')}.';

  @override
  String settingsAutoLogoffRange(String value, int min, int max) =>
      'La déconnexion automatique « $value » n’est pas valide. Saisissez un nombre de minutes de $min à $max.';

  // ---------------------------------------------------------------------------
  // AI
  // ---------------------------------------------------------------------------

  @override
  String get aiAnswerLanguage => 'French';

  @override
  String get aiModelsDownloadFailed =>
      'La liste des modèles d’IA n’a pas pu être téléchargée. Vérifiez le réseau et l’URL du fournisseur, ou saisissez le nom du modèle.';

  @override
  String aiApiKeyRequired(String provider) => 'Saisissez la clé API $provider.';

  @override
  String get aiModelRequired =>
      'Saisissez le nom du modèle.';

  @override
  String aiModelNotInList(String id) =>
      'Le modèle d’IA « $id » n’est pas dans la liste du fournisseur. Vérifiez son nom.';

  @override
  String aiModelWithoutLookups(String id) =>
      '« $id » ne peut pas faire de recherches dans votre budget. Choisissez un modèle compatible avec l’appel de fonctions.';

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
  String get aiProviderMissing =>
      'Aucun fournisseur d’IA n’est enregistré. Ajoutez-en un d’abord.';

  @override
  String aiProviderUnknown(String name) =>
      'Aucun fournisseur d’IA ne s’appelle « $name ».';

  @override
  String aiProviderNameInvalid(int maxLength) =>
      'Saisissez un nom de fournisseur de 1 à $maxLength caractères.';

  @override
  String aiProviderNameUsed(String name) =>
      'Un fournisseur d’IA nommé « $name » existe déjà.';

  @override
  String get aiProviderUrlInvalid =>
      'Saisissez l’URL de base du fournisseur, par exemple https://api.example.com/v1.';

  @override
  String aiPrivacy(String provider, String url) =>
      'Vos questions et les données du budget utiles aux réponses sont envoyées à $provider ($url).\nCarbonado ne vérifie pas comment ce fournisseur utilise ou conserve vos données.\nLisez d’abord sa politique de confidentialité.';

  @override
  String get aiPrivacyExposed =>
      'Cette adresse utilise http:// : vos données et votre clé API ne sont pas chiffrées sur le réseau.';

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
    'asset_split': 'classes d’actifs',
    'icon_code': 'icône',
    'color_value': 'couleur',
    'note': 'note',
    'delimiter': 'séparateur de colonnes',
    'encoding': 'encodage',
    'skip_lines': 'lignes à ignorer',
    'date_column': 'colonne de la date',
    'date_format': 'format de date',
    'amount_column': 'colonne du montant',
    'money_out_column': 'colonne des sorties d’argent',
    'money_in_column': 'colonne des entrées d’argent',
    'decimal_separator': 'séparateur décimal',
    'invert_sign': 'inverser les montants',
    'payee_columns': 'colonnes du bénéficiaire',
    'notes_columns': 'colonnes des notes',
    'is_recurrent': 'récurrente',
    'archived': 'archivé(e)',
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
  };

  @override
  Map<String, String> get historyCategoryTypes => const {
    'income': 'revenu',
    'debt': 'dette',
    'expense': 'dépense',
    'saving': 'épargne',
  };

  @override
  Map<String, String> get historySettingNames => const {
    'currency': 'devise',
    'budget_currency': 'devise',
    'import_suggestions': 'suggestions d’import',
  };
}
