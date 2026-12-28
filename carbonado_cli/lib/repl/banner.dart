import 'package:carbonado_cli/console/shell_console.dart';
import 'package:carbonado_cli/strings/strings.dart';

// ---------------------------------------------------------------------------
// Banner
// ---------------------------------------------------------------------------

const _logo = '''
\x1B[36m\x1B[0m

            \x1B[1mCarbonado Budget Command Line\x1B[0m
\x1B[90m---------------------------------------------------------\x1B[0m
''';

void writeBanner(ShellConsole console) {
  console
    ..writeLine(_logo)
    ..writeLine('${CliStrings.disclaimer}\n');
}
