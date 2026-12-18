part of '../app_shell_bar.dart';

// ---------------------------------------------------------------------------
// Agent tokens dialog
// ---------------------------------------------------------------------------

class _AgentTokensDialog extends StatefulWidget {
  const _AgentTokensDialog();

  @override
  State<_AgentTokensDialog> createState() => _AgentTokensDialogState();
}

class _AgentTokensDialogState extends State<_AgentTokensDialog> {
  // ---------------------------------------------------------------------------
  // Services
  // ---------------------------------------------------------------------------

  final tokenService = GetIt.instance<AgentTokenService>();

  // ---------------------------------------------------------------------------
  // Controllers
  // ---------------------------------------------------------------------------

  final nameController = TextEditingController();

  // ---------------------------------------------------------------------------
  // State
  // ---------------------------------------------------------------------------

  List<AgentTokenInfo> tokens = const [];
  CreatedAgentToken? created;
  String? errorText;

  // ---------------------------------------------------------------------------
  // Lifecycle
  // ---------------------------------------------------------------------------

  @override
  void initState() {
    super.initState();
    _reload();
  }

  @override
  void dispose() {
    nameController.dispose();
    super.dispose();
  }

  // ---------------------------------------------------------------------------
  // Build
  // ---------------------------------------------------------------------------

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context)!;
    final cs = Theme.of(context).colorScheme;
    final error = errorText;
    final newToken = created;

    return AlertDialog(
      title: Row(
        children: [
          Icon(Icons.key, color: cs.primary),
          const SizedBox(width: _AgentTokensViewSettings.titleIconGap),
          Text(loc.agentTokens_title),
        ],
      ),
      content: SizedBox(
        width: _AgentTokensViewSettings.dialogWidth,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(loc.agentTokens_intro, style: TextStyle(color: cs.onSurfaceVariant)),
            const SizedBox(height: _AgentTokensViewSettings.sectionGap),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: nameController,
                    autofocus: true,
                    onSubmitted: (_) => _create(),
                    decoration: InputDecoration(
                      hintText: loc.agentTokens_nameHint,
                      border: const OutlineInputBorder(),
                      isDense: true,
                    ),
                  ),
                ),
                const SizedBox(width: _AgentTokensViewSettings.fieldGap),
                FilledButton(onPressed: _create, child: Text(loc.agentTokens_create)),
              ],
            ),
            if (error != null) ...[
              const SizedBox(height: _AgentTokensViewSettings.fieldGap),
              Text(error, style: TextStyle(color: cs.error)),
            ],
            if (newToken != null) ...[
              const SizedBox(height: _AgentTokensViewSettings.sectionGap),
              _buildNewToken(newToken),
            ],
            const SizedBox(height: _AgentTokensViewSettings.sectionGap),
            if (tokens.isEmpty)
              Text(loc.agentTokens_empty, style: TextStyle(color: cs.onSurfaceVariant))
            else
              for (final token in tokens) _buildTokenRow(token),
          ],
        ),
      ),
      actions: [TextButton(onPressed: () => Navigator.pop(context), child: Text(loc.common_close))],
    );
  }

  // ---------------------------------------------------------------------------
  // Helpers
  // ---------------------------------------------------------------------------

  Widget _buildNewToken(CreatedAgentToken token) {
    final loc = AppLocalizations.of(context)!;
    final cs = Theme.of(context).colorScheme;

    return Container(
      padding: const EdgeInsets.all(_AgentTokensViewSettings.tokenPadding),
      decoration: BoxDecoration(
        color: cs.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(_AgentTokensViewSettings.tokenRadius),
        border: Border.all(color: cs.primary),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(loc.agentTokens_copyNow, style: TextStyle(color: cs.primary, fontWeight: FontWeight.w600)),
          const SizedBox(height: _AgentTokensViewSettings.fieldGap),
          Row(
            children: [
              Expanded(
                child: SelectableText(token.token, style: const TextStyle(fontFamily: _AgentTokensViewSettings.tokenFontFamily)),
              ),
              IconButton(
                icon: const Icon(Icons.copy),
                tooltip: loc.agentTokens_copy,
                onPressed: () => _copy(token.token),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildTokenRow(AgentTokenInfo token) {
    final loc = AppLocalizations.of(context)!;
    final cs = Theme.of(context).colorScheme;

    return Padding(
      padding: const EdgeInsets.only(bottom: _AgentTokensViewSettings.rowGap),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(token.name, style: const TextStyle(fontWeight: FontWeight.w600)),
                Text(
                  loc.agentTokens_created(HistoryService.formatTime(token.createdMs)),
                  style: TextStyle(color: cs.onSurfaceVariant, fontSize: _AgentTokensViewSettings.detailFontSize),
                ),
              ],
            ),
          ),
          IconButton(
            icon: Icon(Icons.delete_outline, color: cs.error),
            tooltip: loc.agentTokens_revoke,
            onPressed: () => _revoke(token),
          ),
        ],
      ),
    );
  }

  void _reload() {
    tokens = tokenService.list().data ?? const [];
  }

  Future<void> _create() async {
    final result = await tokenService.create(nameController.text);
    if (!mounted) return;
    setState(() {
      created = result.data;
      errorText = result.ok ? null : result.message;
      if (result.ok) nameController.clear();
      _reload();
    });
  }

  Future<void> _copy(String token) async {
    final loc = AppLocalizations.of(context)!;
    await Clipboard.setData(ClipboardData(text: token));
    if (!mounted) return;
    SnackWidget.show(context, loc.agentTokens_copied);
  }

  Future<void> _revoke(AgentTokenInfo token) async {
    final loc = AppLocalizations.of(context)!;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(loc.agentTokens_revokeTitle),
        content: Text(loc.agentTokens_revokeMessage(token.name)),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: Text(loc.common_cancel)),
          FilledButton(onPressed: () => Navigator.pop(ctx, true), child: Text(loc.agentTokens_revoke)),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;

    final result = tokenService.revoke(token.id);
    setState(() {
      errorText = result.ok ? null : result.message;
      if (created?.id == token.id) created = null;
      _reload();
    });
  }
}

// ---------------------------------------------------------------------------
// View settings
// ---------------------------------------------------------------------------

class _AgentTokensViewSettings {
  static const double dialogWidth = 520;
  static const double titleIconGap = 10;
  static const double sectionGap = 16;
  static const double fieldGap = 8;
  static const double rowGap = 6;
  static const double tokenPadding = 12;
  static const double tokenRadius = 8;
  static const double detailFontSize = 12;
  static const String tokenFontFamily = 'monospace';
}
