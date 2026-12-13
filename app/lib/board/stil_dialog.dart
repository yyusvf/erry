import 'package:erry_ui/erry_ui.dart';
import 'package:flutter/widgets.dart';

/// Name und Geltung eines neuen benannten Stils (PHASE-4.md, Schritt 6).
typedef StilWahl = ({String name, bool projekt});

Future<StilWahl?> stilNameFragen(BuildContext context) =>
    erryDialogZeigen<StilWahl>(
      context,
      titel: 'Als Stil speichern',
      inhalt: (ctx, schliessen) => _StilName(schliessen: schliessen),
    );

class _StilName extends StatefulWidget {
  const _StilName({required this.schliessen});

  final void Function([StilWahl?]) schliessen;

  @override
  State<_StilName> createState() => _StilNameState();
}

class _StilNameState extends State<_StilName> {
  var _name = '';
  var _projekt = true;

  void _fertig() {
    // Das Namensfeld übernimmt seinen Text beim Verlassen.
    FocusManager.instance.primaryFocus?.unfocus();
    final n = _name.trim();
    if (n.isEmpty) return;
    widget.schliessen((name: n, projekt: _projekt));
  }

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    mainAxisSize: MainAxisSize.min,
    children: [
      ErryPanelZeile(
        'Name',
        ErryTextFeld(
          wert: '',
          platzhalter: 'z. B. Bildunterschrift',
          hinweis: 'stilname',
          onFertig: (t) => setState(() => _name = t),
        ),
      ),
      const SizedBox(height: ErryPanel.zeilenAbstand),
      ErryPanelZeile(
        'Gilt für',
        ErryWahl<bool>(
          wert: _projekt,
          optionen: const [
            ErryOption(true, text: 'Projekt', hinweis: 'stil:projekt'),
            ErryOption(false, text: 'Alle', hinweis: 'stil:app'),
          ],
          onWahl: (v) => setState(() => _projekt = v),
        ),
      ),
      Padding(
        padding: const EdgeInsets.only(top: ErrySpace.x6),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.end,
          children: [
            ErryKnopf(label: 'Abbrechen', onTap: widget.schliessen),
            const SizedBox(width: ErrySpace.x2),
            ErryKnopf(label: 'Speichern', aktiv: true, onTap: _fertig),
          ],
        ),
      ),
    ],
  );
}
