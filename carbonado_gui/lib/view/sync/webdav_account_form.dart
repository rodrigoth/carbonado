import 'package:material_ui/material_ui.dart';
import 'package:carbonado_domain/dto/webdav_account.dart';
import 'package:carbonado_domain/dto/webdav_preset.dart';

// ---------------------------------------------------------------------------
// Values typed to connect to the place that keeps the data
// ---------------------------------------------------------------------------

class WebDavAccountForm extends ChangeNotifier {
  static final Uri koofrSignUpUrl = Uri.parse('https://koofr.eu/register');
  static final Uri koofrPasswordUrl = Uri.parse('https://app.koofr.net/app/admin/preferences/password');
  static const String _pathSeparator = '/';

  final TextEditingController addressController = TextEditingController();
  final TextEditingController hostController = TextEditingController();
  final TextEditingController folderController = TextEditingController();
  final TextEditingController userController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();

  WebDavPreset _preset = WebDavPreset.koofr;

  WebDavPreset get preset => _preset;

  String get url => switch (_preset) {
    WebDavPreset.synology => WebDavPreset.synologyAddress(host: hostController.text, folder: folderController.text),
    WebDavPreset.koofr || WebDavPreset.other => _preset.address ?? addressController.text,
  };

  @override
  void dispose() {
    addressController.dispose();
    hostController.dispose();
    folderController.dispose();
    userController.dispose();
    passwordController.dispose();
    super.dispose();
  }

  void choosePreset(WebDavPreset preset) {
    _preset = preset;
    passwordController.clear();
    notifyListeners();
  }

  void fill(WebDavAccount account) {
    addressController.text = account.url.toString();
    userController.text = account.user;
    final preset = WebDavPreset.of(account.url);
    if (preset == WebDavPreset.synology) {
      hostController.text = account.url.authority;
      folderController.text = account.url.pathSegments.join(_pathSeparator);
    }
    choosePreset(preset);
  }
}
