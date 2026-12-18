import 'package:carbonado_domain/api/op_helpers.dart';
import 'package:carbonado_domain/api/op_result.dart';
import 'package:carbonado_domain/dto/rebuild_difference.dart';
import 'package:carbonado_domain/repository/local_store.dart';
import 'package:carbonado_platform/logger/log_service.dart';

// ---------------------------------------------------------------------------
// Rebuild the domain tables from the blocks
// ---------------------------------------------------------------------------

class RebuildService {
  final LocalStore _store;
  final LogService _log;

  RebuildService(this._store, this._log);

  OpResult<List<RebuildDifference>> preview() {
    final differences = _store.blocks.rebuildDifferences();
    _log.info('Rebuild preview: ${differences.length} differences');
    for (final difference in differences) {
      _log.info(
        'Rebuild difference ${difference.table}/${difference.rowId}.${difference.column}: '
        '${difference.current} -> ${difference.rebuilt}',
      );
    }
    return OpResult.okData(differences);
  }

  OpResult<int> rebuild() => runWrite(_log, 'Rebuild local data', _store.blocks.rebuild);
}
