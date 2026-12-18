import 'dart:typed_data';

import 'package:carbonado_domain/api/op_result.dart';

// ---------------------------------------------------------------------------
// Runtime context
// ---------------------------------------------------------------------------

final class CommandProgressStep {
  final String label;
  final int? done;
  final int? total;

  const CommandProgressStep({required this.label, this.done, this.total});
}

abstract interface class CommandProgress {
  void report(CommandProgressStep step);
}

abstract interface class CommandFiles {
  Future<OpResult<Uint8List>> readBytes(String path);
  Future<OpResult<List<String>>> readLines(String path);
  Future<OpResult<void>> writeBytes(String path, Uint8List bytes);
  Future<OpResult<void>> writeText(String path, String text);
}

final class CommandContext {
  final CommandProgress progress;
  final CommandFiles files;

  const CommandContext({
    required this.progress,
    required this.files,
  });
}
