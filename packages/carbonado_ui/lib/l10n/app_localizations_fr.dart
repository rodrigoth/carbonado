// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for French (`fr`).
class AppLocalizationsFr extends AppLocalizations {
  AppLocalizationsFr([String locale = 'fr']) : super(locale);

  @override
  String get statusBar_version => 'Version';

  @override
  String get nav_settings => 'Paramètres';

  @override
  String get nav_groupApp => 'Application';

  @override
  String get settings_general => 'Général';

  @override
  String get settings_security => 'Sécurité et sauvegarde';

  @override
  String get settings_about => 'À propos';

  @override
  String get settings_language => 'Langue';

  @override
  String get settings_languageHint => 'Utilisée pour les textes et les montants. La ligne de commande reste en anglais';

  @override
  String get settings_currency => 'Devise';

  @override
  String get settings_currencyHint => 'Utilisée pour tous les montants du budget';

  @override
  String settings_currencyChangeTitle(String currency) {
    return 'Passer la devise à $currency ?';
  }

  @override
  String get settings_currencyChangeMessage => 'Seul le symbole change. Les montants ne sont pas convertis : 100,00 reste 100,00.';

  @override
  String get settings_currencyChange => 'Changer';

  @override
  String get settings_currencySaved => 'Devise enregistrée.';

  @override
  String get settings_importSuggestions => 'Suggestions d’import';

  @override
  String get settings_importSuggestionsHint => 'Suggère une catégorie d’après les opérations similaires';

  @override
  String get settings_autoLogoff => 'Déconnexion automatique';

  @override
  String settings_autoLogoffHint(int min, int max) {
    return 'Minutes sans utilisation ($min à $max)';
  }

  @override
  String get settings_backup => 'Sauvegarde';

  @override
  String get settings_backupHint => 'Un seul fichier chiffré';

  @override
  String get settings_backupSaved => 'Sauvegarde enregistrée.';

  @override
  String get settings_backupCheck => 'Vérification de la sauvegarde';

  @override
  String get settings_backupCheckHint => 'Vérifie que le dernier fichier peut être ouvert';

  @override
  String get settings_backupVerify => 'Vérifier';

  @override
  String get settings_backupVerified => 'La sauvegarde est valide.';

  @override
  String get settings_ai => 'Chat IA';

  @override
  String get settings_aiHint => 'Tout fournisseur compatible OpenAI. Les questions peuvent être facturées.';

  @override
  String get settings_aiProvider => 'Fournisseur';

  @override
  String get settings_aiProviderSaved => 'Fournisseur enregistré.';

  @override
  String get settings_aiProviderAdd => 'Ajouter un fournisseur';

  @override
  String get settings_aiProviderEdit => 'Modifier le fournisseur';

  @override
  String get settings_aiProviderPreset => 'Remplir avec un fournisseur connu';

  @override
  String get settings_aiProviderName => 'Nom';

  @override
  String get settings_aiProviderUrl => 'URL de base';

  @override
  String get settings_aiProviderUrlHint => 'Une nouvelle URL supprime la clé API et le modèle enregistrés.';

  @override
  String get settings_aiProviderRemoveTitle => 'Supprimer le fournisseur';

  @override
  String settings_aiProviderRemoveMessage(String provider) {
    return '$provider, sa clé API et son modèle sont supprimés de cet appareil.';
  }

  @override
  String get settings_aiProviderRemoved => 'Fournisseur supprimé.';

  @override
  String get settings_aiKey => 'Clé API';

  @override
  String get settings_aiKeyHint => 'Facultative pour un serveur local';

  @override
  String get settings_aiKeyPresent => 'Enregistrée';

  @override
  String get settings_aiKeySaved => 'Clé API enregistrée.';

  @override
  String get settings_aiKeyRemove => 'Supprimer la clé';

  @override
  String get settings_aiKeyRemoveTitle => 'Supprimer la clé API';

  @override
  String settings_aiKeyRemoveMessage(String provider) {
    return '$provider peut refuser vos questions tant que vous n’ajouterez pas de clé. La clé reste active chez $provider.';
  }

  @override
  String get settings_aiKeyRemoved => 'Clé API supprimée.';

  @override
  String get settings_aiModel => 'Modèle';

  @override
  String settings_aiModelsDate(String date) {
    return 'Liste téléchargée le $date';
  }

  @override
  String get settings_aiModelsEmpty => 'Actualisez la liste ou saisissez un nom';

  @override
  String get settings_aiModelsRefresh => 'Actualiser la liste';

  @override
  String get settings_aiModelsRefreshed => 'Liste des modèles actualisée.';

  @override
  String get settings_aiModelSaved => 'Modèle enregistré.';

  @override
  String settings_aiLimitRange(int min, int max) {
    return '$min à $max';
  }

  @override
  String get settings_aiLimitTransactions => 'Opérations par recherche';

  @override
  String get settings_aiLimitTransactionsHint => 'Combien d’opérations l’IA peut lire à chaque recherche dans votre budget';

  @override
  String get settings_aiLimitLookups => 'Recherches par question';

  @override
  String get settings_aiLimitLookupsHint => 'Combien de fois l’IA peut chercher dans votre budget pour vous répondre';

  @override
  String get settings_aiLimitRounds => 'Étapes par question';

  @override
  String get settings_aiLimitRoundsHint => 'Combien de fois l’IA peut redemander des données avant de répondre';

  @override
  String get settings_aiLimitSeconds => 'Attente maximale';

  @override
  String get settings_aiLimitSecondsHint => 'Combien de secondes l’IA a pour répondre avant l’arrêt de la question';

  @override
  String get nav_aiChat => 'Chat IA';

  @override
  String get aiChat_new => 'Nouvelle conversation';

  @override
  String get aiChat_empty => 'Posez une question sur votre budget, par exemple : « Combien ai-je dépensé en courses ce mois-ci ? »';

  @override
  String get aiChat_setup => 'Pour utiliser le chat, ajoutez un fournisseur d’IA et choisissez un modèle dans les paramètres.';

  @override
  String get aiChat_openSettings => 'Ouvrir les paramètres';

  @override
  String get aiChat_question => 'Votre question';

  @override
  String get aiChat_send => 'Envoyer';

  @override
  String get aiChat_waiting => 'Le modèle cherche dans votre budget…';

  @override
  String get aiChat_usage => 'Utilisation pour cette réponse';

  @override
  String aiChat_tokens(int input, int cached, int output) {
    return 'Texte envoyé : $input tokens, dont $cached réutilisés d’un envoi précédent\nTexte reçu : $output tokens\n\nUn token est un petit morceau de texte. Les fournisseurs facturent en général au token.';
  }

  @override
  String get aiChat_notice => 'Le modèle peut seulement lire votre budget. Vérifiez ses réponses : il peut se tromper.';

  @override
  String get aiChat_report => 'Signaler un contenu inapproprié';

  @override
  String get aiChat_reportNotice => 'Ouvre la page de contact de Carbonado. Les réponses viennent du fournisseur que vous avez choisi, pas de Carbonado. N’indiquez pas de données privées.';

  @override
  String get aiChat_reportUrl => 'https://carbonadobudget.org/fr/contact/';

  @override
  String get changePassword_title => 'Changer le mot de passe';

  @override
  String get changePassword_current => 'Mot de passe actuel';

  @override
  String get changePassword_done => 'Mot de passe modifié.';

  @override
  String get history_tableBudgetSettings => 'Paramètre';

  @override
  String get appbar_dialog_logout_title => 'Confirmer la déconnexion';

  @override
  String get appbar_dialog_logout_message => 'Voulez-vous vraiment vous déconnecter ?';

  @override
  String get appbar_dialog_logout => 'Se déconnecter';

  @override
  String get login_close => 'Fermer';

  @override
  String get login_title => 'Carbonado Budget';

  @override
  String get login_button_loggingIn => 'Déverrouillage...';

  @override
  String get login_button_login => 'Déverrouiller';

  @override
  String login_footer_copyright(int year) {
    return '© $year Carbonado Budget';
  }

  @override
  String get common_cancel => 'Annuler';

  @override
  String get common_close => 'Fermer';

  @override
  String get nav_groupBudget => 'Budget';

  @override
  String get nav_groupManage => 'Gérer';

  @override
  String get nav_groupData => 'Données';

  @override
  String get nav_dashboard => 'Tableau de bord';

  @override
  String get nav_budget => 'Budget mensuel';

  @override
  String get nav_transactions => 'Opérations';

  @override
  String get nav_accounts => 'Comptes';

  @override
  String get nav_categories => 'Catégories';

  @override
  String get nav_history => 'Historique';

  @override
  String counter_steps(String click, String rightClick, String ctrlRightClick) {
    return 'Clic : $click\nClic droit : $rightClick\nCtrl + clic droit : $ctrlRightClick';
  }

  @override
  String get common_save => 'Enregistrer';

  @override
  String get common_edit => 'Modifier';

  @override
  String get common_archive => 'Archiver';

  @override
  String get common_delete => 'Supprimer';

  @override
  String get common_yes => 'Oui';

  @override
  String get common_no => 'Non';

  @override
  String get common_actionFailed => 'L’action a échoué. Consultez le journal pour plus de détails.';

  @override
  String get categoryType_income => 'Revenu';

  @override
  String get categoryType_debt => 'Dette';

  @override
  String get categoryType_expense => 'Dépense';

  @override
  String get categoryType_saving => 'Épargne';

  @override
  String get field_name => 'Nom';

  @override
  String get field_type => 'Type';

  @override
  String get field_recurrent => 'Copier la prévision sur le mois suivant';

  @override
  String get field_initialBalance => 'Solde initial';

  @override
  String get field_startDate => 'Date de début';

  @override
  String get field_onBudget => 'Compte courant';

  @override
  String get field_showInBudget => 'Afficher dans le budget';

  @override
  String get field_closingDay => 'Jour de clôture';

  @override
  String get field_closingDayHint => 'De 1 à 31, facultatif';

  @override
  String get field_statementBalance => 'Solde du relevé';

  @override
  String get field_statementDate => 'Date du relevé';

  @override
  String get field_amount => 'Montant';

  @override
  String get field_amountHint => 'Négatif pour une sortie d’argent, ex. -12,50';

  @override
  String get field_transferAmountHint => 'Montant positif, ex. 100,00';

  @override
  String get field_date => 'Date';

  @override
  String get field_category => 'Catégorie';

  @override
  String get field_note => 'Note';

  @override
  String get field_icon => 'Icône';

  @override
  String get field_color => 'Couleur';

  @override
  String get field_payee => 'Bénéficiaire';

  @override
  String get field_notes => 'Notes';

  @override
  String get field_budgetMonth => 'Mois du budget';

  @override
  String get field_budgetMonthHint => 'Selon la date';

  @override
  String get field_budgetMonthPick => 'Choisir un mois';

  @override
  String get field_budgetMonthClear => 'Utiliser la date';

  @override
  String get monthPicker_previousYear => 'Année précédente';

  @override
  String get monthPicker_nextYear => 'Année suivante';

  @override
  String get field_from => 'Compte à débiter';

  @override
  String get field_to => 'Compte à créditer';

  @override
  String get column_recurrent => 'Récurrent';

  @override
  String get column_category => 'Catégorie';

  @override
  String get column_planned => 'Prévu';

  @override
  String get column_real => 'Réel';

  @override
  String get column_remaining => 'Restant';

  @override
  String get column_month => 'Mois';

  @override
  String get column_over => 'Dépassement';

  @override
  String get column_progress => 'Progression';

  @override
  String get column_assetClass => 'Classe d’actifs';

  @override
  String get column_share => 'Part';

  @override
  String get column_when => 'Quand';

  @override
  String get column_who => 'Qui';

  @override
  String get column_what => 'Quoi';

  @override
  String get budget_previousMonth => 'Mois précédent';

  @override
  String get budget_nextMonth => 'Mois suivant';

  @override
  String get budget_copyPlans => 'Copier les prévisions du mois dernier';

  @override
  String budget_plansCopied(int count) {
    return 'Prévisions copiées : $count.';
  }

  @override
  String get budget_carryIn => 'Report';

  @override
  String get budget_income => 'Revenus';

  @override
  String get budget_debt => 'Dettes';

  @override
  String get budget_expenses => 'Dépenses';

  @override
  String get budget_savings => 'Épargne';

  @override
  String get budget_adjustments => 'Ajustements';

  @override
  String get budget_leftover => 'Solde';

  @override
  String get budget_plannedLeftover => 'Solde prévu';

  @override
  String get budget_leftoverFormula => 'Report + revenus − dettes − dépenses − épargne + ajustements';

  @override
  String get budget_noCategories => 'Aucune catégorie de ce type.';

  @override
  String budget_sectionTitle(String type, int count) {
    return '$type ($count)';
  }

  @override
  String budget_sectionTotals(String planned, String real, String remaining) {
    return 'Prévu $planned · Réel $real · Restant $remaining';
  }

  @override
  String budget_percent(int percent) {
    return '$percent %';
  }

  @override
  String get transactions_add => 'Ajouter une opération';

  @override
  String transactions_addTo(String account) {
    return 'Ajouter une opération sur $account';
  }

  @override
  String get transactions_addTransfer => 'Ajouter un virement';

  @override
  String get transactions_edit => 'Modifier l’opération';

  @override
  String get transactions_delete => 'Supprimer l’opération';

  @override
  String get transactions_deleteConfirm => 'Supprimer cette opération ?';

  @override
  String get transactions_deleteTransferConfirm => 'Supprimer ce virement ? Les deux opérations seront supprimées.';

  @override
  String get transactions_created => 'Opération créée.';

  @override
  String get transactions_transferCreated => 'Virement créé.';

  @override
  String get transactions_updated => 'Opération mise à jour.';

  @override
  String get transactions_deleted => 'Opération supprimée.';

  @override
  String get transactions_unlock => 'Déverrouiller';

  @override
  String get transactions_unlocked => 'Opération déverrouillée.';

  @override
  String get transactions_locked => 'Rapprochée. Déverrouillez-la pour modifier le montant ou la date, ou pour la supprimer.';

  @override
  String get transactions_lockedNotice => 'Cette opération est rapprochée. Le montant et la date sont verrouillés.';

  @override
  String get transactions_noAccount => 'Créez d’abord un compte.';

  @override
  String get transactions_empty => 'Aucune opération.';

  @override
  String get transactions_noMatch => 'Aucune opération ne correspond aux filtres.';

  @override
  String get transactions_search => 'Rechercher des opérations';

  @override
  String get transactions_allYears => 'Toutes les années';

  @override
  String get transactions_allMonths => 'Tous les mois';

  @override
  String get transactions_allAccounts => 'Tous les comptes';

  @override
  String get transactions_allCategories => 'Toutes les catégories';

  @override
  String get transactions_balance => 'Solde';

  @override
  String transactions_unreconciled(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count à rapprocher',
      one: '1 à rapprocher',
      zero: 'Tout est rapproché',
    );
    return '$_temp0';
  }

  @override
  String transactions_reconciledThrough(String date) {
    return 'Rapproché jusqu’au $date';
  }

  @override
  String transactions_transferTo(String account) {
    return 'Virement vers $account';
  }

  @override
  String transactions_transferFrom(String account) {
    return 'Virement depuis $account';
  }

  @override
  String transactions_budgetMonth(String month) {
    return 'Budget $month';
  }

  @override
  String get accounts_add => 'Ajouter un compte';

  @override
  String get accounts_edit => 'Modifier le compte';

  @override
  String get accounts_delete => 'Supprimer le compte';

  @override
  String accounts_deleteConfirm(String name) {
    return 'Supprimer le compte « $name » ?';
  }

  @override
  String get accounts_archive => 'Archiver le compte';

  @override
  String accounts_archiveConfirm(String name) {
    return 'Archiver le compte « $name » ? Ses montants prévus après ce mois seront supprimés.';
  }

  @override
  String get accounts_restore => 'Restaurer le compte';

  @override
  String get accounts_archivedSection => 'Archivés';

  @override
  String get accounts_created => 'Compte créé.';

  @override
  String get accounts_updated => 'Compte mis à jour.';

  @override
  String get accounts_archived => 'Compte archivé.';

  @override
  String get accounts_restored => 'Compte restauré.';

  @override
  String get accounts_deleted => 'Compte supprimé.';

  @override
  String get accounts_reconcile => 'Rapprocher';

  @override
  String accounts_reconcileTitle(String name) {
    return 'Rapprocher $name';
  }

  @override
  String accounts_reconcileCurrent(String amount) {
    return 'Actuellement $amount';
  }

  @override
  String get accounts_reconcileStatement => 'Relevé';

  @override
  String get accounts_reconcileAccount => 'Compte';

  @override
  String get accounts_reconcileDifference => 'Écart';

  @override
  String get accounts_reconcileMismatch => 'Les soldes ne correspondent pas. Corrigez les opérations ou ajoutez un ajustement.';

  @override
  String get accounts_reconcileGain => 'L’écart compte comme un gain ou une perte. Enregistrez d’abord les virements manquants, ou ajoutez un ajustement.';

  @override
  String get accounts_addAdjustment => 'Ajouter un ajustement';

  @override
  String accounts_reconciled(String name, int count) {
    return '$name rapproché. Opérations verrouillées : $count.';
  }

  @override
  String accounts_reconciledAdjusted(String name, int count, String amount) {
    return '$name rapproché. Opérations verrouillées : $count. Ajustement ajouté : $amount.';
  }

  @override
  String get accounts_assetClasses => 'Classes d’actifs';

  @override
  String accounts_assetClassesTitle(String name) {
    return 'Classes d’actifs de $name';
  }

  @override
  String get accounts_assetClassesHint => 'Choisissez une ou plusieurs classes.';

  @override
  String accounts_assetClassesBalance(String balance) {
    return 'Solde : $balance';
  }

  @override
  String accounts_assetClassesLeft(String amount) {
    return 'Reste à répartir : $amount';
  }

  @override
  String accounts_assetClassesOver(String amount) {
    return 'Au-dessus du solde : $amount';
  }

  @override
  String get accounts_assetClassesMatch => 'Les montants correspondent au solde.';

  @override
  String get accounts_amountPerClass => 'Un montant par classe';

  @override
  String get accounts_performance => 'Performance';

  @override
  String accounts_performanceTitle(String name) {
    return 'Performance de $name';
  }

  @override
  String get accounts_performanceValue => 'Valeur';

  @override
  String get accounts_performancePutIn => 'Montant investi';

  @override
  String get accounts_performanceGain => 'Gain';

  @override
  String get accounts_performanceTransfers => 'Virements';

  @override
  String get accounts_onBudgetSection => 'Comptes courants';

  @override
  String get accounts_offBudgetSection => 'Placements';

  @override
  String accounts_sectionTitle(String group, int count) {
    return '$group ($count)';
  }

  @override
  String accounts_total(String amount) {
    return '$amount au total';
  }

  @override
  String get accounts_search => 'Rechercher des comptes';

  @override
  String get accounts_sortName => 'Trier par nom';

  @override
  String get accounts_sortBalance => 'Trier par solde';

  @override
  String get accounts_sortLastUsed => 'Trier par dernière utilisation';

  @override
  String get accounts_reconciledThroughLabel => 'Rapproché jusqu’au';

  @override
  String get accounts_unreconciledLabel => 'À rapprocher';

  @override
  String get accounts_lastImportedLabel => 'Dernier import';

  @override
  String accounts_closesOn(int day) {
    return 'Clôture le $day du mois';
  }

  @override
  String accounts_transactions(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count opérations',
      one: '1 opération',
      zero: 'Aucune opération',
    );
    return '$_temp0';
  }

  @override
  String accounts_lastUsed(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'utilisé il y a $days jours',
      one: 'utilisé hier',
      zero: 'utilisé aujourd’hui',
    );
    return '$_temp0';
  }

  @override
  String accounts_usage(String transactions, String lastUsed) {
    return '$transactions · $lastUsed';
  }

  @override
  String get categories_add => 'Ajouter une catégorie';

  @override
  String get categories_edit => 'Modifier la catégorie';

  @override
  String get categories_delete => 'Supprimer la catégorie';

  @override
  String categories_deleteConfirm(String name) {
    return 'Supprimer la catégorie « $name » ?';
  }

  @override
  String get categories_archive => 'Archiver la catégorie';

  @override
  String categories_archiveConfirm(String name) {
    return 'Archiver la catégorie « $name » ? Ses montants prévus après ce mois seront supprimés.';
  }

  @override
  String get categories_restore => 'Restaurer la catégorie';

  @override
  String get categories_archivedSection => 'Archivées';

  @override
  String categories_sectionTitle(String type, int count) {
    return '$type ($count)';
  }

  @override
  String get categories_search => 'Rechercher des catégories';

  @override
  String get categories_sortName => 'Trier par nom';

  @override
  String get categories_sortAverage => 'Trier par moyenne';

  @override
  String get categories_sortLastUsed => 'Trier par dernière utilisation';

  @override
  String get categories_monthlyAverageLabel => 'Moy. / mois';

  @override
  String get categories_yearToDateLabel => 'Cette année';

  @override
  String categories_transactions(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count opérations',
      one: '1 opération',
      zero: 'Aucune opération',
    );
    return '$_temp0';
  }

  @override
  String categories_lastUsed(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'utilisée il y a $days jours',
      one: 'utilisée hier',
      zero: 'utilisée aujourd’hui',
    );
    return '$_temp0';
  }

  @override
  String categories_usage(String transactions, String lastUsed) {
    return '$transactions · $lastUsed';
  }

  @override
  String categories_yearToDate(String amount) {
    return '$amount cette année';
  }

  @override
  String get categories_created => 'Catégorie créée.';

  @override
  String get categories_updated => 'Catégorie mise à jour.';

  @override
  String get categories_archived => 'Catégorie archivée.';

  @override
  String get categories_restored => 'Catégorie restaurée.';

  @override
  String get categories_deleted => 'Catégorie supprimée.';

  @override
  String get history_allSources => 'Tout le monde';

  @override
  String get history_allItems => 'Tout';

  @override
  String get history_today => 'Aujourd’hui';

  @override
  String get history_yesterday => 'Hier';

  @override
  String history_when(String day, String time) {
    return '$day à $time';
  }

  @override
  String get history_sourceUser => 'Vous';

  @override
  String get history_sourceAgent => 'Agent';

  @override
  String get history_tableAccounts => 'Compte';

  @override
  String get history_tableImportProfiles => 'Profil d’import';

  @override
  String get history_tableCategories => 'Catégorie';

  @override
  String get history_tablePlans => 'Prévision';

  @override
  String get history_tableTransactions => 'Opération';

  @override
  String get history_empty => 'Aucune modification pour l’instant.';

  @override
  String get history_discardTooltip => 'Abandonner cette modification et les plus récentes';

  @override
  String history_discardTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Abandonner $count modifications ?',
      one: 'Abandonner 1 modification ?',
    );
    return '$_temp0';
  }

  @override
  String get history_discardMessage => 'Cette modification et toutes les plus récentes seront perdues. Cette action est irréversible.';

  @override
  String get history_discardHidden => 'Certaines ne sont pas affichées dans la liste.';

  @override
  String get history_discardImported => 'Les opérations abandonnées qui viennent d’un fichier devront être importées à nouveau.';

  @override
  String get history_discardConfirm => 'Abandonner';

  @override
  String history_discardDone(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count modifications abandonnées.',
      one: '1 modification abandonnée.',
    );
    return '$_temp0';
  }

  @override
  String history_itemTitle(String item) {
    return 'Modifications de $item';
  }

  @override
  String login_hint(String name) {
    return 'Bon retour, $name.';
  }

  @override
  String get agentTokens_title => 'Jetons d’agent';

  @override
  String get agentTokens_intro => 'Les agents utilisent un jeton pour exécuter carbonado-cli. Leurs modifications sont enregistrées comme agent. Sur un autre appareil, synchronisez les deux avant d’utiliser un nouveau jeton ou après une révocation.';

  @override
  String get agentTokens_nameHint => 'Nom de l’agent';

  @override
  String get agentTokens_create => 'Créer';

  @override
  String get agentTokens_empty => 'Aucun jeton d’agent pour l’instant.';

  @override
  String get agentTokens_copyNow => 'Copiez le jeton maintenant. Il ne sera plus affiché.';

  @override
  String get agentTokens_copy => 'Copier le jeton';

  @override
  String get agentTokens_copied => 'Jeton copié.';

  @override
  String agentTokens_created(String created) {
    return 'Créé : $created';
  }

  @override
  String get agentTokens_revoke => 'Révoquer';

  @override
  String get agentTokens_revokeTitle => 'Révoquer le jeton ?';

  @override
  String agentTokens_revokeMessage(String name) {
    return '$name ne pourra plus utiliser carbonado-cli.';
  }

  @override
  String get nav_import => 'Importer un fichier';

  @override
  String get field_delimiter => 'Les colonnes sont séparées par';

  @override
  String get field_encoding => 'Lettres accentuées';

  @override
  String get field_transferAccount => 'Compte de virement';

  @override
  String get column_line => 'Ligne';

  @override
  String get column_content => 'Contenu';

  @override
  String get column_reason => 'Motif';

  @override
  String get column_date => 'Date';

  @override
  String get column_payee => 'Description';

  @override
  String get column_notes => 'Notes';

  @override
  String get column_amount => 'Montant';

  @override
  String get column_duplicates => 'Doublons';

  @override
  String get import_selectAccount => 'Choisir un compte';

  @override
  String get import_profile => 'Colonnes';

  @override
  String import_profileTitle(String account) {
    return 'Que contient le fichier de $account ?';
  }

  @override
  String get import_stage => 'Importer un CSV';

  @override
  String get import_noAccount => 'Créez d’abord un compte.';

  @override
  String get import_empty => 'Aucune ligne en attente. Importez un fichier CSV.';

  @override
  String import_rowCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count entrées',
      one: '1 entrée',
      zero: 'Aucune entrée',
    );
    return '$_temp0';
  }

  @override
  String import_staged(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count nouvelles lignes en attente.',
      one: '1 nouvelle ligne en attente.',
      zero: 'Aucune nouvelle ligne.',
    );
    return '$_temp0';
  }

  @override
  String import_alreadyImportedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count déjà importées, signalées dans la liste.',
      one: '1 déjà importée, signalée dans la liste.',
    );
    return '$_temp0';
  }

  @override
  String import_refreshedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count lignes déjà présentes dans la liste ont été mises à jour.',
      one: '1 ligne déjà présente dans la liste a été mise à jour.',
    );
    return '$_temp0';
  }

  @override
  String import_linesSkipped(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count lignes ne sont pas importées.',
      one: '1 ligne n’est pas importée.',
    );
    return '$_temp0';
  }

  @override
  String get import_link => 'Associer à l’opération existante';

  @override
  String get import_linked => 'Ligne associée à l’opération existante.';

  @override
  String get import_linkTitle => 'Associer à une opération';

  @override
  String get import_linkTransaction => 'Opération';

  @override
  String get import_linkChoose => 'Choisissez une opération.';

  @override
  String get import_linkHint => 'L’opération prend la date de cette ligne, et sa description et ses notes si elles sont vides. Une opération rapprochée ne change pas.';

  @override
  String import_linkOption(String date, String payee, String amount) {
    return '$date $payee $amount';
  }

  @override
  String get import_discard => 'Écarter';

  @override
  String get import_discardConfirm => 'Retirer cette ligne de la liste ? Elle reviendra si vous importez à nouveau le fichier.';

  @override
  String get import_discarded => 'Ligne écartée.';

  @override
  String import_discardDuplicates(int count) {
    return 'Écarter les doublons ($count)';
  }

  @override
  String get import_noCategory => 'Aucune catégorie';

  @override
  String get import_noTransfer => 'Pas un virement';

  @override
  String get import_noSample => 'Ce fichier est vide.';

  @override
  String get import_dateColumnRequired => 'Choisissez la colonne qui contient la date.';

  @override
  String get import_encodingUtf8 => 'Standard (UTF-8)';

  @override
  String get import_encodingLatin1 => 'Anciens fichiers (Latin-1)';

  @override
  String get field_numberFormat => 'Les nombres s’écrivent comme';

  @override
  String get import_profileIntro => 'Voici seulement les premières lignes de votre fichier, à titre d’exemple. Si une colonne est incorrecte, changez le menu au-dessus.';

  @override
  String import_previewExample(int shown, int count) {
    return 'Exemple avec les $shown premières opérations sur $count. Les $count seront importées.';
  }

  @override
  String import_importCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Importer les $count opérations',
      one: 'Importer 1 opération',
    );
    return '$_temp0';
  }

  @override
  String get import_columnIgnored => 'Ignorer';

  @override
  String get import_sectionCheck => 'Ce qui sera importé';

  @override
  String import_dateQuestion(String date) {
    return 'Quel jour est le $date ?';
  }

  @override
  String get import_swapSigns => 'Inverser les entrées et les sorties d’argent';

  @override
  String import_dateMeaning(String date) {
    return '$date signifie';
  }

  @override
  String get import_noSignQuestion => 'Ce fichier n’indique pas si l’argent est sorti ou entré. Ces montants sont :';

  @override
  String get import_moneyOut => 'Sortie d’argent';

  @override
  String get import_moneyIn => 'Entrée d’argent';

  @override
  String get import_fileOptions => 'Quelque chose semble incorrect ?';

  @override
  String get import_detectAgain => 'Détecter à nouveau';

  @override
  String get import_delimiterSemicolon => 'Point-virgule ( ; )';

  @override
  String get import_delimiterComma => 'Virgule ( , )';

  @override
  String get import_delimiterTab => 'Tabulation';

  @override
  String get import_delimiterBar => 'Barre ( | )';

  @override
  String get import_noReadableLine => 'Aucune ligne ne peut être lue ainsi. Vérifiez les colonnes de la date et du montant.';

  @override
  String get import_csvFiles => 'Fichiers CSV';

  @override
  String get import_allFiles => 'Tous les fichiers';

  @override
  String get import_saveAndImport => 'Enregistrer et importer';

  @override
  String get import_discardAll => 'Tout écarter';

  @override
  String import_discardAllConfirm(int count, String account) {
    return 'Retirer les $count lignes de $account de la liste ? Elles reviendront si vous importez à nouveau le fichier.';
  }

  @override
  String import_discardedAll(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count lignes écartées.',
      one: '1 ligne écartée.',
    );
    return '$_temp0';
  }

  @override
  String get import_amountColumnRequired => 'Choisissez au moins une colonne : montant, sortie ou entrée d’argent.';

  @override
  String get import_possibleDuplicate => 'Doublon possible';

  @override
  String import_duplicateOf(String date, String payee) {
    return '$date $payee';
  }

  @override
  String get column_suggestion => 'Suggestion';

  @override
  String import_suggestedTransfer(String account) {
    return 'Virement : $account';
  }

  @override
  String import_postSuggested(int count) {
    return 'Valider ($count)';
  }

  @override
  String get import_stageTooltip => 'Ajouter les lignes d’un fichier CSV à la liste';

  @override
  String get import_profileTooltip => 'Choisir les colonnes du fichier CSV : date, montant, bénéficiaire et notes';

  @override
  String get import_postSuggestedTooltip => 'Valider toutes les lignes avec une suggestion, sans les doublons';

  @override
  String get import_discardAllTooltip => 'Retirer toutes les lignes de la liste';

  @override
  String get import_postSuggestedTitle => 'Valider les suggestions';

  @override
  String import_postSuggestedConfirm(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Valider $count lignes avec leurs suggestions ?',
      one: 'Valider 1 ligne avec sa suggestion ?',
    );
    return '$_temp0 Les doublons possibles sont exclus.';
  }

  @override
  String import_postedSuggested(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count lignes validées.',
      one: '1 ligne validée.',
      zero: 'Aucune ligne validée.',
    );
    return '$_temp0';
  }

  @override
  String get import_post => 'Valider';

  @override
  String get import_postTitle => 'Valider l’opération';

  @override
  String get import_posted => 'Opération validée.';

  @override
  String get dashboard_year => 'Année';

  @override
  String get dashboard_yearTotals => 'Totaux de l’année';

  @override
  String dashboard_planned(String amount) {
    return 'Prévu $amount';
  }

  @override
  String get dashboard_monthlyTrend => 'Évolution mensuelle';

  @override
  String get dashboard_trendLegend => 'Les barres plus claires sont des mois prévus';

  @override
  String get dashboard_savingsRate => 'Taux d’épargne';

  @override
  String get dashboard_noIncome => 'Pas encore de revenus';

  @override
  String get dashboard_expenseCategories => 'Principales catégories de dépenses';

  @override
  String get dashboard_noExpenses => 'Aucune dépense cette année.';

  @override
  String get dashboard_overBudget => 'Budget dépassé';

  @override
  String get dashboard_noOverBudget => 'Aucune catégorie ne dépasse son budget.';

  @override
  String get dashboard_investmentGains => 'Gains des placements';

  @override
  String get dashboard_assetAllocation => 'Placements par classe d’actifs';

  @override
  String get dashboard_noAllocation => 'Aucun placement n’a de solde.';

  @override
  String get dashboard_netWorth => 'Patrimoine net';

  @override
  String get dashboard_netWorthLegend => 'Solde total à la fin de chaque mois';

  @override
  String get dashboard_attention => 'À vérifier';

  @override
  String get dashboard_stagedRows => 'Lignes d’import en attente';

  @override
  String dashboard_stagedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count lignes à valider',
      one: '1 ligne à valider',
    );
    return '$_temp0';
  }

  @override
  String get login_demo => 'Essayer la démo';

  @override
  String get demo_notice => 'Démo : vos modifications ne sont pas enregistrées.';

  @override
  String get demo_exit => 'Quitter la démo';

  @override
  String get login_password => 'Mot de passe';

  @override
  String get login_confirmPassword => 'Confirmer le mot de passe';

  @override
  String get login_newPassword => 'Nouveau mot de passe';

  @override
  String get login_forgotPassword => 'Mot de passe oublié ?';

  @override
  String get login_back => 'Retour';

  @override
  String get login_working => 'Veuillez patienter...';

  @override
  String get login_setup_hint => 'Créez un mot de passe pour protéger vos données.';

  @override
  String get login_setup_name => 'Votre nom';

  @override
  String get login_setup_button => 'Créer le mot de passe';

  @override
  String get login_setup_warning => 'Si vous oubliez le mot de passe et perdez le code de récupération, vos données ne pourront pas être récupérées.';

  @override
  String get login_recover_hint => 'Saisissez votre code de récupération et choisissez un nouveau mot de passe.';

  @override
  String get login_missingPassword_hint => 'Vos données sont ici, mais leur fichier de mot de passe manque. Saisissez votre code de récupération et choisissez un nouveau mot de passe, ou rejoignez les données de votre autre appareil.';

  @override
  String get login_recover_code => 'Code de récupération';

  @override
  String get login_recover_button => 'Définir le nouveau mot de passe';

  @override
  String get login_code_title => 'Votre code de récupération';

  @override
  String get login_code_hint => 'Conservez ce code. C’est le seul moyen de revenir si vous oubliez votre mot de passe.';

  @override
  String get login_code_copy => 'Copier';

  @override
  String get login_code_copied => 'Code de récupération copié.';

  @override
  String get login_code_save => 'Enregistrer';

  @override
  String get login_code_saved => 'Code de récupération enregistré.';

  @override
  String get login_code_saveFailed => 'Le fichier n’a pas pu être enregistré.';

  @override
  String login_code_fileContent(String code) {
    return 'Code de récupération Carbonado : $code';
  }

  @override
  String login_code_confirm(int count) {
    return 'Saisissez les $count derniers caractères du code';
  }

  @override
  String get disclaimer_title => 'Avertissement';

  @override
  String get disclaimer_open => 'Lire l’avertissement';

  @override
  String get disclaimer_purpose => 'Carbonado est un outil de suivi budgétaire personnel. Il ne fournit pas de conseils financiers, comptables ou fiscaux.';

  @override
  String get disclaimer_balances => 'Les montants affichés peuvent contenir des erreurs. Vérifiez vos soldes et vos transactions avec les relevés officiels de votre banque.';

  @override
  String get disclaimer_aiChat => 'Les réponses du chat IA peuvent être fausses. Vérifiez-les dans l’application.';

  @override
  String get disclaimer_responsibility => 'Vous êtes responsable de vos données, de vos sauvegardes et des décisions que vous prenez à partir de l’application.';

  @override
  String get disclaimer_agents => 'Vous êtes responsable des modifications faites par les agents IA et les scripts auxquels vous donnez un jeton.';

  @override
  String get disclaimer_recovery => 'Si vous perdez à la fois votre mot de passe et votre code de récupération, vos données ne peuvent pas être récupérées. Personne, y compris les auteurs, ne peut les déchiffrer ni réinitialiser l’accès. Conservez le code de récupération en lieu sûr.';

  @override
  String get disclaimer_warranty => 'Carbonado est fourni « en l’état », sans aucune garantie. Dans les limites permises par la loi, les auteurs ne sont pas responsables des pertes ou dommages liés à son utilisation. Consultez les articles 15 et 16 de la licence GNU General Public License v3.0.';

  @override
  String get recoveryCode_title => 'Code de récupération';

  @override
  String recoveryCode_made(String date) {
    return 'Votre code de récupération a été créé le $date.';
  }

  @override
  String get recoveryCode_hint => 'Un nouveau code remplace le code actuel. L’ancien code cesse de fonctionner ici tout de suite, et sur vos autres appareils après leur prochaine synchronisation.';

  @override
  String get recoveryCode_make => 'Créer un nouveau code';

  @override
  String get recoveryCode_saveButton => 'Enregistrer le nouveau code';

  @override
  String get recoveryCode_done => 'Nouveau code de récupération enregistré.';

  @override
  String get login_code_continue => 'Continuer';

  @override
  String get nav_sync => 'Synchronisation';

  @override
  String get sync_now => 'Synchroniser maintenant';

  @override
  String get sync_running => 'Synchronisation...';

  @override
  String get sync_cancelling => 'Annulation...';

  @override
  String sync_finished(int received, int sent) {
    return 'Synchronisation terminée : $received modifications reçues, $sent envoyées.';
  }

  @override
  String get sync_pending => 'Modifications à envoyer';

  @override
  String get sync_devicesWithChanges => 'Appareils avec des modifications';

  @override
  String get sync_device => 'Cet appareil';

  @override
  String get firstLaunch_title => 'Où voulez-vous conserver vos données ?';

  @override
  String get firstLaunch_hint => 'Pour l’instant, vos données sont uniquement sur cet appareil. Si vous perdez l’appareil ou désinstallez l’application, vous pouvez perdre vos données.';

  @override
  String get firstLaunch_choices => 'Choisissez une option';

  @override
  String get firstLaunch_oneDevice => 'Uniquement sur cet appareil';

  @override
  String get firstLaunch_oneDeviceHint => 'Enregistrez une sauvegarde chiffrée, par exemple sur une clé USB';

  @override
  String get firstLaunch_backup => 'Sauvegarder';

  @override
  String get firstLaunch_severalDevices => 'Sur plusieurs appareils';

  @override
  String get firstLaunch_severalDevicesHint => 'Synchronisez avec un service en ligne gratuit ou votre propre NAS';

  @override
  String get firstLaunch_sync => 'Configurer';

  @override
  String get firstLaunch_later => 'Plus tard';

  @override
  String get sync_account => 'Synchronisation entre appareils';

  @override
  String get sync_accountHint => 'Vos données sont chiffrées avant de quitter cet appareil.';

  @override
  String get sync_preset => 'Où voulez-vous conserver vos données ?';

  @override
  String get sync_address => 'Adresse du serveur';

  @override
  String get sync_user => 'Nom d’utilisateur';

  @override
  String get sync_password => 'Mot de passe';

  @override
  String get sync_certificate => 'Certificat approuvé';

  @override
  String get sync_saveAccount => 'Se connecter';

  @override
  String get sync_changeAccount => 'Modifier';

  @override
  String get sync_removeAccount => 'Supprimer';

  @override
  String get sync_removeAccountTitle => 'Arrêter la synchronisation de cet appareil ?';

  @override
  String get sync_removeAccountMessage => 'Cet appareil ne se synchronise plus. Les données sur le serveur et sur cet appareil sont conservées.';

  @override
  String get sync_accountRemoved => 'Cet appareil ne se synchronise plus.';

  @override
  String get sync_otherKey => 'Données d’un autre mot de passe';

  @override
  String get sync_otherKeyWarning => 'Ce serveur contient des données protégées par un autre mot de passe. Saisissez le mot de passe de votre autre appareil pour les rejoindre. Cet appareil utilisera ensuite ce mot de passe. Son mot de passe, son code de récupération et ses jetons d’agent actuels ne fonctionneront plus. Ses données sont conservées et envoyées à la prochaine synchronisation.';

  @override
  String get sync_otherKeyPassword => 'Mot de passe de votre autre appareil';

  @override
  String get sync_otherKeyDone => 'Cet appareil utilise maintenant le mot de passe de votre autre appareil.';

  @override
  String get backup_statusSaved => 'Sauvegardé';

  @override
  String get backup_statusUnsaved => 'Non sauvegardé';

  @override
  String get backup_statusNone => 'Aucune sauvegarde. Cliquez pour choisir où l’enregistrer.';

  @override
  String backup_statusMissing(String path) {
    return 'La dernière sauvegarde n’est plus à cet emplacement : $path. Cliquez pour choisir où en enregistrer une nouvelle.';
  }

  @override
  String backup_statusDate(String date) {
    return 'Dernière sauvegarde : $date. Cliquez pour mettre à jour le fichier.';
  }

  @override
  String get sync_statusSynced => 'Synchronisé';

  @override
  String get sync_statusUnsynced => 'Non synchronisé';

  @override
  String get sync_statusOff => 'Synchro inactive';

  @override
  String get sync_statusRejected => 'Connexion refusée';

  @override
  String get sync_statusRejectedDetails => 'Le serveur a refusé la connexion de synchronisation. Ouvrez Synchronisation pour mettre à jour le compte.';

  @override
  String get sync_statusUnreachable => 'Serveur injoignable';

  @override
  String get sync_statusUnreachableDetails => 'Le serveur n’a pas répondu. Les vérifications sont en pause jusqu’à une synchronisation réussie.';

  @override
  String sync_statusDetails(int pending, int devices) {
    return '$pending modifications à envoyer, $devices appareils avec des modifications';
  }

  @override
  String get certificate_title => 'Certificat non approuvé';

  @override
  String certificate_message(String fingerprint) {
    return 'Ce système n’approuve pas le certificat du serveur. Comparez son empreinte SHA-256 avec le certificat sur le serveur :\n\n$fingerprint';
  }

  @override
  String get certificate_trust => 'Approuver';

  @override
  String get sync_preset_koofr => 'Koofr (européen, gratuit, recommandé)';

  @override
  String get sync_preset_synology => 'NAS Synology';

  @override
  String get sync_preset_other => 'Autre serveur WebDAV';

  @override
  String get sync_koofrAccountTitle => '1. Créez un compte Koofr';

  @override
  String get sync_koofrAccountText => 'Koofr est un service de stockage en ligne. L’offre gratuite suffit. Vous avez déjà un compte ? Passez à l’étape 2.';

  @override
  String get sync_koofrAccountButton => 'Créer un compte';

  @override
  String get sync_koofrPasswordTitle => '2. Créez un mot de passe pour Carbonado';

  @override
  String get sync_koofrPasswordText => 'Dans Koofr, saisissez un nom, par exemple Carbonado, et générez le mot de passe. Copiez-le : ce n’est pas votre mot de passe Koofr.';

  @override
  String get sync_koofrPasswordButton => 'Ouvrir Koofr';

  @override
  String get sync_koofrEmail => 'E-mail Koofr';

  @override
  String get sync_koofrPassword => 'Mot de passe généré';

  @override
  String get sync_synologyHint => 'Installez d’abord le paquet WebDAV Server sur le NAS et activez HTTPS.';

  @override
  String get sync_nasAddress => 'Adresse du NAS';

  @override
  String get sync_nasAddressHint => '192.168.1.20';

  @override
  String get sync_sharedFolder => 'Dossier partagé';

  @override
  String get sync_otherHint => 'Saisissez l’adresse complète d’un dossier WebDAV. Si le serveur propose des mots de passe d’application, utilisez-en un. Avec http://, votre nom d’utilisateur et votre mot de passe ne sont pas chiffrés sur le réseau.';

  @override
  String get sync_connect => 'Connecter cet appareil';

  @override
  String get sync_connectHint => 'Vérifie le compte et lance la première synchronisation.';

  @override
  String get sync_koofrConnectHint => 'Crée le dossier carbonado dans Koofr et lance la première synchronisation.';

  @override
  String get sync_addressHint => 'L’endroit où vos données synchronisées sont conservées';

  @override
  String get sync_userHint => 'Utilisé pour se connecter au serveur';

  @override
  String get sync_passwordHint => 'Le mot de passe de cet utilisateur sur le serveur';

  @override
  String get sync_certificateHint => 'Vous avez choisi d’approuver ce certificat';

  @override
  String get sync_sharedFolderHint => 'Un dossier qui existe déjà sur le NAS';

  @override
  String get sync_koofrEmailHint => 'L’e-mail de votre compte Koofr';

  @override
  String get sync_koofrPasswordHint => 'Le mot de passe de l’étape 2';

  @override
  String get sync_manageAccount => 'Modifier ou supprimer';

  @override
  String get sync_manageAccountHint => 'La suppression arrête la synchronisation. Les données sur le serveur et sur cet appareil sont conservées.';

  @override
  String get sync_maintenance => 'Maintenance';

  @override
  String get sync_repairHint => 'Envoie ce que cet appareil a et que le serveur n’a pas. Utilisez-le après un changement de serveur.';

  @override
  String get sync_repairButton => 'Réparer';

  @override
  String get sync_checkHint => 'Télécharge tout et répare les fichiers endommagés. Utilisez-le quand un appareil signale des modifications illisibles.';

  @override
  String get sync_checkButton => 'Vérifier';

  @override
  String get sync_rebuildButton => 'Reconstruire';

  @override
  String get login_restore => 'Restaurer une sauvegarde';

  @override
  String get login_restore_hint => 'Choisissez le fichier de sauvegarde. Saisissez ensuite le mot de passe utilisé au moment de la sauvegarde, ou son code de récupération.';

  @override
  String get login_restore_choose => 'Choisir le fichier';

  @override
  String get login_restore_secret => 'Mot de passe ou code de récupération';

  @override
  String get login_restore_button => 'Restaurer';

  @override
  String get login_join => 'Rejoindre mes données existantes';

  @override
  String get login_join_hint => 'Choisissez où vos données sont conservées et saisissez le mot de passe utilisé sur votre autre appareil.';

  @override
  String get login_join_button => 'Rejoindre';

  @override
  String get sync_repair => 'Réparer le stockage';

  @override
  String get sync_check => 'Vérification complète';

  @override
  String sync_repairFinished(int checked, int uploaded) {
    return 'Réparation terminée : $checked blocs vérifiés, $uploaded envoyés.';
  }

  @override
  String sync_checkFinished(int checked, int uploaded, int notRepaired) {
    return 'Vérification terminée : $checked blocs vérifiés, $uploaded renvoyés, $notRepaired non réparés.';
  }

  @override
  String get sync_stepKeys => 'Vérification des clés';

  @override
  String get sync_stepHeads => 'Lecture du serveur';

  @override
  String get sync_stepDownload => 'Téléchargement des blocs';

  @override
  String get sync_stepUpload => 'Envoi des blocs';

  @override
  String get sync_stepRepair => 'Vérification des blocs sur le serveur';

  @override
  String get sync_stepCheck => 'Vérification de tous les blocs';

  @override
  String sync_progressCount(String step, int done, int total) {
    return '$step : $done sur $total';
  }

  @override
  String get sync_localHint => 'Reconstruit la base de données locale de cet appareil à partir des modifications enregistrées. Utilisez-le si les données de cet appareil semblent incorrectes.';

  @override
  String get sync_rebuild => 'Reconstruire la base de données locale';

  @override
  String get sync_rebuildNone => 'La base de données locale correspond aux modifications enregistrées. Rien à reconstruire.';

  @override
  String get sync_rebuildTitle => 'Remplacer la base de données locale ?';

  @override
  String sync_rebuildMessage(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count valeurs de la base de données locale diffèrent des modifications enregistrées.',
      one: '1 valeur de la base de données locale diffère des modifications enregistrées.',
    );
    return '$_temp0 Remplacer applique les valeurs des modifications.';
  }

  @override
  String get sync_rebuildConfirm => 'Remplacer';

  @override
  String get sync_rebuildDone => 'Base de données locale reconstruite.';

  @override
  String get nav_whatsNew => 'Nouveautés';

  @override
  String get whatsNew_newDatabase => 'La base de données a une nouvelle version. Mettez à jour l’application sur tous vos appareils.';

  @override
  String get whatsNew_v190ArchiveAccount => 'Archivez un compte que vous n’utilisez plus, quand son solde est de 0. Son historique est conservé et vous pouvez le restaurer plus tard.';

  @override
  String get whatsNew_v190DiscardChanges => 'Abandonnez vos dernières modifications, avant leur synchronisation, dans la page Historique.';

  @override
  String get whatsNew_v182Stores => 'L’application est maintenant disponible dans le Microsoft Store et le Snap Store.';

  @override
  String get whatsNew_v181MoneyColumns => 'Importez des fichiers CSV avec des colonnes Sortie d’argent et Entrée d’argent séparées.';

  @override
  String get whatsNew_v181Fees => 'Importez les frais d’un fichier CSV : choisissez Sortie d’argent pour la colonne des frais, à côté de la colonne Montant.';

  @override
  String get whatsNew_v181SkippedLines => 'La fenêtre Colonnes affiche les lignes qui ne sont pas importées, avec la raison.';

  @override
  String get whatsNew_v180AssetClasses => 'Choisissez les classes d’actifs de chaque placement, comme les actions, les obligations ou l’immobilier.';

  @override
  String get whatsNew_v180Dashboard => 'Le tableau de bord affiche le montant et le pourcentage de chaque classe d’actifs.';

  @override
  String get whatsNew_v180ImportDetection => 'La page Importer un fichier trouve les colonnes, le format des dates et le format des nombres d’un fichier CSV.';

  @override
  String get whatsNew_v180ImportPreview => 'La fenêtre Colonnes montre comment les opérations seront importées, et combien.';

  @override
  String get whatsNew_v180Reconcile => 'Quand vous rapprochez un compte, l’application affiche l’écart entre le relevé et le compte.';
}
