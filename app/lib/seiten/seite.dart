import 'package:erry_core/erry_core.dart';
import 'package:flutter/widgets.dart';

import '../board/board_seite.dart';
import '../umgebung.dart';
import '../text/text_seite.dart';

/// Arbeitsmodus einer Seite: Text-Seite oder Board.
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
        if (seite == null) {
          // Seite liegt im Papierkorb (z. B. auf einem anderen Gerät
          // gelöscht): zurück zur Übersicht.
          if (s.hasData) {
            WidgetsBinding.instance.addPostFrameCallback(
              (_) => Umgebung.nav(context).uebersicht(projektId),
            );
          }
          return const SizedBox();
        }
        return seite.art == SeitenArt.board
            ? BoardSeite(daten: daten, projektId: projektId, seiteId: seiteId)
            : TextSeite(daten: daten, projektId: projektId, seiteId: seiteId);
      },
    );
  }
}
