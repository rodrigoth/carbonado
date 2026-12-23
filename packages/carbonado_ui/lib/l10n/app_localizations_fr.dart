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
  String get settings_autoLogoff => 'Déconnexion automatique';

  @override
  String get settings_autoLogoffHint => 'Minutes sans utilisation avant que l’application se déconnecte. Utilisée uniquement sur cet appareil.';

  @override
  String get settings_autoLogoffMinutes => 'Minutes';

  @override
  String get settings_autoLogoffSaved => 'Déconnexion automatique enregistrée.';

  @override
  String get settings_ai => 'Chat IA';

  @override
  String settings_aiHint(String provider) {
    return 'Posez des questions sur votre budget. Chaque question est facturée par $provider sur votre clé, et les données du budget utiles à la réponse sont envoyées à $provider. Ces paramètres sont utilisés uniquement sur cet appareil.';
  }

  @override
  String get settings_aiProvider => 'Fournisseur';

  @override
  String settings_aiProviderOption(String provider, String retention) {
    return '$provider — $retention';
  }

  @override
  String get settings_aiProviderSaved => 'Fournisseur enregistré.';

  @override
  String get settings_aiZeroRetentionByDefault => 'aucune conservation des données par défaut';

  @override
  String get settings_aiZeroRetentionOnRequest => 'aucune conservation des données sur demande';

  @override
  String settings_aiRetentionWarning(String provider) {
    return '$provider conserve vos questions et les données du budget pendant 30 jours, sauf s’il a accepté une demande de non-conservation pour votre compte. Il peut aussi les utiliser pour entraîner ses modèles, sauf si vous le refusez dans votre compte $provider.';
  }

  @override
  String settings_aiPolicy(String date, String url) {
    return 'Politique de données vérifiée le $date : $url';
  }

  @override
  String settings_aiPrices(String url) {
    return 'Prix : $url';
  }

  @override
  String settings_aiKey(String provider) {
    return 'Clé API $provider (clé secrète)';
  }

  @override
  String get settings_aiKeyPresent => 'Une clé API est enregistrée.';

  @override
  String get settings_aiKeySaved => 'Clé API enregistrée.';

  @override
  String get settings_aiKeyRemove => 'Supprimer la clé';

  @override
  String get settings_aiKeyRemoveTitle => 'Supprimer la clé API';

  @override
  String settings_aiKeyRemoveMessage(String provider) {
    return 'Le chat ne fonctionnera plus avec $provider tant que vous n’ajouterez pas de clé. La clé reste active chez $provider.';
  }

  @override
  String get settings_aiKeyRemoved => 'Clé API supprimée.';

  @override
  String get settings_aiModel => 'Modèle';

  @override
  String settings_aiModelsDate(String date) {
    return 'Liste téléchargée le $date.';
  }

  @override
  String get settings_aiModelsEmpty => 'Actualisez la liste pour choisir un modèle.';

  @override
  String get settings_aiModelsRefresh => 'Actualiser la liste';

  @override
  String get settings_aiModelsRefreshed => 'Liste des modèles actualisée.';

  @override
  String get settings_aiModelSaved => 'Modèle enregistré.';

  @override
  String settings_aiLimitRange(String label, int min, int max) {
    return '$label ($min à $max)';
  }

  @override
  String get settings_aiLimitTransactions => 'Opérations par recherche';

  @override
  String get settings_aiLimitLookups => 'Recherches par question';

  @override
  String get settings_aiLimitRounds => 'Tours par question';

  @override
  String get settings_aiLimitSeconds => 'Secondes par question';

  @override
  String get settings_aiLimitsHint => 'Pour répondre, le modèle fait des recherches dans le budget, plusieurs fois si besoin. Des limites plus hautes peuvent coûter plus cher.';

  @override
  String settings_aiLimitInvalid(String label) {
    return 'Valeur non valide : $label. Aucune limite n’a été modifiée.';
  }

  @override
  String get settings_aiLimitsSaved => 'Limites enregistrées.';

  @override
  String get nav_aiChat => 'Chat IA';

  @override
  String get aiChat_new => 'Nouvelle conversation';

  @override
  String get aiChat_empty => 'Posez une question sur votre budget, par exemple : « Combien ai-je dépensé en courses ce mois-ci ? »';

  @override
  String aiChat_setup(String provider) {
    return 'Pour utiliser le chat, ajoutez une clé API $provider et choisissez un modèle dans les paramètres.';
  }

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
  String aiChat_tokens(String provider, int input, int cached, int output) {
    return 'Texte envoyé : $input tokens, dont $cached réutilisés d’un envoi précédent\nTexte reçu : $output tokens\n\nUn token est un petit morceau de texte. $provider facture au token.';
  }

  @override
  String aiChat_notice(String provider) {
    return 'Les données du budget utiles à la réponse sont envoyées à $provider. Le modèle peut seulement lire votre budget. Vérifiez ses réponses : il peut se tromper.';
  }

  @override
  String get changePassword_title => 'Changer le mot de passe';

  @override
  String get changePassword_current => 'Mot de passe actuel';

  @override
  String get changePassword_done => 'Mot de passe modifié.';

  @override
  String get history_tableBudgetSettings => 'Paramètre';

  @override
  String get history_tableInvestments => 'Placement';

  @override
  String get history_tableInvestmentAmounts => 'Montant de placement';

  @override
  String get appbar_dialog_logout_title => 'Confirmer la déconnexion';

  @override
  String get appbar_dialog_logout_message => 'Voulez-vous vraiment vous déconnecter ?';

  @override
  String get appbar_dialog_logout => 'Se déconnecter';

  @override
  String get login_close => 'Fermer';

  @override
  String get login_title => 'Carbonado';

  @override
  String get login_button_loggingIn => 'Déverrouillage...';

  @override
  String get login_button_login => 'Déverrouiller';

  @override
  String login_footer_copyright(int year) {
    return '© $year Carbonado';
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
  String get common_save => 'Enregistrer';

  @override
  String get common_edit => 'Modifier';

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
  String get column_over => 'Dépassement';

  @override
  String get column_progress => 'Progression';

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
  String get budget_startingBalances => 'Soldes initiaux';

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
  String get budget_leftover => 'Reste';

  @override
  String get budget_leftoverFormula => 'Report + soldes initiaux + revenus − dettes − dépenses − épargne + ajustements';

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
  String get accounts_created => 'Compte créé.';

  @override
  String get accounts_updated => 'Compte mis à jour.';

  @override
  String get accounts_deleted => 'Compte supprimé.';

  @override
  String get accounts_reconcile => 'Rapprocher';

  @override
  String accounts_reconcileTitle(String name) {
    return 'Rapprocher $name';
  }

  @override
  String accounts_reconcileMismatch(String statement, String account, String difference) {
    return 'Les soldes ne correspondent pas. Relevé $statement, compte $account, écart $difference. Corrigez les opérations ou ajoutez un ajustement.';
  }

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
  String get field_accountType => 'Type de compte';

  @override
  String get field_institution => 'Établissement';

  @override
  String get field_institutionHint => 'Par exemple Fortuneo';

  @override
  String get field_owner => 'Titulaire';

  @override
  String get field_openingDate => 'Date d’ouverture (premier versement)';

  @override
  String get field_priorDeposits => 'Versements faits avant Carbonado';

  @override
  String get field_priorDepositsHint => '0 s’il n’y en a pas';

  @override
  String get field_assetClass => 'Classe d’actifs';

  @override
  String get field_isin => 'Code ISIN (facultatif)';

  @override
  String get field_amountReceived => 'Combien avez-vous reçu ?';

  @override
  String get accountType_peaExplanation => 'Compte pour les actions et les ETF, avec moins d’impôt après 5 ans. Un retrait avant 5 ans entraîne en général sa clôture.';

  @override
  String get accountType_peaPmeExplanation => 'Comme un PEA, pour les actions de petites et moyennes entreprises.';

  @override
  String get accountType_ctoExplanation => 'Compte pour tous les types de placements, sans plafond de versement. Les gains sont imposés.';

  @override
  String get accountType_assuranceVieExplanation => 'Contrat d’épargne auprès d’un assureur. Vous pouvez retirer à tout moment, et l’impôt baisse après 8 ans.';

  @override
  String get accountType_livretExplanation => 'Compte d’épargne. L’argent est disponible à tout moment et ne baisse pas.';

  @override
  String get accountType_scpiExplanation => 'Parts d’immobilier locatif géré par une société. Elles versent des loyers, mais la vente peut prendre du temps.';

  @override
  String get holdings_open => 'Mettre à jour les montants';

  @override
  String holdings_title(String account) {
    return '$account : composition';
  }

  @override
  String holdings_summary(int count, String month) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count placements',
      one: '1 placement',
    );
    return '$_temp0 · $month';
  }

  @override
  String get holdings_none => 'Aucun placement';

  @override
  String get holdings_notEntered => 'aucun montant saisi';

  @override
  String get holdings_empty => 'Ajoutez le premier placement, par exemple un ETF ou un fonds.';

  @override
  String get holdings_column => 'Placement';

  @override
  String get holdings_riskColumn => 'Risque';

  @override
  String get holdings_add => 'Ajouter un placement';

  @override
  String get holdings_edit => 'Modifier le placement';

  @override
  String get holdings_sold => 'Vendu';

  @override
  String get holdings_showSold => 'Afficher les placements vendus';

  @override
  String get holdings_hideSold => 'Masquer les placements vendus';

  @override
  String get holdings_classRequired => 'Choisissez une classe d’actifs.';

  @override
  String holdings_currentBalance(String amount) {
    return 'Solde actuel : $amount';
  }

  @override
  String holdings_newBalance(String amount, String adjustment) {
    return 'Nouveau solde : $amount (ajustement $adjustment)';
  }

  @override
  String holdings_missing(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count placements n’ont pas de montant et comptent pour 0.',
      one: '1 placement n’a pas de montant et compte pour 0.',
    );
    return '$_temp0';
  }

  @override
  String get holdings_saved => 'Montants enregistrés.';

  @override
  String get holdings_delete => 'Supprimer le placement';

  @override
  String holdings_deleteConfirm(String name) {
    return 'Supprimer « $name » ? Tous ses montants passés sont effacés et le solde est recalculé.';
  }

  @override
  String get holdings_deleteSellHint => 'Si vous l’avez vendu, utilisez plutôt Vendre.';

  @override
  String get holdings_sell => 'Vendre';

  @override
  String holdings_sellTitle(String name) {
    return 'Vendre $name';
  }

  @override
  String get holdings_sellAll => 'Tout vendre';

  @override
  String holdings_sellHelp(String month) {
    return 'La vente est enregistrée en $month. L’argent va dans les liquidités de ce compte.';
  }

  @override
  String get holdings_discardTitle => 'Montants non enregistrés';

  @override
  String get holdings_discardMessage => 'Les montants saisis ne sont pas enregistrés. Continuer sans enregistrer ?';

  @override
  String get holdings_discard => 'Continuer sans enregistrer';

  @override
  String holdings_deposits(String deposits, String limit, String room) {
    return 'Versements : $deposits sur $limit, $room.';
  }

  @override
  String holdings_depositsShared(String deposits, String limit, String room, String own) {
    return 'Versements de vos comptes qui partagent ce plafond : $deposits sur $limit, $room. Sur ce compte : $own.';
  }

  @override
  String holdings_fiveYears(String opened, String date, String status) {
    return 'Ouvert le $opened. 5 ans le $date : $status.';
  }

  @override
  String get holdings_openingDateMissing => 'Indiquez la date d’ouverture dans la fiche du compte pour voir quand il atteint 5 ans.';

  @override
  String get holdings_depositsHelp => 'Seuls les virements depuis un autre compte comptent comme versements.';

  @override
  String get allocation_title => 'Répartition';

  @override
  String get allocation_empty => 'Pour voir comment votre argent est réparti, cliquez sur « Mettre à jour les montants » sur un compte du groupe Placements.';

  @override
  String get allocation_help => 'Seuls les montants saisis avec « Mettre à jour les montants » comptent ici. Un compte sans placement n’est pas compté.';

  @override
  String get allocation_amountColumn => 'Montant';

  @override
  String get allocation_shareColumn => 'Actuel';

  @override
  String get allocation_targetColumn => 'Cible';

  @override
  String get allocation_investColumn => 'À investir';

  @override
  String get allocation_accountColumn => 'Compte';

  @override
  String allocation_share(String percent) {
    return '$percent %';
  }

  @override
  String get allocation_targetMark => 'Le trait vertical sur chaque barre est votre cible.';

  @override
  String get allocation_setTarget => 'Définir une cible';

  @override
  String get allocation_editTarget => 'Modifier la cible';

  @override
  String get allocation_targetHelp => 'Choisissez la part de chaque classe d’actifs. Le total doit être de 100 %.';

  @override
  String allocation_targetTotal(int percent) {
    return 'Total : $percent %';
  }

  @override
  String get allocation_targetSaved => 'Cible enregistrée.';

  @override
  String get allocation_targetMissing => 'Définissez une cible pour voir comment répartir le prochain montant à investir.';

  @override
  String get allocation_investAmount => 'Montant à investir';

  @override
  String get allocation_investHelp => 'La colonne « À investir » montre la répartition qui vous rapproche de votre cible. Carbonado n’achète rien.';

  @override
  String get allocation_holdings => 'Où se trouve chaque placement';

  @override
  String get allocation_cushionMissing => 'Épargne de sécurité : il faut un compte de type Livret et un mois complet de dépenses.';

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
  String get field_delimiter => 'Séparateur de colonnes';

  @override
  String get field_encoding => 'Encodage';

  @override
  String get field_skipLines => 'Lignes d’en-tête à ignorer';

  @override
  String get field_dateColumn => 'Colonne de la date';

  @override
  String get field_dateFormat => 'Format de date';

  @override
  String get field_dateFormatHint => 'Ex. dd/MM/yyyy';

  @override
  String get field_amountColumn => 'Colonne du montant';

  @override
  String get field_amountColumnHint => 'Négatif pour une sortie d’argent';

  @override
  String get field_decimalSeparator => 'Séparateur décimal';

  @override
  String get field_invertSign => 'Inverser les montants';

  @override
  String get field_payeeColumns => 'Colonnes du bénéficiaire';

  @override
  String get field_notesColumns => 'Colonnes des notes';

  @override
  String get field_columnsHint => 'Ex. 2,3';

  @override
  String get field_transferAccount => 'Compte de virement';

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
  String get import_profile => 'Correspondance des colonnes';

  @override
  String import_profileTitle(String account) {
    return 'Correspondance des colonnes de $account';
  }

  @override
  String get import_profileSaved => 'Correspondance des colonnes enregistrée.';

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
      other: '$count lignes n’ont pas pu être lues.',
      one: '1 ligne n’a pas pu être lue.',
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
  String get import_noSample => 'Importez un fichier pour voir ses premières lignes ici.';

  @override
  String get import_dateColumnRequired => 'Indiquez la colonne de la date.';

  @override
  String get import_encodingUtf8 => 'UTF-8';

  @override
  String get import_encodingLatin1 => 'Latin-1';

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
  String get import_sectionFile => 'Fichier';

  @override
  String get import_sectionColumns => 'Colonnes';

  @override
  String get import_amountColumnRequired => 'Indiquez la colonne du montant.';

  @override
  String get import_possibleDuplicate => 'Doublon possible';

  @override
  String import_duplicateOf(String date, String payee) {
    return '$date $payee';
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
  String get login_missingPassword_hint => 'Vos données sont ici, mais leur fichier de mot de passe manque. Saisissez votre code de récupération et choisissez un nouveau mot de passe, ou rejoignez vos données depuis WebDAV.';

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
  String get sync_account => 'Compte WebDAV';

  @override
  String get sync_accountHint => 'Un dossier WebDAV accessible à tous vos appareils, par exemple sur Nextcloud ou un NAS. Utilisez un mot de passe d’application, pas votre mot de passe principal.';

  @override
  String get sync_preset => 'Fournisseur';

  @override
  String get sync_address => 'Adresse du serveur';

  @override
  String get sync_user => 'Nom d’utilisateur';

  @override
  String get sync_appPassword => 'Mot de passe d’application';

  @override
  String get sync_certificate => 'Certificat approuvé';

  @override
  String get sync_saveAccount => 'Enregistrer le compte';

  @override
  String get sync_accountSaved => 'Compte WebDAV enregistré.';

  @override
  String get sync_changeAccount => 'Modifier';

  @override
  String get sync_removeAccount => 'Supprimer';

  @override
  String get sync_removeAccountTitle => 'Supprimer le compte WebDAV ?';

  @override
  String get sync_removeAccountMessage => 'Cet appareil ne se synchronise plus. Les données sur le serveur et sur cet appareil sont conservées.';

  @override
  String get sync_accountRemoved => 'Compte WebDAV supprimé.';

  @override
  String get sync_otherKey => 'Données d’un autre mot de passe';

  @override
  String get sync_otherKeyWarning => 'Ce serveur contient des données protégées par un autre mot de passe. Saisissez le mot de passe de votre autre appareil pour les rejoindre. Cet appareil utilisera ensuite ce mot de passe. Son mot de passe, son code de récupération et ses jetons d’agent actuels ne fonctionneront plus. Ses données sont conservées et envoyées à la prochaine synchronisation.';

  @override
  String get sync_otherKeyPassword => 'Mot de passe de votre autre appareil';

  @override
  String get sync_otherKeyButton => 'Rejoindre ces données';

  @override
  String get sync_otherKeyDone => 'Cet appareil utilise maintenant le mot de passe de votre autre appareil.';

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
  String get sync_preset_nextcloud => 'Nextcloud';

  @override
  String get sync_preset_koofr => 'Koofr';

  @override
  String get sync_preset_kdrive => 'kDrive';

  @override
  String get sync_preset_pcloudEu => 'pCloud (Europe)';

  @override
  String get sync_preset_pcloudUs => 'pCloud (États-Unis)';

  @override
  String get sync_preset_synology => 'NAS Synology';

  @override
  String get login_join => 'Rejoindre mes données existantes';

  @override
  String get login_join_hint => 'Saisissez votre compte WebDAV et le mot de passe utilisé sur votre autre appareil.';

  @override
  String get login_join_button => 'Rejoindre';

  @override
  String get sync_server => 'Fichiers sur le serveur';

  @override
  String get sync_serverHint => 'Utilisez-les après un changement de serveur, ou quand un appareil signale des modifications illisibles. Réparer le stockage envoie ce que cet appareil a et que le serveur n’a pas. Vérification complète télécharge tout et répare les fichiers endommagés.';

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
  String get sync_local => 'Base de données locale';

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
}
