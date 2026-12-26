import 'package:carbonado_cli/app/cli_exit_code.dart';
import 'package:carbonado_cli/app/command_registry.dart';
import 'package:carbonado_cli/console/command_line_parser.dart';
import 'package:carbonado_cli/console/shell_console.dart';
import 'package:carbonado_cli/console/text_renderer.dart';
import 'package:carbonado_cli/repl/shell_navigator.dart';
import 'package:carbonado_cli/repl/shell_result.dart';
import 'package:carbonado_cli/strings/strings.dart';
import 'package:carbonado_domain/api/op_result.dart';
import 'package:carbonado_domain/auth/login_service.dart';
import 'package:carbonado_domain/command/command_descriptor.dart';
import 'package:carbonado_domain/command/command_gates.dart';
import 'package:carbonado_domain/command/command_output.dart';
import 'package:carbonado_domain/command/command_param.dart';
import 'package:carbonado_domain/command/command_path.dart';
import 'package:carbonado_domain/command/command_tree.dart';
import 'package:carbonado_domain/strings/strings.dart';

// ---------------------------------------------------------------------------
// Built-in names
// ---------------------------------------------------------------------------

const _lsName = 'ls';
const _cdName = 'cd';
const _pwdName = 'pwd';
const _treeName = 'tree';
const _helpName = 'help';
const _findName = 'find';
const _statusName = 'status';
const _exitName = 'exit';
const _quitName = 'quit';

const _builtinEntries = [
  ListingEntry(name: _lsName, label: CliStrings.lsDescription, isDirectory: false),
  ListingEntry(name: _cdName, label: CliStrings.cdDescription, isDirectory: false),
  ListingEntry(name: _pwdName, label: CliStrings.pwdDescription, isDirectory: false),
  ListingEntry(name: _treeName, label: CliStrings.treeDescription, isDirectory: false),
  ListingEntry(name: _helpName, label: CliStrings.helpDescription, isDirectory: false),
  ListingEntry(name: _findName, label: CliStrings.findDescription, isDirectory: false),
  ListingEntry(name: _statusName, label: CliStrings.statusDescription, isDirectory: false),
  ListingEntry(name: _exitName, label: CliStrings.exitDescription, isDirectory: false),
];

final _builtinNames = {..._builtinEntries.map((entry) => entry.name), _quitName};

const _previousDirectory = '-';
const _rootInput = '/';
const _pathSeparator = '/';
const _treeIndent = '  ';

// ---------------------------------------------------------------------------
// Built-ins
// ---------------------------------------------------------------------------

final class ShellBuiltins {
  final CommandRegistry registry;
  final CommandAccess access;
  final ShellNavigator navigator;
  final ShellConsole console;
  final LoginService login;

  ShellBuiltins({
    required this.registry,
    required this.access,
    required this.navigator,
    required this.console,
    required this.login,
  });

  bool isBuiltin(String name) => _builtinNames.contains(name);

  Future<ShellLineResult> run(CommandLine line, ShellMode mode) async {
    if (line.query != null) return reportUsageError(console, CliStrings.invalidArguments);

    return switch (line.target) {
      _lsName => _withWords(line, _ls, maxPositional: 1),
      _cdName => _withWords(line, _cd, maxPositional: 1),
      _pwdName => _withWords(line, _pwd, maxPositional: 0),
      _treeName => _withWords(line, _tree, maxPositional: 1),
      _helpName => _withWords(line, _help, maxPositional: 1),
      _findName => _withWords(line, _find),
      _statusName => _withWords(line, _status, maxPositional: 0),
      _exitName || _quitName => _withWords(line, (words) => _exit(), maxPositional: 0),
      _ => Future.value(reportUsageError(console, CliStrings.invalidArguments)),
    };
  }

  Future<ShellLineResult> _ls(_BuiltinWords words) async {
    final path = _pathArgument(words);
    if (!navigator.isDirectory(path)) return reportUsageError(console, CliStrings.directoryNotFound(path));

    writeLines(console, renderListing(_entries(path, registry.list(path, access)), width: console.width));
    return shellLineOk;
  }

  Future<ShellLineResult> _cd(_BuiltinWords words) async {
    final input = words.positional.isEmpty ? _rootInput : words.positional.first;
    final target = switch (input) {
      _previousDirectory => navigator.previous,
      _ => navigator.cwd.resolve(input),
    };
    if (target == null) return reportUsageError(console, CliStrings.noPreviousDirectory);
    if (!navigator.isDirectory(target)) return reportUsageError(console, CliStrings.directoryNotFound(target));

    navigator.changeTo(target);
    return shellLineOk;
  }

  Future<ShellLineResult> _pwd(_BuiltinWords words) async {
    console.writeLine(navigator.cwd.toString());
    return shellLineOk;
  }

  Future<ShellLineResult> _tree(_BuiltinWords words) async {
    final path = _pathArgument(words);
    if (!navigator.isDirectory(path)) return reportUsageError(console, CliStrings.directoryNotFound(path));

    _writeTree(path, '');
    return shellLineOk;
  }

  Future<ShellLineResult> _help(_BuiltinWords words) async {
    if (words.positional.isEmpty) {
      writeLines(console, [...renderListing(_builtinEntries, width: console.width), CliStrings.helpRunHint, CliStrings.helpQueryHint]);
      return shellLineOk;
    }

    final path = _pathArgument(words);
    switch (registry.findVisible(path, access)) {
      case GroupNode(:final group):
        writeLines(console, [group.description, ...renderListing(_entries(path, registry.list(path, access)), width: console.width)]);
      case CommandLeafNode(:final command):
        writeLines(console, _commandHelp(path, command));
      case null:
        return reportUsageError(console, CliStrings.commandNotFound(path));
    }
    return shellLineOk;
  }

  Future<ShellLineResult> _find(_BuiltinWords words) async {
    if (words.positional.isEmpty) return reportUsageError(console, CliStrings.invalidArguments);

    final text = words.positional.join(' ');
    final needle = text.toLowerCase();
    final matches = _visibleTree(CommandPath.root)
        .where((node) {
          return node.path.segments.last.toLowerCase().contains(needle) ||
              _label(node).toLowerCase().contains(needle);
        })
        .toList(growable: false);
    if (matches.isEmpty) {
      writeMessage(console, CliStrings.noMatches(text));
      return shellLineOk;
    }

    writeLines(
      console,
      renderListing([
        for (final node in matches)
          ListingEntry(name: node.path.toString(), label: _label(node), isDirectory: node is GroupNode),
      ], width: console.width),
    );
    return shellLineOk;
  }

  Future<ShellLineResult> _status(_BuiltinWords words) async {
    final fields = [
      CommandField(
        label: CliStrings.sessionLabel,
        value: login.isLoggedIn ? CliStrings.loggedInLabel : CliStrings.notLoggedIn,
      ),
      if (login.isLoggedIn)
        CommandField(
          label: CliStrings.loginLabel,
          value: login.isDemo
              ? CliStrings.demoLoginLabel
              : login.isAgent
              ? CliStrings.agentLoginLabel
              : CliStrings.passwordLoginLabel,
        ),
    ];
    writeLines(console, renderOutput(FieldsOutput(fields), width: console.width));
    return shellLineOk;
  }

  Future<ShellLineResult> _exit() async {
    return const ShellLineResult(code: CliExitCode.ok, exitRequested: true);
  }

  Future<ShellLineResult> _withWords(
    CommandLine line,
    Future<ShellLineResult> Function(_BuiltinWords words) action, {
    int? maxPositional,
  }) async {
    final bound = _bindWords(line, maxPositional: maxPositional);
    final words = bound.data;
    if (words == null) return reportUsageError(console, bound.message ?? CliStrings.invalidArguments);
    return action(words);
  }

  OpResult<_BuiltinWords> _bindWords(CommandLine line, {required int? maxPositional}) {
    final positional = <String>[];
    for (final argument in line.arguments) {
      final name = argument.name;
      if (name != null) return _invalidWords(CliStrings.invalidOption('--$name'));
      positional.add(argument.value);
    }

    if (maxPositional != null && positional.length > maxPositional) {
      return _invalidWords(CommandStrings.tooManyArguments(maxPositional));
    }
    return OpResult.okData(_BuiltinWords(positional));
  }

  OpResult<_BuiltinWords> _invalidWords(String message) {
    return OpResult.fail(code: OpErrorCode.invalidValue, message: message);
  }

  CommandPath _pathArgument(_BuiltinWords words) {
    return words.positional.isEmpty ? navigator.cwd : navigator.cwd.resolve(words.positional.first);
  }

  List<CommandNode> _visibleTree(CommandPath path) {
    final nodes = <CommandNode>[];
    for (final node in registry.list(path, access)) {
      nodes.add(node);
      if (node is GroupNode) nodes.addAll(_visibleTree(node.path));
    }
    return nodes;
  }

  void _writeTree(CommandPath path, String indent) {
    for (final node in registry.list(path, access)) {
      final name = node.path.segments.last;
      if (node is GroupNode) {
        console.writeLine('$indent${directoryLabel(name)}');
        _writeTree(node.path, '$indent$_treeIndent');
      } else {
        console.writeLine('$indent$name');
      }
    }
  }

  List<String> _commandHelp(CommandPath path, CommandDescriptor command) {
    final syntax = command.params.map(_syntax).join(' ');
    return [
      command.description,
      '',
      CliStrings.usage(path.toString(), syntax),
      if (command.params.isNotEmpty) ...renderOutput(parameterTable(command.params), width: console.width),
      if (command.params.isEmpty && command.canBeDestructive) '',
      if (command.canBeDestructive) CliStrings.destructiveNote,
    ];
  }

  String _syntax(CommandParam param) {
    return param.isRequired ? CliStrings.requiredParam(param.name) : CliStrings.optionalParam(param.name);
  }

  List<ListingEntry> _entries(CommandPath base, List<CommandNode> nodes) {
    return [
      for (final node in nodes)
        ListingEntry(
          name: node.path.segments.sublist(base.segments.length).join(_pathSeparator),
          label: _label(node),
          isDirectory: node is GroupNode,
        ),
    ];
  }
}

// ---------------------------------------------------------------------------
// Helpers
// ---------------------------------------------------------------------------

final class _BuiltinWords {
  final List<String> positional;

  const _BuiltinWords(this.positional);
}

String _label(CommandNode node) => switch (node) {
  GroupNode(:final group) => group.description,
  CommandLeafNode(:final command) => command.description,
};

// ---------------------------------------------------------------------------
// Parameter table
// ---------------------------------------------------------------------------

TableOutput parameterTable(List<CommandParam> params) {
  return TableOutput(
    columns: const [CliStrings.paramColumnName, CliStrings.paramColumnType, CliStrings.paramColumnDescription],
    rows: [
      for (final param in params)
        CommandTableRow([param.name, CommandStrings.paramTypeLabel(param.type), _paramDetails(param)]),
    ],
  );
}

String _paramDetails(CommandParam param) {
  final values = param.validValues;
  return values.isEmpty ? param.description : '${param.description} ${CliStrings.oneOf(values)}';
}
