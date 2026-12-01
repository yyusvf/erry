import 'package:erry_ui/erry_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:lucide_icons_flutter/lucide_icons_300.dart';

/// Nur das Datum, ohne Uhrzeit.
DateTime tag(DateTime d) => DateTime(d.year, d.month, d.day);

const _wochentage = ['Mo', 'Di', 'Mi', 'Do', 'Fr', 'Sa', 'So'];
const _monate = [
  'Jan',
  'Feb',
  'März',
  'Apr',
  'Mai',
  'Juni',
  'Juli',
  'Aug',
  'Sep',
  'Okt',
  'Nov',
  'Dez',
];
const _monateLang = [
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

/// Kurz und menschlich: „heute“, „morgen“, „gestern“, „Fr“ (diese Woche),
/// sonst „3. Dez“ bzw. „3. Dez 2027“.
String datumKurz(DateTime d, [DateTime? jetzt]) {
  final heute = tag(jetzt ?? DateTime.now());
  final t = tag(d);
  final diff = t.difference(heute).inDays;
  if (diff == 0) return 'heute';
  if (diff == 1) return 'morgen';
  if (diff == -1) return 'gestern';
  if (diff > 1 && diff < 7) return _wochentage[t.weekday - 1];
  final jahr = t.year == heute.year ? '' : ' ${t.year}';
  return '${t.day}. ${_monate[t.month - 1]}$jahr';
}

/// „3. Dez“ ohne Jahr.
String tagUndMonat(DateTime d) => '${d.day}. ${_monate[d.month - 1]}';

/// Was ein Datums-Dialog zurückgibt.
sealed class DatumWahl {
  const DatumWahl();
}

class DatumGesetzt extends DatumWahl {
  const DatumGesetzt(this.datum);
  final DateTime datum;
}

class DatumEntfernt extends DatumWahl {
  const DatumEntfernt();
}

/// Kalender-Dialog (STIL.md): Schnellwahl und Monatsansicht.
/// Gibt `null` zurück, wenn abgebrochen.
Future<DatumWahl?> datumWaehlen(
  BuildContext context, {
  required String titel,
  DateTime? aktuell,
}) => erryDialogZeigen<DatumWahl>(
  context,
  titel: titel,
  breite: 320,
  inhalt: (ctx, schliessen) =>
      _Kalender(aktuell: aktuell, waehlen: (w) => schliessen(w)),
);

class _Kalender extends StatefulWidget {
  const _Kalender({required this.aktuell, required this.waehlen});

  final DateTime? aktuell;
  final void Function(DatumWahl) waehlen;

  @override
  State<_Kalender> createState() => _KalenderState();
}

class _KalenderState extends State<_Kalender> {
  late DateTime _monat = DateTime(
    (widget.aktuell ?? DateTime.now()).year,
    (widget.aktuell ?? DateTime.now()).month,
  );

  @override
  Widget build(BuildContext context) {
    final c = ErryTheme.of(context);
    final heute = tag(DateTime.now());
    final naechsterMontag = heute.add(Duration(days: 8 - heute.weekday));
    void setzen(DateTime d) => widget.waehlen(DatumGesetzt(tag(d)));

    final erster = DateTime(_monat.year, _monat.month);
    final versatz = erster.weekday - 1;
    final tage = DateTime(_monat.year, _monat.month + 1, 0).day;
    final zellen = <Widget>[
      for (final w in _wochentage)
        Center(
          child: Text(w, style: ErryText.beschriftung.copyWith(color: c.text3)),
        ),
      for (var i = 0; i < versatz; i++) const SizedBox(),
      for (var d = 1; d <= tage; d++)
        _Tag(
          datum: DateTime(_monat.year, _monat.month, d),
          heute: heute,
          gewaehlt:
              widget.aktuell != null &&
              tag(widget.aktuell!) == DateTime(_monat.year, _monat.month, d),
          onTap: setzen,
        ),
    ];
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Wrap(
          spacing: 6,
          runSpacing: 6,
          children: [
            ErryKnopf(
              label: 'Heute',
              erhaben: true,
              onTap: () => setzen(heute),
            ),
            ErryKnopf(
              label: 'Morgen',
              erhaben: true,
              hinweis: 'Morgen',
              onTap: () => setzen(heute.add(const Duration(days: 1))),
            ),
            ErryKnopf(
              label: 'Nächste Woche',
              erhaben: true,
              onTap: () => setzen(naechsterMontag),
            ),
          ],
        ),
        const SizedBox(height: ErrySpace.x4),
        Row(
          children: [
            Expanded(
              child: Text(
                '${_monateLang[_monat.month - 1]} ${_monat.year}',
                style: ErryText.oberflaecheAktiv.copyWith(color: c.text1),
              ),
            ),
            ErryKnopf(
              icon: LucideIcons300.chevronLeft,
              hinweis: 'voriger Monat',
              onTap: () => setState(
                () => _monat = DateTime(_monat.year, _monat.month - 1),
              ),
            ),
            ErryKnopf(
              icon: LucideIcons300.chevronRight,
              hinweis: 'nächster Monat',
              onTap: () => setState(
                () => _monat = DateTime(_monat.year, _monat.month + 1),
              ),
            ),
          ],
        ),
        const SizedBox(height: ErrySpace.x2),
        for (var w = 0; w < zellen.length; w += 7)
          Row(
            children: [
              for (var i = w; i < w + 7; i++)
                Expanded(
                  child: SizedBox(
                    height: 34,
                    child: i < zellen.length ? zellen[i] : null,
                  ),
                ),
            ],
          ),
        if (widget.aktuell != null)
          Padding(
            padding: const EdgeInsets.only(top: ErrySpace.x3),
            child: ErryKnopf(
              label: 'Datum entfernen',
              farbe: c.ueberfaellig,
              onTap: () => widget.waehlen(const DatumEntfernt()),
            ),
          ),
      ],
    );
  }
}

class _Tag extends StatelessWidget {
  const _Tag({
    required this.datum,
    required this.heute,
    required this.gewaehlt,
    required this.onTap,
  });

  final DateTime datum;
  final DateTime heute;
  final bool gewaehlt;
  final void Function(DateTime) onTap;

  @override
  Widget build(BuildContext context) {
    final c = ErryTheme.of(context);
    final istHeute = datum == heute;
    return Center(
      child: ErryKnopf(
        label: '${datum.day}',
        breite: ErrySize.knopf + ErrySpace.x1,
        hinweis: 'tag:${datum.day}',
        aktiv: gewaehlt,
        farbe: istHeute
            ? c.ueberfaellig
            : (datum.isBefore(heute) ? c.text3 : c.text1),
        radius: ErryRadius.s,
        onTap: () => onTap(datum),
      ),
    );
  }
}
