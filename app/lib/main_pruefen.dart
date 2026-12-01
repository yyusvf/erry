import 'package:flutter/widgets.dart';
import 'package:flutter_driver/driver_extension.dart';

import 'main.dart';

/// Prüffassung: Steuerungszugang (Flutter Driver), eigene Datenbank
/// „erry_pruefen“, kein Google. Deine echten Daten bleiben unberührt.
/// Dunkelmodus mit --dart-define=ERRY_DUNKEL=true.
Future<void> main() async {
  enableFlutterDriverExtension();
  await erryStarten(
    datenbank: 'erry_pruefen',
    google: false,
    modus: const bool.fromEnvironment('ERRY_DUNKEL')
        ? Brightness.dark
        : Brightness.light,
  );
}
