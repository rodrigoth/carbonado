import 'package:carbonado_cli/console/shell_console.dart';

// ---------------------------------------------------------------------------
// Banner
// ---------------------------------------------------------------------------

const _logo = '''
\x1B[36m\x1B[0m

            \x1B[1mCarbonado Command Line\x1B[0m
\x1B[90m---------------------------------------------------------\x1B[0m
''';

void writeBanner(ShellConsole console) {
  console.writeLine(_logo);
}
