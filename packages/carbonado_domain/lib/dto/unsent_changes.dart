import 'package:carbonado_domain/dto/history_line.dart';

// ---------------------------------------------------------------------------
// Changes of this device that are not sent, newest first
// ---------------------------------------------------------------------------

class UnsentChanges {
  final List<HistoryLine> lines;
  final int? sessionStartIndex;

  const UnsentChanges({required this.lines, required this.sessionStartIndex});

  int countFrom(int index) => lines.where((line) => line.blockIndex >= index).length;
}
