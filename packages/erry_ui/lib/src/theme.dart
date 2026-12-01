import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

import 'colors.dart';

/// Stellt die passenden [ErryColors] für hell oder dunkel bereit.
///
/// Erry nutzt kein Material-Design. Alles liest seine Farben über
/// `ErryTheme.of(context)`.
class ErryTheme extends InheritedWidget {
  const ErryTheme({
    required this.colors,
    required this.brightness,
    required super.child,
    super.key,
  });

  final ErryColors colors;
  final Brightness brightness;

  /// Farben für die aktuelle Umgebung.
  static ErryColors of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<ErryTheme>()!.colors;

  static Brightness brightnessOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<ErryTheme>()!.brightness;

  @override
  bool updateShouldNotify(ErryTheme oldWidget) =>
      colors != oldWidget.colors || brightness != oldWidget.brightness;
}

/// Wählt automatisch hell oder dunkel nach Systemeinstellung, außer
/// [brightnessOverride] ist gesetzt.
class ErryThemeScope extends StatelessWidget {
  const ErryThemeScope({
    required this.child,
    this.brightnessOverride,
    super.key,
  });

  final Widget child;
  final Brightness? brightnessOverride;

  @override
  Widget build(BuildContext context) {
    final brightness =
        brightnessOverride ?? MediaQuery.platformBrightnessOf(context);
    final colors = brightness == Brightness.dark
        ? ErryColors.dark
        : ErryColors.light;
    return ErryTheme(colors: colors, brightness: brightness, child: child);
  }
}

/// Liest die Systemeinstellungen „Transparenz reduzieren“ und
/// „Bewegung reduzieren“ (docs/STIL.md, Abschnitte 4 und 11).
abstract final class ErryAccess {
  /// Flutter meldet „Transparenz reduzieren“ derzeit nicht auf allen
  /// Plattformen. Bis zur eigenen Anbindung (Phase 0, Schritt 3) gilt
  /// hoher Kontrast als Ersatzsignal.
  static bool reduceTransparency(BuildContext context) =>
      MediaQuery.highContrastOf(context);

  static bool reduceMotion(BuildContext context) =>
      MediaQuery.disableAnimationsOf(context);

  /// Bedienung mit dem Finger (iPhone): größere Zeilen, langes Drücken.
  static bool touch(BuildContext context) => switch (defaultTargetPlatform) {
    TargetPlatform.iOS || TargetPlatform.android => true,
    _ => false,
  };
}
