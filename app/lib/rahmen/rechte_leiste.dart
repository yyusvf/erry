import 'package:erry_ui/erry_ui.dart';
import 'package:flutter/widgets.dart';

import '../aufgaben/aufgaben_liste.dart';
import '../kalender/projekt_termine.dart';
import '../navigation.dart';
import '../umgebung.dart';

/// Rechte Leiste neben offenen Seiten (Feedback-Runde 1, STIL.md, 2): eine
/// angedockte Spalte mit Reitern für Aufgaben, Termine und – nur auf Boards –
/// Einstellungen. Die Knöpfe oben rechts in der Topbar öffnen sie.
class RechteLeiste extends StatelessWidget {
  const RechteLeiste({required this.projektId, this.einstellungen, super.key});

  final String projektId;

  /// Inhalt des Reiters „Einstellungen“; `null` auf Text-Seiten.
  final WidgetBuilder? einstellungen;

  @override
  Widget build(BuildContext context) {
    final c = ErryTheme.of(context);
    final nav = Umgebung.nav(context);
    final reduziert = ErryAccess.reduceMotion(context);
    var reiter = nav.rechts;
    if (reiter == RechterReiter.einstellungen && einstellungen == null) {
      reiter = null;
    }
    const breite = ErrySize.rechteLeiste + 1; // mit Haarlinie
    return AnimatedContainer(
      duration: reduziert ? ErryMotion.reduziert : ErryMotion.seitenleiste,
      curve: ErryMotion.seitenleisteKurve,
      width: reiter == null ? 0 : breite,
      child: ClipRect(
        child: OverflowBox(
          alignment: Alignment.topLeft,
          minWidth: breite,
          maxWidth: breite,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const ErryHairline(vertical: true),
              Expanded(
                child: ColoredBox(
                  color: c.rahmen,
                  child: reiter == null
                      ? const SizedBox()
                      : Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            _Reiter(
                              offen: reiter,
                              mitEinstellungen: einstellungen != null,
                            ),
                            const ErryHairline(),
                            Expanded(
                              child: KeyedSubtree(
                                key: ValueKey('rechts:${reiter.name}'),
                                child: switch (reiter) {
                                  RechterReiter.einstellungen => Builder(
                                    builder: einstellungen!,
                                  ),
                                  RechterReiter.aufgaben => _Rollen(
                                    AufgabenListe(projektId: projektId),
                                  ),
                                  RechterReiter.termine => _Rollen(
                                    ProjektTermine(projektId: projektId),
                                  ),
                                },
                              ),
                            ),
                          ],
                        ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Rollen extends StatelessWidget {
  const _Rollen(this.inhalt);

  final Widget inhalt;

  @override
  Widget build(BuildContext context) => SingleChildScrollView(
    padding: const EdgeInsets.all(ErrySpace.x2),
    child: inhalt,
  );
}

/// Kopf der Leiste: die Reiter als Knopfreihe, der offene als Aktiv-Karte.
class _Reiter extends StatelessWidget {
  const _Reiter({required this.offen, required this.mitEinstellungen});

  final RechterReiter offen;
  final bool mitEinstellungen;

  static const _namen = {
    RechterReiter.aufgaben: 'Aufgaben',
    RechterReiter.termine: 'Termine',
    RechterReiter.einstellungen: 'Einstellungen',
  };

  @override
  Widget build(BuildContext context) {
    final nav = Umgebung.nav(context);
    return Padding(
      padding: const EdgeInsets.all(ErrySpace.x2),
      child: Row(
        children: [
          for (final r in RechterReiter.values)
            if (r != RechterReiter.einstellungen || mitEinstellungen)
              Expanded(
                child: KeyedSubtree(
                  key: ValueKey('reiter:${r.name}'),
                  child: ErryKnopf(
                    label: _namen[r],
                    aktiv: r == offen,
                    breite: double.infinity,
                    // Nur wechseln: Schließen geht über die Topbar.
                    onTap: r == offen ? () {} : () => nav.rechtsZeigen(r),
                  ),
                ),
              ),
        ],
      ),
    );
  }
}
