import 'package:erry_ui/erry_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:lucide_icons_flutter/lucide_icons_300.dart';

import 'gemeinsam.dart';

/// „Heute“ – die einzige projektübergreifende Übersicht (KONZEPT.md, 4).
/// Aufgaben kommen in Schritt 5, Termine in Schritt 7.
class HeuteSeite extends StatelessWidget {
  const HeuteSeite({super.key});

  @override
  Widget build(BuildContext context) {
    final c = ErryTheme.of(context);
    return Padding(
      padding: const EdgeInsets.all(ErrySpace.x8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            datumLang(DateTime.now()),
            style: ErryText.projekttitel.copyWith(color: c.text1),
          ),
          const Expanded(
            child: LeerHinweis(
              icon: LucideIcons300.sun,
              titel: 'Hier steht bald dein Tag',
              text:
                  'Fällige und geplante Aufgaben und deine Termine aus dem '
                  'Apple Kalender erscheinen hier, sobald es Aufgaben und '
                  'Termine in Erry gibt.',
            ),
          ),
        ],
      ),
    );
  }
}
