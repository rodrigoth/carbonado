// ---------------------------------------------------------------------------
// Command paths
// ---------------------------------------------------------------------------

final _namePattern = RegExp(r'^[a-z0-9]+(-[a-z0-9]+)*$');
const _pathSeparator = '/';
const _currentDirectory = '.';
const _parentDirectory = '..';

bool isValidCommandName(String name) => _namePattern.hasMatch(name);

final class CommandPath {
  final List<String> segments;

  const CommandPath._(this.segments);

  static const CommandPath root = CommandPath._(<String>[]);

  factory CommandPath(List<String> segments) => CommandPath._(List.unmodifiable(segments));

  bool get isRoot => segments.isEmpty;

  CommandPath get parent => isRoot ? root : CommandPath._(segments.sublist(0, segments.length - 1));

  CommandPath child(String name) => CommandPath._([...segments, name]);

  CommandPath resolve(String input) {
    var result = input.startsWith(_pathSeparator) ? root : this;
    for (final part in input.split(_pathSeparator)) {
      if (part.isEmpty || part == _currentDirectory) continue;
      result = part == _parentDirectory ? result.parent : result.child(part);
    }
    return result;
  }

  @override
  bool operator ==(Object other) => other is CommandPath && toString() == other.toString();

  @override
  int get hashCode => toString().hashCode;

  @override
  String toString() => _pathSeparator + segments.join(_pathSeparator);
}
