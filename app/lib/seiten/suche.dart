import 'package:flutter/widgets.dart';
import 'package:lucide_icons_flutter/lucide_icons_300.dart';

import 'gemeinsam.dart';

/// Suche (PHASE-1.md, Schritt 8).
class SucheSeite extends StatelessWidget {
  const SucheSeite({super.key});

  @override
  Widget build(BuildContext context) => const LeerHinweis(
    icon: LucideIcons300.search,
    titel: 'Suche kommt bald',
    text:
        'Volltextsuche über Projekte, Text-Seiten und Aufgaben folgt in '
        'einem der nächsten Schritte.',
  );
}
