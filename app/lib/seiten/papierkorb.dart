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
        return ListView(
          padding: const EdgeInsets.all(ErrySpace.x8),
          children: [
            Text(
              'Papierkorb',
              style: ErryText.projekttitel.copyWith(color: c.text1),
            ),
            const SizedBox(height: ErrySpace.x2),
            Text(
              'Gelöschtes bleibt 30 Tage sichtbar. Endgültig gelöscht wird nie.',
              style: ErryText.oberflaeche.copyWith(color: c.text2),
            ),
            const SizedBox(height: ErrySpace.x6),
            for (final e in liste)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 4),
                child: Row(
                  children: [
                    Icon(
                      e is Projekt
                          ? LucideIcons300.folder
                          : LucideIcons300.squareCheck,
                      size: 16,
                      color: c.text2,
                    ),
                    const SizedBox(width: ErrySpace.x2),
                    Expanded(
                      child: Text(switch (e) {
                        Projekt(:final name) => name,
                        Aufgabe(:final titel) => titel,
                        _ => '?',
                      }),
                    ),
                    ErryKnopf(
                      label: 'Wiederherstellen',
                      erhaben: true,
                      onTap: () async {
                        if (e is Projekt) {
                          await daten.projektWiederherstellen(e.id);
                        } else if (e is Aufgabe) {
                          await daten.aufgabeWiederherstellen(e.id);
                        }
                        setState(() => _liste = daten.papierkorb());
                      },
                    ),
                  ],
                ),
              ),
          ],
        );
      },
    );
  }
}
