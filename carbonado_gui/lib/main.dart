import 'package:carbonado_domain/core/domain_config.dart';
import 'package:carbonado_gui/bootstrap/app_bootstrap.dart';

// ---------------------------------------------------------------------------
// Entry point
// ---------------------------------------------------------------------------

Future<void> main() async {
  const config = DomainConfig(debugMode: !bool.fromEnvironment('dart.vm.product'));
  await bootstrapApp(config: config);
}
