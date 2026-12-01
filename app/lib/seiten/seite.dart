import 'package:erry_core/erry_core.dart';
import 'package:flutter/widgets.dart';
import 'package:lucide_icons_flutter/lucide_icons_300.dart';

import '../umgebung.dart';
import 'gemeinsam.dart';

/// Arbeitsmodus einer Seite. Text-Seiten kommen in Schritt 6,
/// das Board in Phase 2.
class SeiteAnsicht extends StatelessWidget {
  const SeiteAnsicht({
    required this.projektId,
    required this.seiteId,
    super.key,
  });

  final String projektId;
  final String seiteId;

  @override
  Widget build(BuildContext context) {
    final daten = Umgebung.daten(context);
    return StreamBuilder<List<Seite>>(
      stream: daten.seiten(projektId),
      builder: (context, s) {
        final seite = s.data?.where((x) => x.id == seiteId).firstOrNull;
        if (seite == null) return const SizedBox();
        return seite.art == SeitenArt.board
            ? const LeerHinweis(
                icon: LucideIcons300.layoutDashboard,
                titel: 'Das Board kommt in Phase 2',
                text:
                    'Die Seite ist angelegt und synchronisiert. Bilder, '
                    'PDFs und Notizen auf dem Board folgen nach Erry 0.1.',
              )
            : const LeerHinweis(
                icon: LucideIcons300.fileText,
                titel: 'Text-Seiten kommen in Schritt 6',
                text:
                    'Die Seite ist angelegt und synchronisiert. Schreiben '
                    'kannst du hier, sobald der Editor ausgewählt ist.',
              );
      },
    );
  }
}
