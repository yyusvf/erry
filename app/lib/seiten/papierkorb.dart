import 'package:erry_core/erry_core.dart';
import 'package:erry_ui/erry_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:lucide_icons_flutter/lucide_icons_300.dart';

import '../umgebung.dart';
import 'gemeinsam.dart';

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
        if (s.hasData && liste.isEmpty) {
          return const LeerHinweis(
            icon: LucideIcons300.trash2,
            titel: 'Papierkorb ist leer',
            text:
                'Gelöschtes bleibt hier 30 Tage sichtbar und lässt sich '
                'wiederherstellen.',
          );
        }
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
                      }
                      final neu = daten.papierkorb();
                      setState(() {
                        _liste = neu;
                      });
                    },
                  ),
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
