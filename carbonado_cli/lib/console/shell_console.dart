import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:math';

// ---------------------------------------------------------------------------
// Shell console
// ---------------------------------------------------------------------------

const defaultTableWidth = 120;
const minimumTableWidth = 40;

abstract interface class ShellConsole {
  int get width;
  Future<String?> readLine(String prompt);
  Future<String?> readSecret(String prompt);
  void writeLine(String text);
  void writeErrorLine(String text);
  void writeInline(String text);
  void writeNotice(String text);
}

final class StdShellConsole implements ShellConsole {
  final StreamIterator<String> _lines = StreamIterator(stdin.transform(utf8.decoder).transform(const LineSplitter()));
  bool _inlineOpen = false;
  String? _activePrompt;
  Future<bool>? _pendingLine;

  @override
  int get width => stdout.hasTerminal ? max(stdout.terminalColumns, minimumTableWidth) : defaultTableWidth;

  @override
  Future<String?> readLine(String prompt) async {
    await _writePrompt(prompt);
    _activePrompt = prompt;
    try {
      return await _nextLine();
    } finally {
      _activePrompt = null;
    }
  }

  @override
  Future<String?> readSecret(String prompt) async {
    await _writePrompt(prompt);
    if (!stdin.hasTerminal) return _nextLine();

    final previousEchoMode = stdin.echoMode;
    stdin.echoMode = false;
    try {
      return await _nextLine();
    } finally {
      stdin.echoMode = previousEchoMode;
      stdout.writeln();
    }
  }

  @override
  void writeLine(String text) {
    _closeInline();
    stdout.writeln(text);
  }

  @override
  void writeErrorLine(String text) {
    _closeInline();
    stderr.writeln(text);
  }

  @override
  void writeInline(String text) {
    stderr.write('\r$text');
    _inlineOpen = true;
  }

  @override
  void writeNotice(String text) {
    _closeInline();
    stderr.writeln(text);
    final prompt = _activePrompt;
    if (prompt != null) stdout.write(prompt);
  }

  void _closeInline() {
    if (!_inlineOpen) return;
    stderr.writeln();
    _inlineOpen = false;
  }

  Future<void> _writePrompt(String prompt) async {
    _closeInline();
    stdout.write(prompt);
    await stdout.flush();
  }

  Future<String?> _nextLine() async {
    final pending = _pendingLine ??= _lines.moveNext();
    final hasLine = await pending;
    if (identical(_pendingLine, pending)) _pendingLine = null;
    return hasLine ? _lines.current : null;
  }
}
