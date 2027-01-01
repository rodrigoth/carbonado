import 'package:carbonado_domain/dto/asset_class.dart';
import 'package:carbonado_domain/strings/demo_text.dart';
import 'package:carbonado_domain/strings/domain_strings.dart';

// ---------------------------------------------------------------------------
// Brazilian Portuguese domain strings
// ---------------------------------------------------------------------------

class DomainStringsPt implements DomainStrings {
  const DomainStringsPt();

  // ---------------------------------------------------------------------------
  // Category
  // ---------------------------------------------------------------------------

  @override
  String get categoryNameEmpty => 'O nome da categoria não pode ficar vazio.';

  @override
  String get categoryNotFound => 'A categoria não existe.';

  @override
  String get categoryInUse => 'A categoria é usada por transações ou previsões e não pode ser excluída.';

  @override
  String get categoryArchived => 'A categoria está arquivada. Restaure-a para usá-la novamente.';

  @override
  String get categorySystemLocked => 'A categoria “System Envelope” não pode ser alterada nem excluída.';

  @override
  String categoryNameTooLong(int maxLength) => 'O nome da categoria pode ter até $maxLength caracteres.';

  @override
  String categoryNoteTooLong(int maxLength) => 'A nota da categoria pode ter até $maxLength caracteres.';

  @override
  String categoryUnknownType(String value, List<String> validValues) =>
      'O tipo de categoria “$value” não é um destes: ${validValues.join(', ')}.';

  // ---------------------------------------------------------------------------
  // Account
  // ---------------------------------------------------------------------------

  @override
  String get accountNameEmpty => 'O nome da conta não pode ficar vazio.';

  @override
  String get accountNotFound => 'A conta não existe.';

  @override
  String get accountInUse => 'A conta tem transações e não pode ser excluída.';

  @override
  String get accountArchived => 'A conta está arquivada. Restaure-a para usá-la novamente.';

  @override
  String get accountArchiveBalanceNotZero => 'Somente uma conta com saldo 0 pode ser arquivada.';

  @override
  String get accountArchiveStagedRows => 'A conta tem transações importadas para revisar. Lance-as ou descarte-as primeiro.';

  @override
  String get accountArchivedBalanceLocked => 'Isso altera o saldo de uma conta arquivada. Restaure a conta primeiro.';

  @override
  String get accountNameDuplicate => 'Já existe uma conta ativa ou arquivada com este nome neste tipo de conta.';

  @override
  String get accountPerformanceInvestmentsOnly => 'Somente os investimentos têm desempenho.';

  @override
  String accountClosingDayInvalid(int min, int max) => 'O dia de fechamento deve estar entre $min e $max.';

  @override
  String accountNameTooLong(int maxLength) => 'O nome da conta pode ter até $maxLength caracteres.';

  @override
  String accountNoteTooLong(int maxLength) => 'A nota da conta pode ter até $maxLength caracteres.';

  // ---------------------------------------------------------------------------
  // Asset class
  // ---------------------------------------------------------------------------

  @override
  String get assetUnclassified => 'Sem classe';

  @override
  String get assetInvestmentsOnly => 'Somente os investimentos têm classes de ativos.';

  @override
  String get assetAmountNegative => 'O valor de uma classe de ativos não pode ser negativo.';

  @override
  String get assetTotalZero => 'O total das classes de ativos deve ser maior que zero.';

  @override
  String assetClassName(AssetClass assetClass) => switch (assetClass) {
    AssetClass.stocks => 'Ações',
    AssetClass.bonds => 'Títulos',
    AssetClass.realEstate => 'Imóveis',
    AssetClass.crypto => 'Cripto',
    AssetClass.guaranteedFunds => 'Fundos garantidos',
    AssetClass.savings => 'Poupança',
    AssetClass.cash => 'Caixa',
    AssetClass.other => 'Outros',
  };

  @override
  String assetUnknownClass(String value, List<String> validValues) =>
      'A classe de ativos “$value” não é uma destas: ${validValues.join(', ')}.';

  @override
  String assetDuplicateClass(String name) => 'A classe de ativos $name foi informada mais de uma vez.';

  @override
  String assetTotalMismatch(String total, String balance) =>
      'O total das classes de ativos é $total, mas o saldo da conta é $balance.';

  // ---------------------------------------------------------------------------
  // Transaction
  // ---------------------------------------------------------------------------

  @override
  String get transactionNotFound => 'A transação não existe.';

  @override
  String get transactionAmountZero => 'O valor não pode ser zero.';

  @override
  String get transactionTransferAmountNotPositive => 'O valor da transferência deve ser maior que zero.';

  @override
  String get transactionSameAccount => 'Uma transferência precisa de duas contas diferentes.';

  @override
  String get transactionCategoryRequired => 'Esta transação precisa de uma categoria.';

  @override
  String get transactionCategoryNotAllowed => 'Esta transação não pode ter uma categoria.';

  @override
  String get transactionLocked =>
      'A transação está conciliada. Desbloqueie-a para alterar o valor ou a data, ou para excluí-la.';

  @override
  String transactionBackdated(String account, String date) =>
      'Atenção: esta data é igual ou anterior à última conciliação de $account, em $date.';

  // ---------------------------------------------------------------------------
  // Reconciliation
  // ---------------------------------------------------------------------------

  @override
  String get reconciliationAdjustmentPayee => 'Ajuste de conciliação';

  // ---------------------------------------------------------------------------
  // Plan
  // ---------------------------------------------------------------------------

  @override
  String get planAmountNegative => 'O valor previsto não pode ser negativo.';

  @override
  String get planSystemEnvelope => 'A categoria “System Envelope” não pode ter previsão.';

  @override
  String get planLineNotFound => 'A categoria ou a conta fora do budget não existe.';

  // ---------------------------------------------------------------------------
  // Date
  // ---------------------------------------------------------------------------

  @override
  String dateInvalid(String value) => 'Data “$value” inválida. Use YYYY-MM-DD.';

  @override
  String dateInvalidBudgetMonth(String value) => 'Mês do budget “$value” inválido. Use YYYY-MM.';

  @override
  String dateInvalidYear(String value) => 'Ano “$value” inválido. Use YYYY.';

  // ---------------------------------------------------------------------------
  // Money
  // ---------------------------------------------------------------------------

  @override
  String moneyInvalidAmount(String value) => 'Valor “$value” inválido. Use um número como 12,50 ou -12,50.';

  // ---------------------------------------------------------------------------
  // History
  // ---------------------------------------------------------------------------

  @override
  String get historyYes => 'sim';

  @override
  String get historyNo => 'não';

  @override
  String get historyUnknownItem => 'item';

  @override
  String historyAdded(String item) => 'Adição: $item';

  @override
  String historyChanged(String item) => 'Alteração: $item';

  @override
  String historyDeleted(String item) => 'Exclusão: $item';

  @override
  String historyRestored(String item) => 'Restauração: $item';

  @override
  String historyWithDetails(String sentence, String details) => '$sentence — $details';

  @override
  String historyField(String label, String value) => '$label: $value';

  @override
  String historyFieldChange(String label, String before, String after) => '$label: $before → $after';

  @override
  String historyAccount(String name) => 'conta “$name”';

  @override
  String historyCategory(String name) => 'categoria “$name”';

  @override
  String historyTransactionOf(String payee, String date) => 'transação “$payee” de $date';

  @override
  String historyTransactionOn(String date) => 'transação de $date';

  @override
  String historyPlan(String category, String month) => 'previsão de “$category” para $month';

  @override
  String historyImportProfile(String account) => 'correspondência de colunas de “$account”';

  @override
  String historySetting(String name) => 'configuração “$name”';

  @override
  String historyUnknownSource(String value, List<String> validValues) =>
      'A origem “$value” não é uma destas: ${validValues.join(', ')}.';

  @override
  String historyUnknownTable(String value, List<String> validValues) =>
      'A tabela “$value” não é uma destas: ${validValues.join(', ')}.';

  @override
  String historyLimitInvalid(int min) => 'O limite deve ser de pelo menos $min.';

  @override
  String historyItemNotFound(String id) => 'Nenhum histórico de alterações para “$id”.';

  @override
  String historyItemAmbiguous(String id) => '“$id” corresponde a mais de um item. Digite mais caracteres.';

  @override
  String get historyNothingToDiscard => 'Nenhuma alteração desde que você entrou.';

  @override
  String historyNotDiscardable(int change) =>
      'A alteração $change não está na lista de alterações não sincronizadas.';

  // ---------------------------------------------------------------------------
  // Storage
  // ---------------------------------------------------------------------------

  @override
  String get storageWriteFailed => 'Não foi possível salvar a alteração. Consulte o log para mais detalhes.';

  // ---------------------------------------------------------------------------
  // Backup
  // ---------------------------------------------------------------------------

  @override
  String get backupSaveFailed => 'Não foi possível salvar o backup. Escolha outra pasta ou consulte o log para mais detalhes.';

  @override
  String get backupDataExists => 'Este dispositivo já tem dados. Restaure o backup em um dispositivo sem dados.';

  @override
  String get backupReadFailed => 'Não foi possível ler o arquivo de backup. Consulte o log para mais detalhes.';

  @override
  String get backupFileInvalid => 'Este arquivo está danificado, não é um backup ou foi criado por uma versão mais recente do Carbonado.';

  @override
  String get backupSecretWrong => 'A senha ou o código de recuperação não está correto.';

  @override
  String get backupFileMissing => 'Ainda não há backup, ou o arquivo dele não foi encontrado. Salve um novo.';

  @override
  String get backupVerifyFailed => 'O backup está danificado ou pertence a outros dados. Salve um novo.';

  // ---------------------------------------------------------------------------
  // Login
  // ---------------------------------------------------------------------------

  @override
  String get loginPasswordWrong => 'A senha não está correta.';

  @override
  String get loginRecoveryCodeWrong => 'O código de recuperação não está correto.';

  @override
  String get loginTokenInvalid => 'O token de agente não é válido.';

  // ---------------------------------------------------------------------------
  // Key file
  // ---------------------------------------------------------------------------

  @override
  String get vaultNameRequired => 'Digite seu nome.';

  @override
  String vaultPasswordTooShort(int minLength) => 'A senha precisa ter pelo menos $minLength caracteres.';

  @override
  String vaultPasswordTooLong(int maxLength) => 'A senha pode ter no máximo $maxLength caracteres.';

  @override
  String get vaultPasswordMismatch => 'As senhas não coincidem.';

  @override
  String get vaultExists => 'Uma senha já está definida.';

  @override
  String get vaultMissing => 'Nenhuma senha foi definida ainda.';

  @override
  String get vaultFileUnreadable => 'Não foi possível ler o arquivo de chaves. Consulte o log para mais detalhes.';

  @override
  String get vaultFileWriteFailed => 'Não foi possível salvar o arquivo de chaves. Consulte o log para mais detalhes.';

  @override
  String get vaultLocked => 'Faça login primeiro.';

  @override
  String get databaseOpenFailed => 'Não foi possível abrir seus dados. Consulte o log para mais detalhes.';

  @override
  String get databaseInUse => 'O Carbonado já está aberto neste computador. Feche-o e tente novamente.';

  @override
  String get notInDemo => 'Isso não está disponível na demonstração.';

  @override
  String demoName(DemoText text) => text.portuguese;

  @override
  String get vaultDataExists =>
      'Seus dados já estão neste computador, mas o arquivo de senha está faltando. Use seu código de recuperação ou acesse seus dados pelo WebDAV.';

  @override
  String get vaultRecoveryOtherData =>
      'Este código de recuperação não abre os dados deste computador. Use o código de recuperação que você salvou para estes dados.';

  @override
  String get databaseNewer =>
      'Seus dados foram criados por uma versão mais recente do Carbonado. Atualize o aplicativo para abri-los.';

  @override
  String get databaseOld =>
      'Seus dados são do Carbonado 1.x, que esta versão não consegue abrir. Faça backup da pasta de dados, exclua app.db e keys e comece novamente.';

  @override
  String get vaultNoSharedKeys =>
      'Não há dados compartilhados neste servidor. Sincronize primeiro seu outro dispositivo com ele e tente novamente.';

  @override
  String get vaultDataOtherKey =>
      'Os dados deste dispositivo estão protegidos por outra senha. Faça login primeiro e depois acesse os dados do servidor.';

  @override
  String get databaseEncryptFailed =>
      'Não foi possível criptografar seus dados. O arquivo original foi mantido. Consulte o log para mais detalhes.';

  // ---------------------------------------------------------------------------
  // Agent token
  // ---------------------------------------------------------------------------

  @override
  String get agentTokenNameRequired => 'Digite um nome para o token.';

  @override
  String get agentTokenNotFound => 'Nenhum token de agente com este identificador.';

  // ---------------------------------------------------------------------------
  // WebDAV account
  // ---------------------------------------------------------------------------

  @override
  String get webDavUrlInvalid => 'Digite o endereço completo, por exemplo https://servidor/pasta, sem nome de usuário nem senha.';

  @override
  String get webDavLoginFailed => 'O servidor recusou o nome de usuário ou a senha de aplicativo.';

  @override
  String get webDavRequestFailed => 'O servidor recusou a solicitação. Verifique o endereço do servidor.';

  @override
  String get webDavUnreachable => 'Não foi possível acessar o servidor. Verifique o endereço e a rede.';

  @override
  String get webDavCertificateUntrusted =>
      'O certificado do servidor não é confiável ou mudou. Configure a conta WebDAV novamente.';

  // ---------------------------------------------------------------------------
  // Sync
  // ---------------------------------------------------------------------------

  @override
  String get syncNoAccount => 'Configure primeiro a conta WebDAV.';

  @override
  String get syncForked => 'Outra cópia dos dados deste dispositivo já enviou alterações. A sincronização parou.';

  @override
  String get syncDamaged =>
      'Não foi possível ler algumas alterações de outro dispositivo. A próxima sincronização tentará novamente.';

  @override
  String get syncCancelled => 'Sincronização cancelada. A próxima sincronização continua de onde esta parou.';

  @override
  String get syncMovedDevice =>
      'Esta cópia dos dados foi restaurada de um backup ou usada em outro computador. Agora ela sincroniza como um novo dispositivo, e nada foi perdido.';

  @override
  String get syncUpdateNeeded =>
      'Outro dispositivo usa uma versão mais recente do Carbonado. Atualize este aplicativo para receber as alterações dele.';

  @override
  String get syncRestored =>
      'Os dados deste dispositivo eram mais antigos do que os que ele havia enviado. As alterações que faltavam foram baixadas.';

  @override
  String get syncOtherKey => 'Este servidor contém dados protegidos por outra senha. Acesse-os com essa senha.';

  // ---------------------------------------------------------------------------
  // Import
  // ---------------------------------------------------------------------------

  @override
  String get importProfileNotFound => 'Configure primeiro a correspondência de colunas desta conta.';

  @override
  String get importDelimiterInvalid => 'O separador de colunas deve ser um único caractere.';

  @override
  String get importSkipLinesInvalid => 'O número de linhas a ignorar não pode ser negativo.';

  @override
  String get importAmountColumnRequired => 'Escolha pelo menos uma coluna: valor, saída ou entrada de dinheiro.';

  @override
  String get importColumnInvalid => 'Os números das colunas começam em 1.';

  @override
  String get importFileUnreadable => 'Não foi possível ler o arquivo com esta codificação.';

  @override
  String get importAmountZero => 'O valor é zero.';

  @override
  String get importNoMatch => 'Esta linha não tem nenhuma correspondência possível.';

  @override
  String get importTransactionNotLinkable => 'Esta transação não pode ser vinculada a esta linha.';

  @override
  String importEncodingInvalid(String value, List<String> validValues) =>
      'A codificação “$value” não é uma destas: ${validValues.join(', ')}.';

  @override
  String importDecimalSeparatorInvalid(String value, List<String> validValues) =>
      'O separador decimal “$value” não é um destes: ${validValues.join(' ')}.';

  @override
  String importDateFormatInvalid(String value) =>
      'O formato de data “$value” precisa de um dia, um mês e um ano, como dd/MM/yyyy.';

  @override
  String importLineDateInvalid(String value) => 'Data “$value” inválida.';

  @override
  String importLineAmountInvalid(String value) => 'Valor “$value” inválido.';

  @override
  String importLineMissingColumn(int column) => 'A coluna $column está faltando.';

  @override
  String get importNoLineReadableGeneric =>
      'Não foi possível ler nenhuma linha. Verifique a correspondência de colunas da conta.';

  @override
  String importNoLineDate(String value, String format) =>
      'Não foi possível ler nenhuma linha. A data “$value” não corresponde ao formato “$format”. Verifique a correspondência de colunas da conta.';

  @override
  String importNoLineAmount(String value, String decimalSeparator) =>
      'Não foi possível ler nenhuma linha. O valor “$value” não pode ser lido com o separador decimal “$decimalSeparator”. Verifique a correspondência de colunas da conta.';

  @override
  String importNoLineColumn(String column) =>
      'Não foi possível ler nenhuma linha. A coluna $column não existe nas linhas. Verifique o separador de colunas e os números das colunas na correspondência de colunas da conta.';

  @override
  String importStagedNotFound(String id) => 'Nenhuma linha pendente começa com “$id”.';

  @override
  String importStagedAmbiguous(String id) => '“$id” corresponde a mais de uma linha pendente. Digite mais caracteres.';

  // ---------------------------------------------------------------------------
  // Settings
  // ---------------------------------------------------------------------------

  @override
  String settingsLanguageUnknown(String value, List<String> validValues) =>
      'O idioma “$value” não é um destes: ${validValues.join(', ')}.';

  @override
  String settingsCurrencyUnknown(String value, List<String> validValues) =>
      'A moeda “$value” não é uma destas: ${validValues.join(', ')}.';

  @override
  String settingsAutoLogoffRange(String value, int min, int max) =>
      'O logoff automático “$value” não é válido. Digite um número de minutos de $min a $max.';

  // ---------------------------------------------------------------------------
  // AI
  // ---------------------------------------------------------------------------

  @override
  String get aiAnswerLanguage => 'Brazilian Portuguese';

  @override
  String get aiModelsDownloadFailed =>
      'Não foi possível baixar a lista de modelos de IA. Verifique a rede e a URL do provedor ou digite o nome do modelo.';

  @override
  String aiApiKeyRequired(String provider) => 'Digite a chave de API de $provider.';

  @override
  String get aiModelRequired =>
      'Digite o nome do modelo.';

  @override
  String aiModelNotInList(String id) =>
      'O modelo de IA “$id” não está na lista do provedor. Verifique o nome.';

  @override
  String aiModelWithoutLookups(String id) =>
      '“$id” não consegue consultar seu budget. Escolha um modelo compatível com chamada de funções.';

  @override
  String get aiQuestionRequired => 'Digite uma pergunta.';

  @override
  String aiApiKeyMissing(String provider) =>
      'Nenhuma chave de API de $provider está salva neste dispositivo. Adicione uma primeiro.';

  @override
  String get aiModelMissing => 'Nenhum modelo de IA foi escolhido. Escolha um modelo primeiro.';

  @override
  String aiApiKeyRefused(String provider) =>
      '$provider recusou a chave de API. Verifique a chave e as permissões dela.';

  @override
  String get aiChatFailed =>
      'O modelo de IA não respondeu. Verifique a rede e o modelo escolhido ou inicie uma nova conversa.';

  @override
  String get aiTooManyLookups =>
      'O modelo de IA precisou de consultas demais. Faça uma pergunta mais precisa ou aumente os limites.';

  @override
  String get aiChatTimeout => 'O modelo de IA demorou demais. Tente novamente ou aumente o limite de tempo.';

  @override
  String get aiChatCancelled => 'Pergunta cancelada.';

  @override
  String get aiProviderMissing =>
      'Nenhum provedor de IA está salvo. Adicione um primeiro.';

  @override
  String aiProviderUnknown(String name) =>
      'Nenhum provedor de IA se chama “$name”.';

  @override
  String aiProviderNameInvalid(int maxLength) =>
      'Digite um nome de provedor com 1 a $maxLength caracteres.';

  @override
  String aiProviderNameUsed(String name) =>
      'Já existe um provedor de IA chamado “$name”.';

  @override
  String get aiProviderUrlInvalid =>
      'Digite a URL base do provedor, por exemplo https://api.example.com/v1.';

  @override
  String aiPrivacy(String provider, String url) =>
      'Suas perguntas e os dados do budget necessários para as respostas são enviados a $provider ($url).\nO Carbonado não verifica como esse provedor usa ou guarda seus dados.\nLeia antes a política de privacidade dele.';

  @override
  String get aiPrivacyExposed =>
      'Este endereço usa http://, então seus dados e sua chave de API não são criptografados na rede.';

  @override
  String aiLimitUnknown(String value, List<String> validValues) =>
      'O limite “$value” não é um destes: ${validValues.join(', ')}.';

  @override
  String aiLimitRange(String value, int min, int max) =>
      'O limite “$value” não é válido. Digite um número de $min a $max.';

  // ---------------------------------------------------------------------------
  // History labels
  // ---------------------------------------------------------------------------

  @override
  Map<String, String> get historyFieldLabels => const {
    'name': 'nome',
    'on_budget': 'incluída no budget',
    'show_in_budget': 'mostrar no budget',
    'initial_balance_cents': 'saldo inicial',
    'start_date': 'data de início',
    'closing_day': 'dia de fechamento',
    'reconciled_through': 'conciliada até',
    'asset_split': 'classes de ativos',
    'icon_code': 'ícone',
    'color_value': 'cor',
    'note': 'nota',
    'delimiter': 'separador de colunas',
    'encoding': 'codificação',
    'skip_lines': 'linhas a ignorar',
    'date_column': 'coluna da data',
    'date_format': 'formato de data',
    'amount_column': 'coluna do valor',
    'money_out_column': 'coluna das saídas de dinheiro',
    'money_in_column': 'coluna das entradas de dinheiro',
    'decimal_separator': 'separador decimal',
    'invert_sign': 'inverter os valores',
    'payee_columns': 'colunas do beneficiário',
    'notes_columns': 'colunas das notas',
    'is_recurrent': 'recorrente',
    'archived': 'arquivada',
    'type': 'tipo',
    'category_id': 'categoria',
    'planned_cents': 'previsto',
    'account_id': 'conta',
    'transfer_account_id': 'conta de transferência',
    'payee': 'beneficiário',
    'amount_cents': 'valor',
    'notes': 'nota',
    'date_occurred': 'data',
    'is_reconciled': 'conciliada',
    'value': 'valor',
  };

  @override
  Map<String, String> get historyCategoryTypes => const {
    'income': 'receita',
    'debt': 'dívida',
    'expense': 'despesa',
    'saving': 'poupança',
  };

  @override
  Map<String, String> get historySettingNames => const {
    'currency': 'moeda',
    'budget_currency': 'moeda',
    'import_suggestions': 'sugestões de importação',
  };
}
