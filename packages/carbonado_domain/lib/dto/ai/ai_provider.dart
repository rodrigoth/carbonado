import 'dart:io';

// ---------------------------------------------------------------------------
// Provider of the AI chat with an OpenAI-compatible API
// ---------------------------------------------------------------------------

class AiProvider {
  static const int nameMaxLength = 30;
  static const String _idField = 'id';
  static const String _nameField = 'name';
  static const String _urlField = 'url';
  static const String _localHost = 'localhost';

  final String id;
  final String name;
  final String url;

  const AiProvider({required this.id, required this.name, required this.url});

  factory AiProvider.fromJson(Map<String, dynamic> json) => AiProvider(
    id: json[_idField] as String,
    name: json[_nameField] as String,
    url: json[_urlField] as String,
  );

  Uri get chatUrl => Uri.parse('$url/chat/completions');

  Uri get modelsUrl => Uri.parse('$url/models');

  bool get isExposed {
    final uri = Uri.parse(url);
    final isThisComputer = uri.host == _localHost || (InternetAddress.tryParse(uri.host)?.isLoopback ?? false);
    return uri.isScheme('http') && !isThisComputer;
  }

  Map<String, dynamic> toJson() => {_idField: id, _nameField: name, _urlField: url};

  @override
  bool operator ==(Object other) => other is AiProvider && other.id == id && other.url == url;

  @override
  int get hashCode => Object.hash(id, url);
}
