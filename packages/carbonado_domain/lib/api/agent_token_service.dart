import 'package:carbonado_domain/api/op_helpers.dart';
import 'package:carbonado_domain/api/op_result.dart';
import 'package:carbonado_domain/api/vault_service.dart';
import 'package:carbonado_domain/dto/agent_token_info.dart';
import 'package:carbonado_domain/dto/created_agent_token.dart';
import 'package:carbonado_domain/strings/strings.dart';
import 'package:carbonado_platform/logger/log_service.dart';

// ---------------------------------------------------------------------------
// Agent tokens (one key slot per token)
// ---------------------------------------------------------------------------

class AgentTokenService {
  final VaultService _vault;
  final LogService _log;

  AgentTokenService(this._vault, this._log);

  Future<OpResult<CreatedAgentToken>> create(String name) async {
    final trimmed = name.trim();
    if (trimmed.isEmpty) {
      return failWithLog(
        _log,
        code: OpErrorCode.invalidValue,
        message: AgentTokenStrings.nameRequired,
        detail: 'Agent token rejected: empty name',
      );
    }

    return _vault.addAgentSlot(trimmed);
  }

  OpResult<List<AgentTokenInfo>> list() => OpResult.okData([
    for (final slot in _vault.agentSlots)
      AgentTokenInfo(id: slot.id, name: slot.name ?? '', createdMs: slot.createdMs ?? 0),
  ]);

  OpResult<void> revoke(String id) {
    final trimmed = id.trim();
    if (!_vault.agentSlots.any((slot) => slot.id == trimmed)) {
      return failWithLog(
        _log,
        code: OpErrorCode.notFound,
        message: AgentTokenStrings.notFound,
        detail: 'Agent token revoke failed: unknown id $trimmed',
      );
    }
    return _vault.removeAgentSlot(trimmed);
  }
}
