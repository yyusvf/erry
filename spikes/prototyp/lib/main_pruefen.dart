import 'package:flutter_driver/driver_extension.dart';

import 'main.dart' as app;

/// Start mit Steuerungszugang (Flutter Driver), damit Claude die App über
/// den Dart- und Flutter-MCP-Server bedienen und prüfen kann.
/// Normal gestartet (lib/main.dart) ist dieser Zugang nicht aktiv.
Future<void> main() async {
  enableFlutterDriverExtension();
  await app.main();
}
