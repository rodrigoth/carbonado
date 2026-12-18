import 'package:carbonado_domain/command/command_gates.dart';

// ---------------------------------------------------------------------------
// Session access
// ---------------------------------------------------------------------------

final class CliCommandAccess implements CommandAccess {
  const CliCommandAccess();

  @override
  bool hasOption(String optionId) => true;

  @override
  bool get hasOpenConfig => false;
}
