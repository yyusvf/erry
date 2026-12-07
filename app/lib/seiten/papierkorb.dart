import 'dart:io';

import 'package:erry_core/erry_core.dart';
import 'package:erry_ui/erry_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:lucide_icons_flutter/lucide_icons_300.dart';

import '../sicherung.dart';
import '../umgebung.dart';

/// Papierkorb: 30 Tage sichtbar, wiederherstellbar (KONZEPT.md, 9).
class PapierkorbSeite extends StatefulWidget {
  const PapierkorbSeite({super.key});

  @override
  State<PapierkorbSeite> createState() => _PapierkorbSeiteState();
}

class _PapierkorbSeiteState extends State<PapierkorbSeite> {
  late Future<List<Papierkorbfaehig>> _liste;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _liste = Umgebung.daten(context).papierkorb();
  }

  @override
  Widget build(BuildContext context) {
    final c = ErryTheme.of(context);
    final daten = Umgebung.daten(context);
    return FutureBuilder<List<Papierkorbfaehig>>(
      future: _liste,
      builder: (context, s) {
        final liste = s.data ?? const [];
        return StreamBuilder<List<Projekt>>(
          stream: daten.projekte(),
          builder: (context, sp) {
            final projekte = {for (final p in sp.data ?? <Projekt>[]) p.id: p};
            return ListView(
              padding: EdgeInsets.all(
                ErryAccess.touch(context) ? ErrySpace.x4 : ErrySpace.x8,
              ),
              children: [
                Text(
                  'Papierkorb',
                  style: ErryText.projekttitel.copyWith(color: c.text1),
                ),
                const SizedBox(height: ErrySpace.x2),
                Text(
                  'Gelöschtes bleibt 30 Tage sichtbar. Endgültig gelöscht '
                  'wird nie.',
                  style: ErryText.oberflaeche.copyWith(color: c.text2),
                ),
                const SizedBox(height: ErrySpace.x6),
                if (s.hasData && liste.isEmpty)
                  Text(
                    'Der Papierkorb ist leer.',
                    style: ErryText.oberflaeche.copyWith(color: c.text3),
                  ),
                for (final e in liste)
                  _Eintrag(
                    eintrag: e,
                    projekt: switch (e) {
                      Seite(:final projektId) => projekte[projektId],
                      Aufgabe(:final projektId) => projekte[projektId],
                      _ => null,
                    },
                    onWiederherstellen: () async {
                      switch (e) {
                        case Projekt(:final id):
                          await daten.projektWiederherstellen(id);
                        case Seite(:final id):
                          await daten.seiteWiederherstellen(id);
                        case Aufgabe(:final id):
                          await daten.aufgabeWiederherstellen(id);
                        case EingangEintrag(:final id):
                          await daten.eingangWiederherstellen(id);
                      }
                      final neu = daten.papierkorb();
                      setState(() {
                        _liste = neu;
                      });
                    },
                  ),
                const _Sicherungen(),
              ],
            );
          },
        );
      },
    );
  }
}

class _Eintrag extends StatelessWidget {
  const _Eintrag({
    required this.eintrag,
    required this.projekt,
    required this.onWiederherstellen,
  });

  final Papierkorbfaehig eintrag;
  final Projekt? projekt;
  final VoidCallback onWiederherstellen;

  @override
  Widget build(BuildContext context) {
    final c = ErryTheme.of(context);
    final e = eintrag;
    final (icon, titel, art) = switch (e) {
      Projekt(:final name) => (LucideIcons300.folder, name, 'Projekt'),
      Seite(:final titel, :final art) => (
        art == SeitenArt.board
            ? LucideIcons300.layoutDashboard
            : LucideIcons300.fileText,
        titel,
        art == SeitenArt.board ? 'Board' : 'Text',
      ),
      Aufgabe(:final titel) => (LucideIcons300.squareCheck, titel, 'Aufgabe'),
      EingangEintrag(:final inhalt, :final angaben) => (
        LucideIcons300.inbox,
        (angaben['titel'] as String?)?.isNotEmpty ?? false
            ? angaben['titel']! as String
            : inhalt,
        'Eingang',
      ),
      _ => (LucideIcons300.file, '?', ''),
    };
    final tage = DateTime.now().difference(e.geloeschtAm!).inDays;
    final wann = switch (tage) {
      0 => 'heute gelöscht',
      1 => 'gestern gelöscht',
      _ => 'vor $tage Tagen gelöscht',
    };
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: ErrySpace.x1),
      child: Row(
        children: [
          Icon(icon, size: 16, color: c.text2),
          const SizedBox(width: ErrySpace.x3),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  titel,
                  style: ErryText.oberflaeche.copyWith(color: c.text1),
                ),
                Text(
                  [art, ?projekt?.name, wann].join(' · '),
                  style: ErryText.klein.copyWith(color: c.text3),
                ),
              ],
            ),
          ),
          ErryKnopf(
            label: 'Wiederherstellen',
            erhaben: true,
            hinweis: 'Wiederherstellen $titel',
            onTap: onWiederherstellen,
          ),
        ],
      ),
    );
  }
}

/// Sicherungen (PHASE-1.md, Schritt 10): täglich automatisch; hier lassen
/// sie sich sofort anlegen und einspielen.
class _Sicherungen extends StatefulWidget {
  const _Sicherungen();

  @override
  State<_Sicherungen> createState() => _SicherungenState();
}

class _SicherungenState extends State<_Sicherungen> {
  Future<List<File>>? _dateien;
  String? _meldung;
  bool _beschaeftigt = false;

  Sicherung? get _sicherung => Umgebung.dienste_(context).sicherung;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _dateien ??= _sicherung?.liste();
  }

  Future<void> _jetzt() async {
    final s = _sicherung;
    if (s == null || _beschaeftigt) return;
    setState(() => _beschaeftigt = true);
    await s.jetzt();
    if (!mounted) return;
    setState(() {
      _beschaeftigt = false;
      _meldung = 'Gesichert.';
      _dateien = s.liste();
    });
  }

  Future<void> _einspielen(File f) async {
    final s = _sicherung;
    if (s == null) return;
    final d = Sicherung.datum(f);
    final ok = await erryDialogZeigen<bool>(
      context,
      titel: 'Sicherung einspielen?',
      inhalt: (ctx, schliessen) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            'Alles, was seit dem ${d == null ? '?' : '${d.day}.${d.month}.${d.year}'} '
            'verloren ging, kommt zurück. Was du seitdem geändert hast, '
            'bleibt so, wie es ist. Nichts wird gelöscht.',
            style: ErryText.oberflaeche.copyWith(
              color: ErryTheme.of(ctx).text1,
            ),
          ),
          ErryDialogKnoepfe(
            haupt: 'Einspielen',
            onHaupt: () => schliessen(true),
            onAbbrechen: schliessen,
          ),
        ],
      ),
    );
    if (ok != true || !mounted) return;
    setState(() => _beschaeftigt = true);
    try {
      final n = await s.einspielen(f);
      _meldung = 'Eingespielt ($n Einträge geprüft).';
    } on Object {
      _meldung = 'Diese Datei ist keine lesbare Erry-Sicherung.';
    }
    if (mounted) setState(() => _beschaeftigt = false);
  }

  @override
  Widget build(BuildContext context) {
    final c = ErryTheme.of(context);
    final s = _sicherung;
    return Padding(
      padding: const EdgeInsets.only(top: ErrySpace.x8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Sicherungen',
            style: ErryText.zwischenueberschrift.copyWith(color: c.text1),
          ),
          const SizedBox(height: ErrySpace.x2),
          Text(
            s == null
                ? 'Im Beispiel-Modus wird nicht gesichert.'
                : 'Jeden Tag automatisch: auf diesem Gerät und – wenn mit '
                      'Google verbunden – im Drive unter Erry/Sicherungen. '
                      'Einspielen holt Fehlendes zurück, Neueres bleibt.',
            style: ErryText.oberflaeche.copyWith(color: c.text2),
          ),
          if (s != null) ...[
            const SizedBox(height: ErrySpace.x3),
            Row(
              children: [
                ErryKnopf(
                  icon: LucideIcons300.archive,
                  label: 'Jetzt sichern',
                  erhaben: true,
                  hinweis: 'Jetzt sichern',
                  onTap: _beschaeftigt ? null : _jetzt,
                ),
                if (_meldung != null) ...[
                  const SizedBox(width: ErrySpace.x3),
                  Text(
                    _meldung!,
                    style: ErryText.klein.copyWith(color: c.text2),
                  ),
                ],
              ],
            ),
            const SizedBox(height: ErrySpace.x3),
            FutureBuilder<List<File>>(
              future: _dateien,
              builder: (context, sd) => Column(
                children: [
                  for (final f in (sd.data ?? const <File>[]).take(10))
                    SizedBox(
                      height: ErrySize.zeile(context),
                      child: Row(
                        children: [
                          Icon(
                            LucideIcons300.fileArchive,
                            size: 16,
                            color: c.text2,
                          ),
                          const SizedBox(width: ErrySpace.x3),
                          Expanded(
                            child: Text(
                              f.uri.pathSegments.last,
                              style: ErryText.ziffern(ErryText.oberflaeche)
                                  .copyWith(color: c.text1),
                            ),
                          ),
                          Text(
                            '${(f.lengthSync() / 1024).ceil()} KB',
                            style: ErryText.ziffern(ErryText.klein)
                                .copyWith(color: c.text3),
                          ),
                          const SizedBox(width: ErrySpace.x3),
                          ErryKnopf(
                            label: 'Einspielen',
                            hinweis: 'Einspielen ${f.uri.pathSegments.last}',
                            onTap: _beschaeftigt ? null : () => _einspielen(f),
                          ),
                        ],
                      ),
                    ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}
