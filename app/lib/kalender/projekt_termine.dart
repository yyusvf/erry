import 'dart:io' show Platform;

import 'package:erry_core/erry_core.dart';
import 'package:erry_ui/erry_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:lucide_icons_flutter/lucide_icons_300.dart';

import '../datum.dart';
import '../navigation.dart';
import '../rahmen/panel_knopf.dart';
import '../umgebung.dart';
import 'kalender_dienst.dart';
import 'termine_ui.dart';

/// Nächste Termine eines Projekts ab jetzt, nach Regeln und Zuordnung.
List<Termin> projektTermine(
  String projektId,
  List<Termin> termine,
  List<KalenderRegel> regeln,
) {
  final jetzt = DateTime.now();
  return [
    for (final t in termine)
      if (t.ende.isAfter(jetzt) && projektFuerTermin(t, regeln) == projektId) t,
  ];
}

/// „morgen 10:00“, „Fr 14:00“, „3. Dez“ (ganztägig).
String terminKurz(Termin t) => t.ganztaegig
    ? datumKurz(t.start)
    : '${datumKurz(t.start)} ${uhrzeit(t.start)}';

/// Liest Projekte, Termine (ab heute, gespiegelter Zeitraum) und Regeln.
/// Die Abfragen werden einmal angelegt, nicht bei jedem Zeichnen.
class _TerminDaten extends StatefulWidget {
  const _TerminDaten({required this.builder});

  final Widget Function(
    BuildContext,
    List<Projekt>,
    List<Termin>,
    List<KalenderRegel>,
  )
  builder;

  @override
  State<_TerminDaten> createState() => _TerminDatenState();
}

class _TerminDatenState extends State<_TerminDaten> {
  late final _daten = Umgebung.daten(context);
  late final _projekte = _daten.projekte();
  late final _termine = _daten.termine(
    von: tag(DateTime.now()),
    bis: tag(DateTime.now()).add(KalenderDienst.zeitraum),
  );
  late final _regeln = _daten.kalenderRegeln();

  @override
  Widget build(BuildContext context) => StreamBuilder<List<Projekt>>(
    stream: _projekte,
    builder: (context, sp) => StreamBuilder<List<Termin>>(
      stream: _termine,
      builder: (context, st) => StreamBuilder<List<KalenderRegel>>(
        stream: _regeln,
        builder: (context, sr) => widget.builder(
          context,
          sp.data ?? const [],
          st.data ?? const [],
          sr.data ?? const [],
        ),
      ),
    ),
  );
}

/// Termine in der schmalen Spalte der Übersicht (KONZEPT.md, 4).
class ProjektTermine extends StatelessWidget {
  const ProjektTermine({required this.projektId, this.anzahl, super.key});

  final String projektId;

  /// Höchstens so viele (null = alle).
  final int? anzahl;

  @override
  Widget build(BuildContext context) {
    final c = ErryTheme.of(context);
    return _TerminDaten(
      builder: (context, projekte, termine, regeln) {
        final liste = projektTermine(projektId, termine, regeln);
        final gezeigt = anzahl == null ? liste : liste.take(anzahl!).toList();
        final eigeneRegeln = regeln
            .where((r) => r.projektId == projektId && !r.vonHand)
            .toList();
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            Padding(
              padding: const EdgeInsets.only(left: ErrySpace.x2),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      'Termine',
                      style: ErryText.oberflaecheAktiv.copyWith(color: c.text1),
                    ),
                  ),
                  ErryKnopf(
                    icon: LucideIcons300.slidersHorizontal,
                    hinweis: 'Kalender-Regeln',
                    onTap: () => regelnDialog(context, projektId),
                  ),
                ],
              ),
            ),
            if (gezeigt.isEmpty)
              Padding(
                padding: const EdgeInsets.fromLTRB(
                  ErrySpace.x2,
                  ErrySpace.x1,
                  ErrySpace.x2,
                  0,
                ),
                child: Text(
                  eigeneRegeln.isEmpty
                      ? 'Welche Termine gehören dazu? Lege eine Regel fest.'
                      : 'Keine anstehenden Termine.',
                  style: ErryText.klein.copyWith(color: c.text3),
                ),
              ),
            for (final t in gezeigt)
              Padding(
                padding: const EdgeInsets.only(left: ErrySpace.x2),
                child: TerminZeile(
                  termin: t,
                  projekt: null,
                  projekte: projekte,
                  vonHand: regeln.any((r) => r.vonHand && r.terminId == t.id),
                  zeitText: terminKurz(t),
                  zeitBreite: 96,
                  mitProjekt: false,
                ),
              ),
          ],
        );
      },
    );
  }
}

/// Knopf „Di 10:00“ in der Topbar (nächster Termin des Projekts), öffnet
/// den Reiter Termine der rechten Leiste (iPhone: Panel aus Glas). Ohne anstehende Termine: nur das Kalender-Symbol.
class TerminKnopf extends StatelessWidget {
  const TerminKnopf({required this.projektId, super.key});

  final String projektId;

  @override
  Widget build(BuildContext context) => _TerminDaten(
    builder: (context, projekte, termine, regeln) {
      final naechster = projektTermine(projektId, termine, regeln).firstOrNull;
      Widget knopf(bool offen, VoidCallback umschalten) => ErryKnopf(
        icon: LucideIcons300.calendar,
        label: naechster == null ? null : terminKurz(naechster),
        erhaben: true,
        aktiv: offen,
        hinweis: 'Termine',
        onTap: umschalten,
      );
      if (!Platform.isIOS) {
        final nav = Umgebung.nav(context);
        return knopf(
          nav.rechts == RechterReiter.termine,
          () => nav.rechtsZeigen(RechterReiter.termine),
        );
      }
      return PanelKnopf(
        name: 'termine',
        inhalt: (_) => ProjektTermine(projektId: projektId),
        knopf: knopf,
      );
    },
  );
}

/// Kalender-Regeln eines Projekts (KONZEPT.md, 8): welcher Kalender und
/// welche Stichworte im Titel dazugehören.
Future<void> regelnDialog(BuildContext context, String projektId) =>
    erryDialogZeigen<void>(
      context,
      titel: 'Welche Termine gehören dazu?',
      breite: 400,
      inhalt: (ctx, schliessen) =>
          _Regeln(projektId: projektId, schliessen: schliessen),
    );

class _Regeln extends StatefulWidget {
  const _Regeln({required this.projektId, required this.schliessen});

  final String projektId;
  final void Function([void]) schliessen;

  @override
  State<_Regeln> createState() => _RegelnState();
}

class _RegelnState extends State<_Regeln> {
  final _worte = TextEditingController();
  String? _kalender;

  @override
  void dispose() {
    _worte.dispose();
    super.dispose();
  }

  List<String> get _stichworte => [
    for (final w in _worte.text.split(','))
      if (w.trim().isNotEmpty) w.trim(),
  ];

  Future<void> _hinzufuegen() async {
    if (_kalender == null && _stichworte.isEmpty) return;
    await Umgebung.daten(
      context,
    ).neueRegel(widget.projektId, kalender: _kalender, stichworte: _stichworte);
    _worte.clear();
    setState(() => _kalender = null);
  }

  @override
  Widget build(BuildContext context) {
    final c = ErryTheme.of(context);
    final daten = Umgebung.daten(context);
    return _TerminDaten(
      builder: (context, projekte, termine, regeln) {
        final eigene = regeln
            .where((r) => r.projektId == widget.projektId && !r.vonHand)
            .toList();
        final kalender = {for (final t in termine) t.kalender}
          ..removeWhere((k) => k.isEmpty);
        final treffer = projektTermine(widget.projektId, termine, regeln);
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            for (final r in eigene)
              SizedBox(
                height: ErrySize.zeile(context),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        [
                          if (r.kalender != null) 'Kalender „${r.kalender}“',
                          if (r.stichworte.isNotEmpty)
                            'Titel enthält ${r.stichworte.map((w) => '„$w“').join(' oder ')}',
                        ].join(' und '),
                        style: ErryText.oberflaeche.copyWith(color: c.text1),
                      ),
                    ),
                    ErryKnopf(
                      icon: LucideIcons300.x,
                      hinweis: 'Regel entfernen',
                      onTap: () => daten.speichernRegel(
                        r.kopie(geloeschtAm: DateTime.now()),
                      ),
                    ),
                  ],
                ),
              ),
            if (eigene.isNotEmpty) const SizedBox(height: ErrySpace.x4),
            const ErryFeldTitel('Aus dem Kalender'),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: [
                ErryKnopf(
                  label: 'Alle',
                  aktiv: _kalender == null,
                  radius: ErryRadius.m,
                  onTap: () => setState(() => _kalender = null),
                ),
                for (final k in kalender)
                  ErryKnopf(
                    label: k,
                    aktiv: _kalender == k,
                    radius: ErryRadius.m,
                    onTap: () => setState(() => _kalender = k),
                  ),
              ],
            ),
            const SizedBox(height: ErrySpace.x4),
            const ErryFeldTitel('Stichworte im Titel (mit Komma getrennt)'),
            ErryEingabe(
              key: const ValueKey('feld:Stichworte'),
              controller: _worte,
              platzhalter: 'Entwerfen, Korrektur, Abgabe',
              onSubmitted: (_) => _hinzufuegen(),
            ),
            const SizedBox(height: ErrySpace.x2),
            ErryKnopf(
              icon: LucideIcons300.plus,
              label: 'Regel hinzufügen',
              hinweis: 'Regel hinzufügen',
              onTap: _hinzufuegen,
            ),
            const SizedBox(height: ErrySpace.x3),
            Text(
              treffer.isEmpty
                  ? 'Noch kein Termin passt.'
                  : '${treffer.length} anstehende Termine passen. Einzelne '
                        'Termine ordnest du per Rechtsklick in „Heute“ zu.',
              style: ErryText.klein.copyWith(color: c.text3),
            ),
            ErryDialogKnoepfe(
              haupt: 'Fertig',
              onHaupt: widget.schliessen,
              onAbbrechen: widget.schliessen,
            ),
          ],
        );
      },
    );
  }
}
