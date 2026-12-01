import 'package:erry_ui/erry_ui.dart';
import 'package:flutter/widgets.dart';

/// Ruhiger Hinweis für Bereiche, die in einem späteren Schritt kommen
/// oder noch leer sind.
class LeerHinweis extends StatelessWidget {
  const LeerHinweis({
    required this.titel,
    required this.text,
    this.icon,
    super.key,
  });

  final String titel;
  final String text;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final c = ErryTheme.of(context);
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 360),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (icon != null) Icon(icon, size: 28, color: c.text3),
            if (icon != null) const SizedBox(height: ErrySpace.x3),
            Text(
              titel,
              style: ErryText.zwischenueberschrift.copyWith(color: c.text1),
            ),
            const SizedBox(height: ErrySpace.x2),
            Text(
              text,
              textAlign: TextAlign.center,
              style: ErryText.oberflaeche.copyWith(color: c.text2),
            ),
          ],
        ),
      ),
    );
  }
}

/// Datum auf Deutsch, z. B. „Dienstag, 1. Dezember“.
String datumLang(DateTime d) {
  const tage = [
    'Montag',
    'Dienstag',
    'Mittwoch',
    'Donnerstag',
    'Freitag',
    'Samstag',
    'Sonntag',
  ];
  const monate = [
    'Januar',
    'Februar',
    'März',
    'April',
    'Mai',
    'Juni',
    'Juli',
    'August',
    'September',
    'Oktober',
    'November',
    'Dezember',
  ];
  return '${tage[d.weekday - 1]}, ${d.day}. ${monate[d.month - 1]}';
}
