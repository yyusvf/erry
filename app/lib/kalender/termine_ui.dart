import 'package:erry_core/erry_core.dart';
import 'package:erry_ui/erry_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:lucide_icons_flutter/lucide_icons_300.dart';

import '../umgebung.dart';

String _zwei(int n) => n.toString().padLeft(2, '0');

/// „10:00“ für einen Zeitpunkt.
String uhrzeit(DateTime d) => '${_zwei(d.hour)}:${_zwei(d.minute)}';

/// Zeit eines Termins für eine Liste: „10:00–12:00“ oder „ganztägig“.
String terminZeit(Termin t) =>
    t.ganztaegig ? 'ganztägig' : '${uhrzeit(t.start)}–${uhrzeit(t.ende)}';

/// Projekt-Farbe als Punkt, falls zugeordnet.
ProjektFarbe projektFarbe(Projekt p) =>
    ProjektFarbe.values[p.farbe % ProjektFarbe.values.length];

/// Kontextmenü eines Termins: einem Projekt zuordnen oder lösen.
void terminMenue(
  BuildContext context,
  Offset pos,
  Termin t,
  List<Projekt> projekte, {
  required bool vonHand,
}) {
  final daten = Umgebung.daten(context);
  erryMenueZeigen(context, pos, [
    for (final p in projekte)
      MenueEintrag(
        'Zu „${p.name}“',
        () => daten.terminZuordnen(t.id, p.id),
        icon: LucideIcons300.folderInput,
      ),
    if (vonHand)
      MenueEintrag(
        'Zuordnung lösen',
        () => daten.terminZuordnen(t.id, null),
        icon: LucideIcons300.unlink,
      ),
  ]);
}

/// Eine Zeile mit einem Termin: Zeit, Titel, Ort, Projekt.
class TerminZeile extends StatelessWidget {
  const TerminZeile({
    required this.termin,
    required this.projekt,
    required this.projekte,
    required this.vonHand,
    this.zeitBreite = 88,
    this.mitProjekt = true,
    this.zeitText,
    super.key,
  });

  /// Statt der Uhrzeit, z. B. „morgen 10:00“ in der Übersicht.
  final String? zeitText;

  final Termin termin;
  final Projekt? projekt;
  final List<Projekt> projekte;
  final bool vonHand;
  final double zeitBreite;
  final bool mitProjekt;

  @override
  Widget build(BuildContext context) {
    final c = ErryTheme.of(context);
    final nav = Umgebung.nav(context);
    final p = projekt;
    final vorbei = termin.ende.isBefore(DateTime.now());
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: p == null ? null : () => nav.uebersicht(p.id),
      onSecondaryTapDown: (d) => terminMenue(
        context,
        d.globalPosition,
        termin,
        projekte,
        vonHand: vonHand,
      ),
      onLongPressStart: (d) => terminMenue(
        context,
        d.globalPosition,
        termin,
        projekte,
        vonHand: vonHand,
      ),
      child: KeyedSubtree(
        key: ValueKey('termin:${termin.titel}'),
        child: SizedBox(
          height: ErrySize.zeile(context),
          child: Row(
            children: [
              SizedBox(
                width: zeitBreite,
                child: Text(
                  zeitText ?? terminZeit(termin),
                  maxLines: 1,
                  style: ErryText.ziffern(ErryText.klein)
                      .copyWith(color: vorbei ? c.text3 : c.text2),
                ),
              ),
              Expanded(
                child: Text.rich(
                  TextSpan(
                    text: termin.titel,
                    style: ErryText.oberflaeche.copyWith(
                      color: vorbei ? c.text3 : c.text1,
                    ),
                    children: [
                      if (termin.ort.isNotEmpty)
                        TextSpan(
                          text: '  ${termin.ort}',
                          style: ErryText.klein.copyWith(color: c.text3),
                        ),
                    ],
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              if (mitProjekt && p != null) ProjektMarke(projekt: p),
            ],
          ),
        ),
      ),
    );
  }
}

/// Kleiner Projekt-Hinweis rechts in einer Zeile: Punkt und Name.
class ProjektMarke extends StatelessWidget {
  const ProjektMarke({required this.projekt, super.key});

  final Projekt projekt;

  @override
  Widget build(BuildContext context) {
    final c = ErryTheme.of(context);
    return Padding(
      padding: const EdgeInsets.only(left: ErrySpace.x3),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          ErryProjektPunkt(projektFarbe(projekt)),
          const SizedBox(width: 6),
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 140),
            child: Text(
              projekt.name,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: ErryText.klein.copyWith(color: c.text3),
            ),
          ),
        ],
      ),
    );
  }
}
