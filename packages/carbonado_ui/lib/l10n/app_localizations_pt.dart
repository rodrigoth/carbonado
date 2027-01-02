// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Portuguese (`pt`).
class AppLocalizationsPt extends AppLocalizations {
  AppLocalizationsPt([String locale = 'pt']) : super(locale);

  @override
  String get statusBar_version => 'Versão';

  @override
  String get nav_settings => 'Configurações';

  @override
  String get nav_groupApp => 'Aplicativo';

  @override
  String get settings_general => 'Geral';

  @override
  String get settings_security => 'Segurança e backup';

  @override
  String get settings_about => 'Sobre';

  @override
  String get settings_language => 'Idioma';

  @override
  String get settings_languageHint => 'Usado nos textos e valores. A linha de comando continua em inglês';

  @override
  String get settings_currency => 'Moeda';

  @override
  String get settings_currencyHint => 'Usada em todos os valores do budget';

  @override
  String settings_currencyChangeTitle(String currency) {
    return 'Alterar a moeda para $currency?';
  }

  @override
  String get settings_currencyChangeMessage => 'Somente o símbolo muda. Os valores não são convertidos: 100,00 continua 100,00.';

  @override
  String get settings_currencyChange => 'Alterar';

  @override
  String get settings_currencySaved => 'Moeda salva.';

  @override
  String get settings_importSuggestions => 'Sugestões de importação';

  @override
  String get settings_importSuggestionsHint => 'Sugere uma categoria com base em transações parecidas';

  @override
  String get settings_autoLogoff => 'Logoff automático';

  @override
  String settings_autoLogoffHint(int min, int max) {
    return 'Minutos sem uso ($min a $max)';
  }

  @override
  String get settings_backup => 'Backup';

  @override
  String get settings_backupHint => 'Um único arquivo criptografado';

  @override
  String get settings_backupSaved => 'Backup salvo.';

  @override
  String get settings_backupCheck => 'Verificação do backup';

  @override
  String get settings_backupCheckHint => 'Verifica se o último arquivo pode ser aberto';

  @override
  String get settings_backupVerify => 'Verificar';

  @override
  String get settings_backupVerified => 'O backup está em ordem.';

  @override
  String get settings_ai => 'Chat com IA';

  @override
  String get settings_aiHint => 'Qualquer provedor compatível com a OpenAI. As perguntas podem ser cobradas.';

  @override
  String get settings_aiProvider => 'Provedor';

  @override
  String get settings_aiProviderSaved => 'Provedor salvo.';

  @override
  String get settings_aiProviderAdd => 'Adicionar um provedor';

  @override
  String get settings_aiProviderEdit => 'Editar o provedor';

  @override
  String get settings_aiProviderPreset => 'Preencher com um provedor conhecido';

  @override
  String get settings_aiProviderName => 'Nome';

  @override
  String get settings_aiProviderUrl => 'URL base';

  @override
  String get settings_aiProviderUrlHint => 'Uma nova URL remove a chave de API e o modelo salvos.';

  @override
  String get settings_aiProviderRemoveTitle => 'Remover o provedor';

  @override
  String settings_aiProviderRemoveMessage(String provider) {
    return '$provider, sua chave de API e seu modelo são removidos deste dispositivo.';
  }

  @override
  String get settings_aiProviderRemoved => 'Provedor removido.';

  @override
  String get settings_aiKey => 'Chave de API';

  @override
  String get settings_aiKeyHint => 'Opcional para um servidor local';

  @override
  String get settings_aiKeyPresent => 'Salva';

  @override
  String get settings_aiKeySaved => 'Chave de API salva.';

  @override
  String get settings_aiKeyRemove => 'Remover a chave';

  @override
  String get settings_aiKeyRemoveTitle => 'Remover a chave de API';

  @override
  String settings_aiKeyRemoveMessage(String provider) {
    return '$provider pode recusar suas perguntas até você adicionar uma chave novamente. A chave continua ativa em $provider.';
  }

  @override
  String get settings_aiKeyRemoved => 'Chave de API removida.';

  @override
  String get settings_aiModel => 'Modelo';

  @override
  String settings_aiModelsDate(String date) {
    return 'Lista baixada em $date';
  }

  @override
  String get settings_aiModelsEmpty => 'Atualize a lista ou digite um nome';

  @override
  String get settings_aiModelsRefresh => 'Atualizar a lista';

  @override
  String get settings_aiModelsRefreshed => 'Lista de modelos atualizada.';

  @override
  String get settings_aiModelSaved => 'Modelo salvo.';

  @override
  String settings_aiLimitRange(int min, int max) {
    return '$min a $max';
  }

  @override
  String get settings_aiLimitTransactions => 'Transações por busca';

  @override
  String get settings_aiLimitTransactionsHint => 'Quantas transações a IA pode ler a cada busca no seu budget';

  @override
  String get settings_aiLimitLookups => 'Buscas por pergunta';

  @override
  String get settings_aiLimitLookupsHint => 'Quantas vezes a IA pode buscar no seu budget para responder';

  @override
  String get settings_aiLimitRounds => 'Etapas por pergunta';

  @override
  String get settings_aiLimitRoundsHint => 'Quantas vezes a IA pode pedir mais dados antes de responder';

  @override
  String get settings_aiLimitSeconds => 'Espera máxima';

  @override
  String get settings_aiLimitSecondsHint => 'Quantos segundos a IA tem para responder antes de a pergunta parar';

  @override
  String get nav_aiChat => 'Chat com IA';

  @override
  String get aiChat_new => 'Nova conversa';

  @override
  String get aiChat_empty => 'Faça uma pergunta sobre seu budget, por exemplo: “Quanto gastei com supermercado este mês?”';

  @override
  String get aiChat_setup => 'Para usar o chat, adicione um provedor de IA e escolha um modelo nas configurações.';

  @override
  String get aiChat_openSettings => 'Abrir as configurações';

  @override
  String get aiChat_question => 'Sua pergunta';

  @override
  String get aiChat_send => 'Enviar';

  @override
  String get aiChat_waiting => 'O modelo está consultando seu budget…';

  @override
  String get aiChat_usage => 'Uso desta resposta';

  @override
  String aiChat_tokens(int input, int cached, int output) {
    return 'Texto enviado: $input tokens, dos quais $cached reutilizados de um envio anterior\nTexto recebido: $output tokens\n\nUm token é um pequeno trecho de texto. Os provedores geralmente cobram por token.';
  }

  @override
  String get aiChat_notice => 'O modelo só pode ler seu budget. Verifique as respostas: ele pode errar.';

  @override
  String get aiChat_report => 'Denunciar conteúdo impróprio';

  @override
  String get aiChat_reportNotice => 'Abre a página de contato do Carbonado. As respostas vêm do provedor que você escolheu, não do Carbonado. Não inclua dados privados.';

  @override
  String get aiChat_reportUrl => 'https://carbonadobudget.org/pt/contact/';

  @override
  String get changePassword_title => 'Alterar senha';

  @override
  String get changePassword_current => 'Senha atual';

  @override
  String get changePassword_done => 'Senha alterada.';

  @override
  String get history_tableBudgetSettings => 'Configuração';

  @override
  String get appbar_dialog_logout_title => 'Confirmar saída';

  @override
  String get appbar_dialog_logout_message => 'Tem certeza de que deseja sair?';

  @override
  String get appbar_dialog_logout => 'Sair';

  @override
  String get login_close => 'Fechar';

  @override
  String get login_title => 'Carbonado Budget';

  @override
  String get login_button_loggingIn => 'Desbloqueando...';

  @override
  String get login_button_login => 'Desbloquear';

  @override
  String login_footer_copyright(int year) {
    return '© $year Carbonado Budget';
  }

  @override
  String get common_cancel => 'Cancelar';

  @override
  String get common_close => 'Fechar';

  @override
  String get nav_groupBudget => 'Budget';

  @override
  String get nav_groupManage => 'Gerenciar';

  @override
  String get nav_groupData => 'Dados';

  @override
  String get nav_dashboard => 'Painel';

  @override
  String get nav_budget => 'Budget mensal';

  @override
  String get nav_transactions => 'Transações';

  @override
  String get nav_accounts => 'Contas';

  @override
  String get nav_categories => 'Categorias';

  @override
  String get nav_history => 'Histórico';

  @override
  String counter_steps(String click, String rightClick, String ctrlRightClick) {
    return 'Clique: $click\nClique direito: $rightClick\nCtrl + clique direito: $ctrlRightClick';
  }

  @override
  String get common_save => 'Salvar';

  @override
  String get common_edit => 'Editar';

  @override
  String get common_archive => 'Arquivar';

  @override
  String get common_delete => 'Excluir';

  @override
  String get common_yes => 'Sim';

  @override
  String get common_no => 'Não';

  @override
  String get common_actionFailed => 'A ação falhou. Consulte o log para mais detalhes.';

  @override
  String get categoryType_income => 'Receita';

  @override
  String get categoryType_debt => 'Dívida';

  @override
  String get categoryType_expense => 'Despesa';

  @override
  String get categoryType_saving => 'Poupança';

  @override
  String get field_name => 'Nome';

  @override
  String get field_type => 'Tipo';

  @override
  String get field_recurrent => 'Copiar a previsão para o mês seguinte';

  @override
  String get field_initialBalance => 'Saldo inicial';

  @override
  String get field_startDate => 'Data de início';

  @override
  String get field_onBudget => 'Conta corrente';

  @override
  String get field_showInBudget => 'Mostrar no budget';

  @override
  String get field_closingDay => 'Dia de fechamento';

  @override
  String get field_closingDayHint => 'De 1 a 31, opcional';

  @override
  String get field_statementBalance => 'Saldo do extrato';

  @override
  String get field_statementDate => 'Data do extrato';

  @override
  String get field_amount => 'Valor';

  @override
  String get field_amountHint => 'Negativo é saída de dinheiro, ex.: -12,50';

  @override
  String get field_transferAmountHint => 'Valor positivo, ex.: 100,00';

  @override
  String get field_date => 'Data';

  @override
  String get field_category => 'Categoria';

  @override
  String get field_note => 'Nota';

  @override
  String get field_icon => 'Ícone';

  @override
  String get field_color => 'Cor';

  @override
  String get field_payee => 'Beneficiário';

  @override
  String get field_notes => 'Notas';

  @override
  String get field_budgetMonth => 'Mês do budget';

  @override
  String get field_budgetMonthHint => 'Conforme a data';

  @override
  String get field_budgetMonthPick => 'Escolher um mês';

  @override
  String get field_budgetMonthClear => 'Usar a data';

  @override
  String get monthPicker_previousYear => 'Ano anterior';

  @override
  String get monthPicker_nextYear => 'Próximo ano';

  @override
  String get field_from => 'Conta de origem';

  @override
  String get field_to => 'Conta de destino';

  @override
  String get column_recurrent => 'Recorrente';

  @override
  String get column_category => 'Categoria';

  @override
  String get column_planned => 'Previsto';

  @override
  String get column_real => 'Realizado';

  @override
  String get column_remaining => 'Restante';

  @override
  String get column_month => 'Mês';

  @override
  String get column_over => 'Excedente';

  @override
  String get column_progress => 'Progresso';

  @override
  String get column_assetClass => 'Classe de ativos';

  @override
  String get column_share => 'Parte';

  @override
  String get column_when => 'Quando';

  @override
  String get column_who => 'Quem';

  @override
  String get column_what => 'O quê';

  @override
  String get budget_previousMonth => 'Mês anterior';

  @override
  String get budget_nextMonth => 'Próximo mês';

  @override
  String get budget_copyPlans => 'Copiar as previsões do mês passado';

  @override
  String budget_plansCopied(int count) {
    return 'Previsões copiadas: $count.';
  }

  @override
  String get budget_carryIn => 'Saldo anterior';

  @override
  String get budget_income => 'Receitas';

  @override
  String get budget_debt => 'Dívidas';

  @override
  String get budget_expenses => 'Despesas';

  @override
  String get budget_savings => 'Poupança';

  @override
  String get budget_adjustments => 'Ajustes';

  @override
  String get budget_leftover => 'Saldo';

  @override
  String get budget_plannedLeftover => 'Saldo previsto';

  @override
  String get budget_leftoverFormula => 'Saldo anterior + receitas − dívidas − despesas − poupança + ajustes';

  @override
  String get budget_noCategories => 'Nenhuma categoria deste tipo.';

  @override
  String budget_sectionTitle(String type, int count) {
    return '$type ($count)';
  }

  @override
  String budget_sectionTotals(String planned, String real, String remaining) {
    return 'Previsto $planned · Realizado $real · Restante $remaining';
  }

  @override
  String budget_percent(int percent) {
    return '$percent%';
  }

  @override
  String get transactions_add => 'Adicionar transação';

  @override
  String transactions_addTo(String account) {
    return 'Adicionar transação em $account';
  }

  @override
  String get transactions_addTransfer => 'Adicionar transferência';

  @override
  String get transactions_edit => 'Editar transação';

  @override
  String get transactions_delete => 'Excluir transação';

  @override
  String get transactions_deleteConfirm => 'Excluir esta transação?';

  @override
  String get transactions_deleteTransferConfirm => 'Excluir esta transferência? Os dois lados serão excluídos.';

  @override
  String get transactions_created => 'Transação criada.';

  @override
  String get transactions_transferCreated => 'Transferência criada.';

  @override
  String get transactions_updated => 'Transação atualizada.';

  @override
  String get transactions_deleted => 'Transação excluída.';

  @override
  String get transactions_unlock => 'Desbloquear';

  @override
  String get transactions_unlocked => 'Transação desbloqueada.';

  @override
  String get transactions_locked => 'Conciliada. Desbloqueie-a para alterar o valor ou a data, ou para excluí-la.';

  @override
  String get transactions_lockedNotice => 'Esta transação está conciliada. O valor e a data estão bloqueados.';

  @override
  String get transactions_noAccount => 'Crie uma conta primeiro.';

  @override
  String get transactions_empty => 'Nenhuma transação.';

  @override
  String get transactions_noMatch => 'Nenhuma transação corresponde aos filtros.';

  @override
  String get transactions_search => 'Pesquisar transações';

  @override
  String get transactions_allYears => 'Todos os anos';

  @override
  String get transactions_allMonths => 'Todos os meses';

  @override
  String get transactions_allAccounts => 'Todas as contas';

  @override
  String get transactions_allCategories => 'Todas as categorias';

  @override
  String get transactions_balance => 'Saldo';

  @override
  String transactions_unreconciled(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count a conciliar',
      one: '1 a conciliar',
      zero: 'Tudo conciliado',
    );
    return '$_temp0';
  }

  @override
  String transactions_reconciledThrough(String date) {
    return 'Conciliada até $date';
  }

  @override
  String transactions_transferTo(String account) {
    return 'Transferência para $account';
  }

  @override
  String transactions_transferFrom(String account) {
    return 'Transferência de $account';
  }

  @override
  String transactions_budgetMonth(String month) {
    return 'Budget de $month';
  }

  @override
  String get accounts_add => 'Adicionar conta';

  @override
  String get accounts_edit => 'Editar conta';

  @override
  String get accounts_delete => 'Excluir conta';

  @override
  String accounts_deleteConfirm(String name) {
    return 'Excluir a conta “$name”?';
  }

  @override
  String get accounts_archive => 'Arquivar conta';

  @override
  String accounts_archiveConfirm(String name) {
    return 'Arquivar a conta “$name”? Os valores previstos depois deste mês serão removidos.';
  }

  @override
  String get accounts_restore => 'Restaurar conta';

  @override
  String get accounts_archivedSection => 'Arquivadas';

  @override
  String get accounts_created => 'Conta criada.';

  @override
  String get accounts_updated => 'Conta atualizada.';

  @override
  String get accounts_archived => 'Conta arquivada.';

  @override
  String get accounts_restored => 'Conta restaurada.';

  @override
  String get accounts_deleted => 'Conta excluída.';

  @override
  String get accounts_reconcile => 'Conciliar';

  @override
  String accounts_reconcileTitle(String name) {
    return 'Conciliar $name';
  }

  @override
  String accounts_reconcileCurrent(String amount) {
    return 'Atualmente $amount';
  }

  @override
  String get accounts_reconcileStatement => 'Extrato';

  @override
  String get accounts_reconcileAccount => 'Conta';

  @override
  String get accounts_reconcileDifference => 'Diferença';

  @override
  String get accounts_reconcileMismatch => 'Os saldos não coincidem. Corrija as transações ou adicione um ajuste.';

  @override
  String get accounts_reconcileGain => 'A diferença conta como um ganho ou uma perda. Registre primeiro as transferências que faltam, ou adicione um ajuste.';

  @override
  String get accounts_addAdjustment => 'Adicionar ajuste';

  @override
  String accounts_reconciled(String name, int count) {
    return '$name: conta conciliada. Transações bloqueadas: $count.';
  }

  @override
  String accounts_reconciledAdjusted(String name, int count, String amount) {
    return '$name: conta conciliada. Transações bloqueadas: $count. Ajuste adicionado: $amount.';
  }

  @override
  String get accounts_assetClasses => 'Classes de ativos';

  @override
  String accounts_assetClassesTitle(String name) {
    return 'Classes de ativos de $name';
  }

  @override
  String get accounts_assetClassesHint => 'Escolha uma ou mais classes.';

  @override
  String accounts_assetClassesBalance(String balance) {
    return 'Saldo: $balance';
  }

  @override
  String accounts_assetClassesLeft(String amount) {
    return 'Falta distribuir: $amount';
  }

  @override
  String accounts_assetClassesOver(String amount) {
    return 'Acima do saldo: $amount';
  }

  @override
  String get accounts_assetClassesMatch => 'Os valores correspondem ao saldo.';

  @override
  String get accounts_amountPerClass => 'Um valor por classe';

  @override
  String get accounts_performance => 'Desempenho';

  @override
  String accounts_performanceTitle(String name) {
    return 'Desempenho de $name';
  }

  @override
  String get accounts_performanceValue => 'Valor';

  @override
  String get accounts_performancePutIn => 'Total investido';

  @override
  String get accounts_performanceGain => 'Ganho';

  @override
  String get accounts_performanceTransfers => 'Transferências';

  @override
  String get accounts_onBudgetSection => 'Contas correntes';

  @override
  String get accounts_offBudgetSection => 'Investimentos';

  @override
  String accounts_sectionTitle(String group, int count) {
    return '$group ($count)';
  }

  @override
  String accounts_total(String amount) {
    return '$amount no total';
  }

  @override
  String get accounts_search => 'Pesquisar contas';

  @override
  String get accounts_sortName => 'Ordenar por nome';

  @override
  String get accounts_sortBalance => 'Ordenar por saldo';

  @override
  String get accounts_sortLastUsed => 'Ordenar por último uso';

  @override
  String get accounts_reconciledThroughLabel => 'Conciliada até';

  @override
  String get accounts_unreconciledLabel => 'A conciliar';

  @override
  String get accounts_lastImportedLabel => 'Última importação';

  @override
  String accounts_closesOn(int day) {
    return 'Fecha no dia $day';
  }

  @override
  String accounts_transactions(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count transações',
      one: '1 transação',
      zero: 'Nenhuma transação',
    );
    return '$_temp0';
  }

  @override
  String accounts_lastUsed(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'usada há $days dias',
      one: 'usada ontem',
      zero: 'usada hoje',
    );
    return '$_temp0';
  }

  @override
  String accounts_usage(String transactions, String lastUsed) {
    return '$transactions · $lastUsed';
  }

  @override
  String get categories_add => 'Adicionar categoria';

  @override
  String get categories_edit => 'Editar categoria';

  @override
  String get categories_delete => 'Excluir categoria';

  @override
  String categories_deleteConfirm(String name) {
    return 'Excluir a categoria “$name”?';
  }

  @override
  String get categories_archive => 'Arquivar categoria';

  @override
  String categories_archiveConfirm(String name) {
    return 'Arquivar a categoria “$name”? Os valores previstos depois deste mês serão removidos.';
  }

  @override
  String get categories_restore => 'Restaurar categoria';

  @override
  String get categories_archivedSection => 'Arquivadas';

  @override
  String categories_sectionTitle(String type, int count) {
    return '$type ($count)';
  }

  @override
  String get categories_search => 'Pesquisar categorias';

  @override
  String get categories_sortName => 'Ordenar por nome';

  @override
  String get categories_sortAverage => 'Ordenar por média';

  @override
  String get categories_sortLastUsed => 'Ordenar por último uso';

  @override
  String get categories_monthlyAverageLabel => 'Média / mês';

  @override
  String get categories_yearToDateLabel => 'Este ano';

  @override
  String categories_transactions(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count transações',
      one: '1 transação',
      zero: 'Nenhuma transação',
    );
    return '$_temp0';
  }

  @override
  String categories_lastUsed(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'usada há $days dias',
      one: 'usada ontem',
      zero: 'usada hoje',
    );
    return '$_temp0';
  }

  @override
  String categories_usage(String transactions, String lastUsed) {
    return '$transactions · $lastUsed';
  }

  @override
  String categories_yearToDate(String amount) {
    return '$amount este ano';
  }

  @override
  String get categories_created => 'Categoria criada.';

  @override
  String get categories_updated => 'Categoria atualizada.';

  @override
  String get categories_archived => 'Categoria arquivada.';

  @override
  String get categories_restored => 'Categoria restaurada.';

  @override
  String get categories_deleted => 'Categoria excluída.';

  @override
  String get history_allSources => 'Todos';

  @override
  String get history_allItems => 'Tudo';

  @override
  String get history_today => 'Hoje';

  @override
  String get history_yesterday => 'Ontem';

  @override
  String history_when(String day, String time) {
    return '$day, $time';
  }

  @override
  String get history_sourceUser => 'Você';

  @override
  String get history_sourceAgent => 'Agente';

  @override
  String get history_tableAccounts => 'Conta';

  @override
  String get history_tableImportProfiles => 'Correspondência de colunas';

  @override
  String get history_tableCategories => 'Categoria';

  @override
  String get history_tablePlans => 'Previsão';

  @override
  String get history_tableTransactions => 'Transação';

  @override
  String get history_empty => 'Nenhuma alteração ainda.';

  @override
  String get history_discardTooltip => 'Descartar esta alteração e as mais recentes';

  @override
  String history_discardTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Descartar $count alterações?',
      one: 'Descartar 1 alteração?',
    );
    return '$_temp0';
  }

  @override
  String get history_discardMessage => 'Esta alteração e todas as mais recentes serão perdidas. Esta ação não pode ser desfeita.';

  @override
  String get history_discardHidden => 'Algumas delas não aparecem na lista.';

  @override
  String get history_discardImported => 'As transações descartadas que vieram de um arquivo precisam ser importadas de novo.';

  @override
  String get history_discardConfirm => 'Descartar';

  @override
  String history_discardDone(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count alterações descartadas.',
      one: '1 alteração descartada.',
    );
    return '$_temp0';
  }

  @override
  String history_itemTitle(String item) {
    return 'Alterações de $item';
  }

  @override
  String login_hint(String name) {
    return 'Que bom ter você de volta, $name.';
  }

  @override
  String get agentTokens_title => 'Tokens de agente';

  @override
  String get agentTokens_intro => 'Os agentes usam um token para executar o carbonado-cli. As alterações deles são registradas como agente. Em outro dispositivo, sincronize os dois antes de usar um novo token ou depois de revogar um.';

  @override
  String get agentTokens_nameHint => 'Nome do agente';

  @override
  String get agentTokens_create => 'Criar';

  @override
  String get agentTokens_empty => 'Nenhum token de agente ainda.';

  @override
  String get agentTokens_copyNow => 'Copie o token agora. Ele não será mostrado novamente.';

  @override
  String get agentTokens_copy => 'Copiar token';

  @override
  String get agentTokens_copied => 'Token copiado.';

  @override
  String agentTokens_created(String created) {
    return 'Criado em $created';
  }

  @override
  String get agentTokens_revoke => 'Revogar';

  @override
  String get agentTokens_revokeTitle => 'Revogar o token?';

  @override
  String agentTokens_revokeMessage(String name) {
    return '$name não poderá mais usar o carbonado-cli.';
  }

  @override
  String get nav_import => 'Importar arquivo';

  @override
  String get field_delimiter => 'As colunas são separadas por';

  @override
  String get field_encoding => 'Letras com acento';

  @override
  String get field_transferAccount => 'Conta de transferência';

  @override
  String get column_line => 'Linha';

  @override
  String get column_content => 'Conteúdo';

  @override
  String get column_reason => 'Motivo';

  @override
  String get column_date => 'Data';

  @override
  String get column_payee => 'Descrição';

  @override
  String get column_notes => 'Notas';

  @override
  String get column_amount => 'Valor';

  @override
  String get column_duplicates => 'Duplicatas';

  @override
  String get import_selectAccount => 'Escolher uma conta';

  @override
  String get import_profile => 'Correspondência';

  @override
  String import_profileTitle(String account) {
    return 'O que há no arquivo de $account?';
  }

  @override
  String get import_stage => 'Importar CSV';

  @override
  String get import_noAccount => 'Crie uma conta primeiro.';

  @override
  String get import_empty => 'Nenhuma linha pendente. Importe um arquivo CSV.';

  @override
  String import_rowCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count linhas',
      one: '1 linha',
      zero: 'Nenhuma linha',
    );
    return '$_temp0';
  }

  @override
  String import_staged(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count novas linhas pendentes.',
      one: '1 nova linha pendente.',
      zero: 'Nenhuma linha nova.',
    );
    return '$_temp0';
  }

  @override
  String import_alreadyImportedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count já importadas, marcadas na lista.',
      one: '1 já importada, marcada na lista.',
    );
    return '$_temp0';
  }

  @override
  String import_refreshedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count linhas que já estavam na lista foram atualizadas.',
      one: '1 linha que já estava na lista foi atualizada.',
    );
    return '$_temp0';
  }

  @override
  String import_linesSkipped(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count linhas não são importadas.',
      one: '1 linha não é importada.',
    );
    return '$_temp0';
  }

  @override
  String get import_link => 'Vincular à transação existente';

  @override
  String get import_linked => 'Linha vinculada à transação existente.';

  @override
  String get import_linkTitle => 'Vincular a uma transação';

  @override
  String get import_linkTransaction => 'Transação';

  @override
  String get import_linkChoose => 'Escolha uma transação.';

  @override
  String get import_linkHint => 'A transação recebe a data desta linha, e também a descrição e as notas se estiverem vazias. Uma transação conciliada não muda.';

  @override
  String import_linkOption(String date, String payee, String amount) {
    return '$date $payee $amount';
  }

  @override
  String get import_discard => 'Descartar';

  @override
  String get import_discardConfirm => 'Remover esta linha da lista? Ela voltará se você importar o arquivo novamente.';

  @override
  String get import_discarded => 'Linha descartada.';

  @override
  String import_discardDuplicates(int count) {
    return 'Descartar duplicatas ($count)';
  }

  @override
  String get import_noCategory => 'Sem categoria';

  @override
  String get import_noTransfer => 'Não é uma transferência';

  @override
  String get import_noSample => 'Este arquivo está vazio.';

  @override
  String get import_dateColumnRequired => 'Escolha a coluna que tem a data.';

  @override
  String get import_encodingUtf8 => 'Padrão (UTF-8)';

  @override
  String get import_encodingLatin1 => 'Arquivos antigos (Latin-1)';

  @override
  String get field_numberFormat => 'Os números são escritos como';

  @override
  String get import_profileIntro => 'Estas são apenas as primeiras linhas do seu arquivo, como exemplo. Se uma coluna estiver errada, mude o menu acima dela.';

  @override
  String import_previewExample(int shown, int count) {
    return 'Exemplo com as primeiras $shown de $count transações. Todas as $count serão importadas.';
  }

  @override
  String import_importCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Importar todas as $count transações',
      one: 'Importar 1 transação',
    );
    return '$_temp0';
  }

  @override
  String get import_columnIgnored => 'Ignorar';

  @override
  String get import_sectionCheck => 'Como será importado';

  @override
  String import_dateQuestion(String date) {
    return 'Que dia é $date?';
  }

  @override
  String get import_swapSigns => 'Trocar entradas e saídas';

  @override
  String import_dateMeaning(String date) {
    return '$date significa';
  }

  @override
  String get import_noSignQuestion => 'Este arquivo não diz se o dinheiro saiu ou entrou. Estes valores são:';

  @override
  String get import_moneyOut => 'Saída';

  @override
  String get import_moneyIn => 'Entrada';

  @override
  String get import_fileOptions => 'Algo parece errado?';

  @override
  String get import_detectAgain => 'Detectar novamente';

  @override
  String get import_delimiterSemicolon => 'Ponto e vírgula ( ; )';

  @override
  String get import_delimiterComma => 'Vírgula ( , )';

  @override
  String get import_delimiterTab => 'Tabulação';

  @override
  String get import_delimiterBar => 'Barra ( | )';

  @override
  String get import_noReadableLine => 'Nenhuma linha pode ser lida assim. Confira as colunas da data e do valor.';

  @override
  String get import_csvFiles => 'Arquivos CSV';

  @override
  String get import_allFiles => 'Todos os arquivos';

  @override
  String get import_saveAndImport => 'Salvar e importar';

  @override
  String get import_discardAll => 'Descartar tudo';

  @override
  String import_discardAllConfirm(int count, String account) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Remover todas as $count linhas de $account da lista? Elas voltarão se você importar o arquivo novamente.',
      one: 'Remover a única linha de $account da lista? Ela voltará se você importar o arquivo novamente.',
    );
    return '$_temp0';
  }

  @override
  String import_discardedAll(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count linhas descartadas.',
      one: '1 linha descartada.',
    );
    return '$_temp0';
  }

  @override
  String get import_amountColumnRequired => 'Escolha pelo menos uma coluna: valor, saída ou entrada.';

  @override
  String get import_possibleDuplicate => 'Possível duplicata';

  @override
  String import_duplicateOf(String date, String payee) {
    return '$date $payee';
  }

  @override
  String get column_suggestion => 'Sugestão';

  @override
  String import_suggestedTransfer(String account) {
    return 'Transferência: $account';
  }

  @override
  String import_postSuggested(int count) {
    return 'Aplicar ($count)';
  }

  @override
  String get import_stageTooltip => 'Adicionar as linhas de um arquivo CSV à lista';

  @override
  String get import_profileTooltip => 'Escolher as colunas do arquivo CSV: data, valor, beneficiário e notas';

  @override
  String get import_postSuggestedTooltip => 'Aplicar todas as sugestões, sem as duplicadas';

  @override
  String get import_discardAllTooltip => 'Remover todas as linhas da lista';

  @override
  String get import_postSuggestedTitle => 'Aplicar sugestões';

  @override
  String import_postSuggestedConfirm(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Aplicar as sugestões a $count linhas?',
      one: 'Aplicar a sugestão a 1 linha?',
    );
    return '$_temp0 As possíveis duplicatas ficam de fora.';
  }

  @override
  String import_postedSuggested(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count linhas lançadas.',
      one: '1 linha lançada.',
      zero: 'Nenhuma linha lançada.',
    );
    return '$_temp0';
  }

  @override
  String get import_post => 'Lançar';

  @override
  String get import_postTitle => 'Lançar transação';

  @override
  String get import_posted => 'Transação lançada.';

  @override
  String get dashboard_year => 'Ano';

  @override
  String get dashboard_yearTotals => 'Totais do ano';

  @override
  String dashboard_planned(String amount) {
    return 'Previsto $amount';
  }

  @override
  String get dashboard_monthlyTrend => 'Evolução mensal';

  @override
  String get dashboard_trendLegend => 'As barras mais claras são meses previstos';

  @override
  String get dashboard_savingsRate => 'Taxa de poupança';

  @override
  String get dashboard_noIncome => 'Nenhuma receita ainda';

  @override
  String get dashboard_expenseCategories => 'Principais categorias de despesas';

  @override
  String get dashboard_noExpenses => 'Nenhuma despesa este ano.';

  @override
  String get dashboard_overBudget => 'Acima do budget';

  @override
  String get dashboard_noOverBudget => 'Nenhuma categoria está acima do budget.';

  @override
  String get dashboard_investmentGains => 'Ganhos dos investimentos';

  @override
  String get dashboard_assetAllocation => 'Investimentos por classe de ativos';

  @override
  String get dashboard_noAllocation => 'Nenhum investimento tem saldo.';

  @override
  String get dashboard_netWorth => 'Patrimônio líquido';

  @override
  String get dashboard_netWorthLegend => 'Saldo total no fim de cada mês';

  @override
  String get dashboard_attention => 'Requer atenção';

  @override
  String get dashboard_stagedRows => 'Linhas de importação pendentes';

  @override
  String dashboard_stagedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count linhas a lançar',
      one: '1 linha a lançar',
    );
    return '$_temp0';
  }

  @override
  String get login_demo => 'Experimentar a demonstração';

  @override
  String get demo_notice => 'Demonstração: suas alterações não são salvas.';

  @override
  String get demo_exit => 'Sair da demonstração';

  @override
  String get login_password => 'Senha';

  @override
  String get login_confirmPassword => 'Confirmar senha';

  @override
  String get login_newPassword => 'Nova senha';

  @override
  String get login_forgotPassword => 'Esqueceu a senha?';

  @override
  String get login_back => 'Voltar';

  @override
  String get login_working => 'Aguarde...';

  @override
  String get login_setup_hint => 'Crie uma senha para proteger seus dados.';

  @override
  String get login_setup_name => 'Seu nome';

  @override
  String get login_setup_button => 'Criar senha';

  @override
  String get login_setup_warning => 'Se você esquecer a senha e perder o código de recuperação, não será possível recuperar seus dados.';

  @override
  String get login_recover_hint => 'Digite seu código de recuperação e escolha uma nova senha.';

  @override
  String get login_missingPassword_hint => 'Seus dados estão aqui, mas o arquivo de senha está faltando. Digite seu código de recuperação e escolha uma nova senha ou acesse os dados do seu outro dispositivo.';

  @override
  String get login_recover_code => 'Código de recuperação';

  @override
  String get login_recover_button => 'Definir nova senha';

  @override
  String get login_code_title => 'Seu código de recuperação';

  @override
  String get login_code_hint => 'Guarde este código. Ele é a única forma de recuperar o acesso se você esquecer a senha.';

  @override
  String get login_code_copy => 'Copiar';

  @override
  String get login_code_copied => 'Código de recuperação copiado.';

  @override
  String get login_code_save => 'Salvar';

  @override
  String get login_code_saved => 'Código de recuperação salvo.';

  @override
  String get login_code_saveFailed => 'Não foi possível salvar o arquivo.';

  @override
  String login_code_fileContent(String code) {
    return 'Código de recuperação do Carbonado: $code';
  }

  @override
  String login_code_confirm(int count) {
    return 'Digite os últimos $count caracteres do código';
  }

  @override
  String get disclaimer_title => 'Aviso legal';

  @override
  String get disclaimer_open => 'Ler o aviso legal';

  @override
  String get disclaimer_purpose => 'O Carbonado é uma ferramenta de budget pessoal. Ele não oferece consultoria financeira, contábil ou tributária.';

  @override
  String get disclaimer_balances => 'Os valores mostrados podem conter erros. Confira seus saldos e transações com os extratos oficiais do seu banco.';

  @override
  String get disclaimer_aiChat => 'As respostas do chat com IA podem estar erradas. Confira-as no aplicativo.';

  @override
  String get disclaimer_responsibility => 'Você é responsável pelos seus dados, pelos seus backups e pelas decisões que toma com base no aplicativo.';

  @override
  String get disclaimer_agents => 'Você é responsável pelas alterações feitas pelos agentes de IA e scripts aos quais fornece um token.';

  @override
  String get disclaimer_recovery => 'Se você perder a senha e o código de recuperação, não será possível recuperar seus dados. Ninguém, nem mesmo os autores, pode descriptografá-los ou redefinir o acesso. Guarde o código de recuperação em um lugar seguro.';

  @override
  String get disclaimer_warranty => 'O Carbonado é fornecido “no estado em que se encontra”, sem nenhuma garantia. Na medida permitida por lei, os autores não se responsabilizam por perdas ou danos relacionados ao seu uso. Consulte as seções 15 e 16 da GNU General Public License v3.0.';

  @override
  String get recoveryCode_title => 'Código de recuperação';

  @override
  String recoveryCode_made(String date) {
    return 'Seu código de recuperação foi criado em $date.';
  }

  @override
  String get recoveryCode_hint => 'Um novo código substitui o atual. O código antigo deixa de funcionar aqui agora e, nos seus outros dispositivos, após a próxima sincronização.';

  @override
  String get recoveryCode_make => 'Criar um novo código';

  @override
  String get recoveryCode_saveButton => 'Salvar o novo código';

  @override
  String get recoveryCode_done => 'Novo código de recuperação salvo.';

  @override
  String get login_code_continue => 'Continuar';

  @override
  String get nav_sync => 'Sincronização';

  @override
  String get sync_now => 'Sincronizar agora';

  @override
  String get sync_running => 'Sincronizando...';

  @override
  String get sync_cancelling => 'Cancelando...';

  @override
  String sync_finished(int received, int sent) {
    return 'Sincronização concluída. Alterações recebidas: $received. Alterações enviadas: $sent.';
  }

  @override
  String get sync_pending => 'Alterações a enviar';

  @override
  String get sync_devicesWithChanges => 'Dispositivos com alterações';

  @override
  String get sync_device => 'Este dispositivo';

  @override
  String get firstLaunch_title => 'Onde você quer guardar seus dados?';

  @override
  String get firstLaunch_hint => 'Por enquanto, seus dados estão só neste dispositivo. Se você perder o dispositivo ou desinstalar o aplicativo, pode perder seus dados.';

  @override
  String get firstLaunch_choices => 'Escolha uma opção';

  @override
  String get firstLaunch_oneDevice => 'Só neste dispositivo';

  @override
  String get firstLaunch_oneDeviceHint => 'Salve um backup criptografado, por exemplo em um pen drive';

  @override
  String get firstLaunch_backup => 'Salvar backup';

  @override
  String get firstLaunch_severalDevices => 'Em vários dispositivos';

  @override
  String get firstLaunch_severalDevicesHint => 'Sincronize com um serviço on-line gratuito ou com seu próprio NAS';

  @override
  String get firstLaunch_sync => 'Configurar';

  @override
  String get firstLaunch_later => 'Mais tarde';

  @override
  String get sync_account => 'Sincronização entre dispositivos';

  @override
  String get sync_accountHint => 'Seus dados são criptografados antes de sair deste dispositivo.';

  @override
  String get sync_preset => 'Onde você quer guardar seus dados?';

  @override
  String get sync_address => 'Endereço do servidor';

  @override
  String get sync_user => 'Nome de usuário';

  @override
  String get sync_password => 'Senha';

  @override
  String get sync_certificate => 'Certificado confiável';

  @override
  String get sync_saveAccount => 'Conectar';

  @override
  String get sync_changeAccount => 'Alterar';

  @override
  String get sync_removeAccount => 'Remover';

  @override
  String get sync_removeAccountTitle => 'Parar de sincronizar este dispositivo?';

  @override
  String get sync_removeAccountMessage => 'Este dispositivo deixa de sincronizar. Os dados no servidor e neste dispositivo são mantidos.';

  @override
  String get sync_accountRemoved => 'Este dispositivo não sincroniza mais.';

  @override
  String get sync_otherKey => 'Dados de outra senha';

  @override
  String get sync_otherKeyWarning => 'Este servidor contém dados protegidos por outra senha. Digite a senha do seu outro dispositivo para acessá-los. Este dispositivo passará a usar essa senha. A senha, o código de recuperação e os tokens de agente atuais dele deixarão de funcionar. Os dados dele são mantidos e enviados na próxima sincronização.';

  @override
  String get sync_otherKeyPassword => 'Senha do seu outro dispositivo';

  @override
  String get sync_otherKeyDone => 'Este dispositivo agora usa a senha do seu outro dispositivo.';

  @override
  String get backup_statusSaved => 'Backup em dia';

  @override
  String get backup_statusUnsaved => 'Backup pendente';

  @override
  String get backup_statusNone => 'Nenhum backup ainda. Clique para escolher onde salvar.';

  @override
  String backup_statusMissing(String path) {
    return 'O último backup não está mais em $path. Clique para escolher onde salvar um novo.';
  }

  @override
  String backup_statusDate(String date) {
    return 'Último backup: $date. Clique para atualizar o arquivo.';
  }

  @override
  String get sync_statusSynced => 'Sincronizado';

  @override
  String get sync_statusUnsynced => 'Não sincronizado';

  @override
  String get sync_statusOff => 'Sincronização desativada';

  @override
  String get sync_statusRejected => 'Acesso recusado';

  @override
  String get sync_statusRejectedDetails => 'O servidor recusou o acesso da sincronização. Abra Sincronização para atualizar a conta.';

  @override
  String get sync_statusUnreachable => 'Servidor inacessível';

  @override
  String get sync_statusUnreachableDetails => 'O servidor não respondeu. As verificações ficam pausadas até uma sincronização ser concluída.';

  @override
  String sync_statusDetails(int pending, int devices) {
    return 'Alterações a enviar: $pending. Dispositivos com alterações: $devices.';
  }

  @override
  String get certificate_title => 'Certificado não confiável';

  @override
  String certificate_message(String fingerprint) {
    return 'Este sistema não confia no certificado do servidor. Compare a impressão digital SHA-256 dele com o certificado no servidor:\n\n$fingerprint';
  }

  @override
  String get certificate_trust => 'Confiar';

  @override
  String get sync_preset_koofr => 'Koofr (europeu, gratuito, recomendado)';

  @override
  String get sync_preset_synology => 'NAS Synology';

  @override
  String get sync_preset_other => 'Outro servidor WebDAV';

  @override
  String get sync_koofrAccountTitle => '1. Crie uma conta no Koofr';

  @override
  String get sync_koofrAccountText => 'O Koofr é um serviço de armazenamento on-line. O plano gratuito é suficiente. Já tem uma conta? Vá para a etapa 2.';

  @override
  String get sync_koofrAccountButton => 'Criar conta';

  @override
  String get sync_koofrPasswordTitle => '2. Crie uma senha para o Carbonado';

  @override
  String get sync_koofrPasswordText => 'No Koofr, digite um nome, por exemplo Carbonado, e gere a senha. Copie-a: ela não é a sua senha do Koofr.';

  @override
  String get sync_koofrPasswordButton => 'Abrir o Koofr';

  @override
  String get sync_koofrEmail => 'E-mail do Koofr';

  @override
  String get sync_koofrPassword => 'Senha gerada';

  @override
  String get sync_synologyHint => 'Primeiro, instale o pacote WebDAV Server no NAS e ative o HTTPS.';

  @override
  String get sync_nasAddress => 'Endereço do NAS';

  @override
  String get sync_nasAddressHint => '192.168.1.20';

  @override
  String get sync_sharedFolder => 'Pasta compartilhada';

  @override
  String get sync_otherHint => 'Digite o endereço completo de uma pasta WebDAV. Se o servidor tiver senhas de aplicativo, use uma. Com http://, seu nome de usuário e sua senha não são criptografados na rede.';

  @override
  String get sync_connect => 'Conectar este dispositivo';

  @override
  String get sync_connectHint => 'Verifica a conta e inicia a primeira sincronização.';

  @override
  String get sync_koofrConnectHint => 'Cria a pasta carbonado no Koofr e inicia a primeira sincronização.';

  @override
  String get sync_addressHint => 'Onde seus dados sincronizados ficam guardados';

  @override
  String get sync_userHint => 'Usado para entrar no servidor';

  @override
  String get sync_passwordHint => 'A senha deste usuário no servidor';

  @override
  String get sync_certificateHint => 'Você escolheu confiar neste certificado';

  @override
  String get sync_sharedFolderHint => 'Uma pasta que já existe no NAS';

  @override
  String get sync_koofrEmailHint => 'O e-mail da sua conta do Koofr';

  @override
  String get sync_koofrPasswordHint => 'A senha da etapa 2';

  @override
  String get sync_manageAccount => 'Alterar ou remover';

  @override
  String get sync_manageAccountHint => 'Remover interrompe a sincronização. Os dados no servidor e neste dispositivo são mantidos.';

  @override
  String get sync_maintenance => 'Manutenção';

  @override
  String get sync_repairHint => 'Envia o que este dispositivo tem e que falta no servidor. Use após mudar de servidor.';

  @override
  String get sync_repairButton => 'Reparar';

  @override
  String get sync_checkHint => 'Baixa tudo e repara os arquivos danificados. Use quando um dispositivo informar alterações que não puderam ser lidas.';

  @override
  String get sync_checkButton => 'Verificar';

  @override
  String get sync_rebuildButton => 'Reconstruir';

  @override
  String get login_restore => 'Restaurar um backup';

  @override
  String get login_restore_hint => 'Escolha o arquivo de backup. Depois digite a senha usada no momento do backup ou o código de recuperação dele.';

  @override
  String get login_restore_choose => 'Escolher o arquivo';

  @override
  String get login_restore_secret => 'Senha ou código de recuperação';

  @override
  String get login_restore_button => 'Restaurar';

  @override
  String get login_join => 'Acessar meus dados existentes';

  @override
  String get login_join_hint => 'Escolha onde seus dados estão guardados e digite a senha que você usa no seu outro dispositivo.';

  @override
  String get login_join_button => 'Acessar';

  @override
  String get sync_repair => 'Reparar armazenamento';

  @override
  String get sync_check => 'Verificação completa';

  @override
  String sync_repairFinished(int checked, int uploaded) {
    return 'Reparo concluído. Blocos verificados: $checked. Blocos enviados: $uploaded.';
  }

  @override
  String sync_checkFinished(int checked, int uploaded, int notRepaired) {
    return 'Verificação completa concluída. Blocos verificados: $checked. Reenviados: $uploaded. Não reparados: $notRepaired.';
  }

  @override
  String get sync_stepKeys => 'Verificando as chaves';

  @override
  String get sync_stepHeads => 'Lendo o servidor';

  @override
  String get sync_stepDownload => 'Baixando blocos';

  @override
  String get sync_stepUpload => 'Enviando blocos';

  @override
  String get sync_stepRepair => 'Verificando os blocos no servidor';

  @override
  String get sync_stepCheck => 'Verificando todos os blocos';

  @override
  String sync_progressCount(String step, int done, int total) {
    return '$step: $done de $total';
  }

  @override
  String get sync_localHint => 'Reconstrói o banco de dados local deste dispositivo a partir das alterações armazenadas. Use se os dados deste dispositivo parecerem incorretos.';

  @override
  String get sync_rebuild => 'Reconstruir banco de dados local';

  @override
  String get sync_rebuildNone => 'O banco de dados local corresponde às alterações armazenadas. Não há nada a reconstruir.';

  @override
  String get sync_rebuildTitle => 'Substituir o banco de dados local?';

  @override
  String sync_rebuildMessage(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count valores do banco de dados local diferem das alterações armazenadas.',
      one: '1 valor do banco de dados local difere das alterações armazenadas.',
    );
    return '$_temp0 Substituir aplica os valores das alterações.';
  }

  @override
  String get sync_rebuildConfirm => 'Substituir';

  @override
  String get sync_rebuildDone => 'Banco de dados local reconstruído.';

  @override
  String get nav_whatsNew => 'Novidades';

  @override
  String get whatsNew_newDatabase => 'O banco de dados tem uma nova versão. Atualize o aplicativo em todos os seus dispositivos.';

  @override
  String get whatsNew_v190ArchiveAccount => 'Arquive uma conta que você não usa mais, quando o saldo dela for 0. O histórico é mantido e você pode restaurá-la depois.';

  @override
  String get whatsNew_v190DiscardChanges => 'Descarte suas últimas alterações, antes de sincronizá-las, na página Histórico.';

  @override
  String get whatsNew_v182Stores => 'O aplicativo agora está na Microsoft Store e na Snap Store.';

  @override
  String get whatsNew_v181MoneyColumns => 'Importe arquivos CSV com colunas Saída e Entrada separadas.';

  @override
  String get whatsNew_v181Fees => 'Importe as tarifas de um arquivo CSV: escolha Saída para a coluna de tarifas, ao lado da coluna Valor.';

  @override
  String get whatsNew_v181SkippedLines => 'A janela Correspondência mostra as linhas que não são importadas, com o motivo.';

  @override
  String get whatsNew_v180AssetClasses => 'Escolha as classes de ativos de cada investimento, como ações, títulos ou imóveis.';

  @override
  String get whatsNew_v180Dashboard => 'O painel mostra o valor e a porcentagem de cada classe de ativos.';

  @override
  String get whatsNew_v180ImportDetection => 'A página Importar arquivo encontra as colunas, o formato das datas e o formato dos números de um arquivo CSV.';

  @override
  String get whatsNew_v180ImportPreview => 'A janela Correspondência mostra como as transações serão importadas, e quantas.';

  @override
  String get whatsNew_v180Reconcile => 'Ao conciliar uma conta, o aplicativo mostra a diferença entre o extrato e a conta.';
}
