import 'package:erry_core/erry_core.dart';
import 'package:erry_ui/erry_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:lucide_icons_flutter/lucide_icons_300.dart';

import '../datum.dart';
import '../kalender/kalender_dienst.dart';
import '../kalender/termine_ui.dart';
import '../umgebung.dart';
import 'gemeinsam.dart';

const _wochentage = [
  'Montag',
  'Dienstag',
  'Mittwoch',
  'Donnerstag',
  'Freitag',
  'Samstag',
  'Sonntag',
];

/// „Heute“ – die einzige projektübergreifende Übersicht (KONZEPT.md, 4):
/// Überfälliges, was heute ansteht (Termine und Aufgaben) und die Woche.
class HeuteSeite extends StatefulWidget {
  const HeuteSeite({super.key});

  @override
  State<HeuteSeite> createState() => _HeuteSeiteState();
}

class _HeuteSeiteState extends State<HeuteSeite> {
  // Abfragen einmal anlegen, nicht bei jedem Zeichnen neu.
  late final _daten = Umgebung.daten(context);
  late final DateTime _heute = tag(DateTime.now());
  late final _projekte = _daten.projekte();
  late final _aufgaben = _daten.alleAufgaben();
  late final _termine = _daten.termine(
    von: _heute,
    bis: _heute.add(const Duration(days: 7)),
  );
  late final _regeln = _daten.kalenderRegeln();

  @override
  Widget build(BuildContext context) => StreamBuilder<List<Projekt>>(
    stream: _projekte,
    builder: (context, sp) => StreamBuilder<List<Aufgabe>>(
      stream: _aufgaben,
      builder: (context, sa) => StreamBuilder<List<Termin>>(
        stream: _termine,
        builder: (context, st) => StreamBuilder<List<KalenderRegel>>(
          stream: _regeln,
          builder: (context, sr) => _Tag(
            heute: _heute,
            projekte: sp.data ?? const [],
            aufgaben: sa.data ?? const [],
            termine: st.data ?? const [],
            regeln: sr.data ?? const [],
          ),
        ),
      ),
    ),
  );
}

class _Tag extends StatelessWidget {
  const _Tag({
    required this.heute,
    required this.projekte,
    required this.aufgaben,
    required this.termine,
    required this.regeln,
  });

  final DateTime heute;
  final List<Projekt> projekte;
  final List<Aufgabe> aufgaben;
  final List<Termin> termine;
  final List<KalenderRegel> regeln;

  @override
  Widget build(BuildContext context) {
    final c = ErryTheme.of(context);
    final jetzt = DateTime.now();
    final projekt = {for (final p in projekte) p.id: p};
    // Nur Aufgaben aus Projekten, die nicht im Papierkorb liegen.
    final offen = aufgaben.where((a) => projekt.containsKey(a.projektId));

    bool amTag(DateTime? d, DateTime t) => d != null && tag(d) == t;
    // Heute erledigte bleiben durchgestrichen stehen.
    bool sichtbar(Aufgabe a) => !a.erledigt || tag(a.erledigtAm!) == heute;

    final ueberfaellig = offen.where((a) => a.ueberfaellig(jetzt)).toList()
      ..sort((x, y) => x.faelligAm!.compareTo(y.faelligAm!));
    List<Aufgabe> aufgabenAm(DateTime t) => [
      for (final a in offen)
        if (sichtbar(a) &&
            !a.ueberfaellig(jetzt) &&
            (amTag(a.faelligAm, t) || amTag(a.geplantFuer, t)))
          a,
    ];
    List<Termin> termineAm(DateTime t) =>
        termine.where((x) => x.amTag(t)).toList();

    final tage = [for (var i = 1; i < 7; i++) heute.add(Duration(days: i))];
    final heuteTermine = termineAm(heute);
    final heuteAufgaben = aufgabenAm(heute);
    final leer =
        ueberfaellig.isEmpty &&
        heuteTermine.isEmpty &&
        heuteAufgaben.isEmpty &&
        tage.every((t) => termineAm(t).isEmpty && aufgabenAm(t).isEmpty);

    Widget terminZeile(Termin t) {
      final pid = projektFuerTermin(t, regeln);
      return TerminZeile(
        termin: t,
        projekt: projekt[pid],
        projekte: projekte,
        vonHand: regeln.any((r) => r.vonHand && r.terminId == t.id),
      );
    }

    Widget aufgabeZeile(Aufgabe a) =>
        _AufgabeZeile(aufgabe: a, projekt: projekt[a.projektId]!, jetzt: jetzt);

    return Align(
      alignment: Alignment.topCenter,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: ErrySize.lesebreite),
        child: ListView(
          padding: EdgeInsets.all(
            ErryAccess.touch(context) ? ErrySpace.x4 : ErrySpace.x8,
          ),
          children: [
            Text(
              datumLang(heute),
              style: ErryText.projekttitel.copyWith(color: c.text1),
            ),
            const _KalenderHinweis(),
            if (leer)
              const Padding(
                padding: EdgeInsets.only(top: ErrySpace.x8 * 2),
                child: LeerHinweis(
                  icon: LucideIcons300.sun,
                  titel: 'Nichts geplant',
                  text:
                      'Aufgaben, die heute fällig oder für heute geplant '
                      'sind, und deine Termine erscheinen hier.',
                ),
              ),
            if (ueberfaellig.isNotEmpty) ...[
              _Abschnitt('Überfällig', farbe: c.ueberfaellig),
              for (final a in ueberfaellig) aufgabeZeile(a),
            ],
            if (heuteTermine.isNotEmpty || heuteAufgaben.isNotEmpty) ...[
              const _Abschnitt('Heute'),
              for (final t in heuteTermine) terminZeile(t),
              if (heuteTermine.isNotEmpty && heuteAufgaben.isNotEmpty)
                const SizedBox(height: ErrySpace.x2),
              for (final a in heuteAufgaben) aufgabeZeile(a),
            ],
            if (!leer)
              for (final t in tage)
                if (termineAm(t).isNotEmpty || aufgabenAm(t).isNotEmpty) ...[
                  _Abschnitt(
                    t == heute.add(const Duration(days: 1))
                        ? 'Morgen'
                        : '${_wochentage[t.weekday - 1]}, ${tagUndMonat(t)}',
                    klein: true,
                  ),
                  for (final x in termineAm(t)) terminZeile(x),
                  for (final a in aufgabenAm(t)) aufgabeZeile(a),
                ],
          ],
        ),
      ),
    );
  }
}

class _Abschnitt extends StatelessWidget {
  const _Abschnitt(this.titel, {this.farbe, this.klein = false});

  final String titel;
  final Color? farbe;
  final bool klein;

  @override
  Widget build(BuildContext context) {
    final c = ErryTheme.of(context);
    return Padding(
      padding: EdgeInsets.only(
        top: klein ? ErrySpace.x6 : ErrySpace.x8,
        bottom: ErrySpace.x1,
      ),
      child: Text(
        titel,
        style:
            (klein ? ErryText.oberflaecheAktiv : ErryText.zwischenueberschrift)
                .copyWith(color: farbe ?? c.text1),
      ),
    );
  }
}

class _AufgabeZeile extends StatelessWidget {
  const _AufgabeZeile({
    required this.aufgabe,
    required this.projekt,
    required this.jetzt,
  });

  final Aufgabe aufgabe;
  final Projekt projekt;
  final DateTime jetzt;

  @override
  Widget build(BuildContext context) {
    final c = ErryTheme.of(context);
    final daten = Umgebung.daten(context);
    final nav = Umgebung.nav(context);
    final a = aufgabe;
    final rot = a.ueberfaellig(jetzt);
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () => nav.uebersicht(projekt.id),
      child: SizedBox(
        height: ErrySize.zeile(context),
        child: Row(
          children: [
            ErryHaken(
              key: ValueKey('heuteHaken:${a.titel}'),
              erledigt: a.erledigt,
              onTap: () => daten.speichernAufgabe(
                a.erledigt
                    ? a.kopie(erledigtEntfernen: true)
                    : a.kopie(erledigtAm: DateTime.now()),
              ),
            ),
            const SizedBox(width: ErrySpace.x2),
            Expanded(
              child: Text(
                a.titel,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: ErryText.oberflaeche.copyWith(
                  color: a.erledigt ? c.text3 : c.text1,
                  decoration: a.erledigt ? TextDecoration.lineThrough : null,
                  decorationColor: c.text3,
                ),
              ),
            ),
            if (rot && a.faelligAm != null)
              Text(
                datumKurz(a.faelligAm!, jetzt),
                style: ErryText.klein.copyWith(color: c.ueberfaellig),
              ),
            ProjektMarke(projekt: projekt),
          ],
        ),
      ),
    );
  }
}

/// Bittet um Zugriff auf den Apple Kalender, solange er fehlt.
class _KalenderHinweis extends StatelessWidget {
  const _KalenderHinweis();

  @override
  Widget build(BuildContext context) {
    final c = ErryTheme.of(context);
    final kalender = Umgebung.dienste_(context).kalender;
    return ValueListenableBuilder<KalenderZugriff>(
      valueListenable: kalender.zugriff,
      builder: (context, z, _) {
        final (text, knopf) = switch (z) {
          KalenderZugriff.offen => (
            'Deine Termine aus dem Apple Kalender hier zeigen?',
            'Erlauben',
          ),
          KalenderZugriff.verweigert => (
            'Erry darf den Kalender nicht lesen. Erlauben kannst du es in '
                'den Systemeinstellungen unter Datenschutz → Kalender.',
            null,
          ),
          _ => (null, null),
        };
        if (text == null) return const SizedBox();
        return Padding(
          padding: const EdgeInsets.only(top: ErrySpace.x4),
          child: ErryActiveCard(
            active: true,
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: ErrySpace.x3,
                vertical: ErrySpace.x2,
              ),
              child: Row(
                children: [
                  Icon(LucideIcons300.calendar, size: 16, color: c.text2),
                  const SizedBox(width: ErrySpace.x2),
                  Expanded(
                    child: Text(
                      text,
                      style: ErryText.oberflaeche.copyWith(color: c.text1),
                    ),
                  ),
                  if (knopf != null)
                    ErryKnopf(
                      label: knopf,
                      aktiv: true,
                      hinweis: 'Kalender erlauben',
                      onTap: kalender.erlauben,
                    ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
