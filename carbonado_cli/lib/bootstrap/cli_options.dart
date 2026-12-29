import 'package:args/args.dart';
import 'package:carbonado_cli/repl/login_prompt.dart';
import 'package:carbonado_cli/strings/strings.dart';
import 'package:carbonado_domain/api/op_result.dart';

// ---------------------------------------------------------------------------
// Command line options
// ---------------------------------------------------------------------------

const _helpOption = 'help';
const _versionOption = 'version';
const _debugOption = 'debug';
const _demoOption = 'demo';
const _scriptOption = 'script';
const _tokenFileOption = 'token-file';
const _dataDirOption = 'data-dir';
const _joinOption = 'join';
const _joinUserOption = 'join-user';
const _joinCertificateOption = 'join-certificate';
const _restoreOption = 'restore';

ArgParser _buildParser() {
  return ArgParser()
    ..addFlag(_helpOption, abbr: 'h', negatable: false, help: CliStrings.optionHelp)
    ..addFlag(_versionOption, negatable: false, help: CliStrings.optionVersion)
    ..addFlag(_debugOption, negatable: false, help: CliStrings.optionDebug)
    ..addFlag(_demoOption, negatable: false, help: CliStrings.optionDemo)
    ..addOption(_scriptOption, valueHelp: 'file', help: CliStrings.optionScript)
    ..addOption(_tokenFileOption, valueHelp: 'file', help: CliStrings.optionTokenFile)
    ..addOption(_dataDirOption, valueHelp: 'folder', help: CliStrings.optionDataDir)
    ..addOption(_joinOption, valueHelp: 'address', help: CliStrings.optionJoin)
    ..addOption(_joinUserOption, valueHelp: 'user', help: CliStrings.optionJoinUser)
    ..addOption(_joinCertificateOption, valueHelp: 'fingerprint', help: CliStrings.optionJoinCertificate)
    ..addOption(_restoreOption, valueHelp: 'file', help: CliStrings.optionRestore);
}

final ArgParser _parser = _buildParser();

final class CliOptions {
  final bool help;
  final bool version;
  final bool debug;
  final bool demo;
  final String? scriptPath;
  final String? tokenFile;
  final String? dataDir;
  final JoinRequest? join;
  final String? restorePath;

  const CliOptions({
    required this.help,
    required this.version,
    required this.debug,
    required this.demo,
    this.scriptPath,
    this.tokenFile,
    this.dataDir,
    this.join,
    this.restorePath,
  });
}

OpResult<CliOptions> parseCliOptions(List<String> args) {
  try {
    final results = _parser.parse(args);
    if (results.rest.isNotEmpty) {
      return OpResult.fail(code: OpErrorCode.invalidValue, message: CliStrings.unexpectedArgument(results.rest.first));
    }
    final joinAddress = results.option(_joinOption);
    final joinUser = results.option(_joinUserOption);
    if (joinAddress != null && joinUser == null) {
      return const OpResult.fail(code: OpErrorCode.invalidValue, message: CliStrings.joinNeedsUser);
    }
    return OpResult.okData(
      CliOptions(
        help: results.flag(_helpOption),
        version: results.flag(_versionOption),
        debug: results.flag(_debugOption),
        demo: results.flag(_demoOption),
        scriptPath: results.option(_scriptOption),
        tokenFile: results.option(_tokenFileOption),
        dataDir: results.option(_dataDirOption),
        join: joinAddress == null || joinUser == null
            ? null
            : JoinRequest(address: joinAddress, user: joinUser, certificate: results.option(_joinCertificateOption)),
        restorePath: results.option(_restoreOption),
      ),
    );
  } on ArgParserException catch (error) {
    return OpResult.fail(code: OpErrorCode.invalidValue, message: error.message);
  }
}

String cliUsageText() => '${CliStrings.usageLine}\n${_parser.usage}';
