import 'package:erry_ui/erry_ui.dart';
import 'package:flutter/widgets.dart';

import 'musterseite.dart';

void main() {
  runApp(const ErryApp());
}

/// Erry nutzt bewusst kein Material-Design, sondern nur die eigenen
/// Bausteine aus erry_ui (docs/STIL.md).
class ErryApp extends StatefulWidget {
  const ErryApp({super.key});

  @override
  State<ErryApp> createState() => _ErryAppState();
}

class _ErryAppState extends State<ErryApp> {
  /// `null` heißt: folgt dem System.
  Brightness? _brightness;

  @override
  Widget build(BuildContext context) {
    return WidgetsApp(
      title: 'Erry',
      color: ErryColors.light.text1,
      debugShowCheckedModeBanner: false,
      builder: (context, _) => ErryThemeScope(
        brightnessOverride: _brightness,
        child: Musterseite(
          brightness: _brightness,
          onBrightnessChanged: (b) => setState(() => _brightness = b),
        ),
      ),
    );
  }
}
