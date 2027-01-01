import 'package:carbonado_domain/core/change_source.dart';

// ---------------------------------------------------------------------------
// One readable save of the change history
// ---------------------------------------------------------------------------

class HistoryLine {
  final int changedMs;
  final int blockIndex;
  final bool canDiscard;
  final ChangeSource source;
  final String rowId;
  final String item;
  final String text;

  const HistoryLine({
    required this.changedMs,
    required this.blockIndex,
    required this.canDiscard,
    required this.source,
    required this.rowId,
    required this.item,
    required this.text,
  });
}
