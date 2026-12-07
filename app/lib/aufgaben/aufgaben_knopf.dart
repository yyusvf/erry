import 'dart:io' show Platform;

import 'package:erry_core/erry_core.dart';
import 'package:erry_ui/erry_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:lucide_icons_flutter/lucide_icons_300.dart';

import '../navigation.dart';
import '../rahmen/panel_knopf.dart';
import '../umgebung.dart';
import 'aufgaben_liste.dart';

/// Knopf „4/9“ in der Topbar (KONZEPT.md, 4). Öffnet den Reiter Aufgaben der
/// rechten Leiste (iPhone: Panel aus Glas). Bei Überfälligem steht die Zahl rot (STIL.md, 8).
class AufgabenKnopf extends StatelessWidget {
  const AufgabenKnopf({required this.projektId, super.key});

  final String projektId;

  @override
  Widget build(BuildContext context) {
    final daten = Umgebung.daten(context);
    final c = ErryTheme.of(context);
    return StreamBuilder<List<Aufgabe>>(
      stream: daten.aufgaben(projektId),
      builder: (context, s) {
        final alle = s.data ?? const <Aufgabe>[];
        final f = AufgabenBaum(alle).projekt;
        final jetzt = DateTime.now();
        final rot = alle.any((a) => a.ueberfaellig(jetzt));
        Widget knopf(bool offen, VoidCallback umschalten) => ErryKnopf(
          icon: LucideIcons300.listChecks,
          label: f.gesamt == 0 ? null : '$f',
          erhaben: true,
          aktiv: offen,
          farbe: rot ? c.ueberfaellig : null,
          hinweis: 'Aufgaben',
          onTap: umschalten,
        );
        // Am Rechner öffnet der Knopf den Reiter der rechten Leiste, auf
        // dem iPhone ein Panel aus Glas.
        if (!Platform.isIOS) {
          final nav = Umgebung.nav(context);
          return knopf(
            nav.rechts == RechterReiter.aufgaben,
            () => nav.rechtsZeigen(RechterReiter.aufgaben),
          );
        }
        return PanelKnopf(
          name: 'aufgaben',
          inhalt: (_) => AufgabenListe(projektId: projektId),
          knopf: knopf,
        );
      },
    );
  }
}
