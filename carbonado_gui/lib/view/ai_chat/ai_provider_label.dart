import 'package:carbonado_domain/dto/ai/ai_provider.dart';
import 'package:carbonado_ui/l10n/app_localizations.dart';

// ---------------------------------------------------------------------------
// Name of an AI provider with its data retention
// ---------------------------------------------------------------------------

String aiProviderLabel(AppLocalizations loc, AiProvider provider) => loc.settings_aiProviderOption(
  provider.label,
  switch (provider.retention) {
    AiRetention.zeroByDefault => loc.settings_aiZeroRetentionByDefault,
    AiRetention.zeroOnRequest => loc.settings_aiZeroRetentionOnRequest,
  },
);
