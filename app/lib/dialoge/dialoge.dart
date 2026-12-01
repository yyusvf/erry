import 'package:erry_core/erry_core.dart';
import 'package:erry_ui/erry_ui.dart';
import 'package:flutter/widgets.dart';

import '../umgebung.dart';

/// „Neues Projekt“ (KONZEPT.md, 4): Name, Bereich, womit es beginnt.
/// Danach öffnet sich die Übersicht des neuen Projekts.
Future<void> neuesProjektDialog(BuildContext context, {String? bereichId}) {
  final daten = Umgebung.daten(context);
  final nav = Umgebung.nav(context);
  return erryDialogZeigen<void>(
    context,
    titel: 'Neues Projekt',
    inhalt: (ctx, schliessen) => _NeuesProjekt(
      vorauswahl: bereichId,
      onAnlegen: (name, bereich, neuerBereich, art) async {
        var b = bereich;
        if (b == null) {
          final nb = await daten.neuerBereich(
            neuerBereich.trim().isEmpty ? 'Allgemein' : neuerBereich.trim(),
          );
          b = nb.id;
        }
        final anzahl = (await daten.projekte().first).length;
        final p = await daten.neuesProjekt(
          b,
          name.trim().isEmpty ? 'Neues Projekt' : name.trim(),
          farbe: anzahl % ProjektFarbe.values.length,
        );
        await daten.neueSeite(
          p.id,
          art,
          art == SeitenArt.board ? 'Board' : 'Notizen',
        );
        schliessen();
        nav.uebersicht(p.id);
      },
      onAbbrechen: schliessen,
    ),
  );
}

class _NeuesProjekt extends StatefulWidget {
  const _NeuesProjekt({
    required this.vorauswahl,
    required this.onAnlegen,
    required this.onAbbrechen,
  });

  final String? vorauswahl;
  final Future<void> Function(String, String?, String, SeitenArt) onAnlegen;
  final VoidCallback onAbbrechen;

  @override
  State<_NeuesProjekt> createState() => _NeuesProjektState();
}

class _NeuesProjektState extends State<_NeuesProjekt> {
  final _name = TextEditingController();
  final _bereichName = TextEditingController();
  final _fokus = FocusNode();
  late String? _bereich = widget.vorauswahl;
  bool _neuerBereich = false;
  SeitenArt _art = SeitenArt.board;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _fokus.requestFocus());
  }

  @override
  void dispose() {
    _name.dispose();
    _bereichName.dispose();
    _fokus.dispose();
    super.dispose();
  }

  void _anlegen() => widget.onAnlegen(
    _name.text,
    _neuerBereich ? null : _bereich,
    _bereichName.text,
    _art,
  );

  @override
  Widget build(BuildContext context) {
    final daten = Umgebung.daten(context);
    return StreamBuilder<List<Bereich>>(
      stream: daten.bereiche(),
      builder: (context, s) {
        final bereiche = s.data ?? const <Bereich>[];
        // Ohne Bereiche gleich das Feld für einen neuen Bereich zeigen.
        final neu = _neuerBereich || (s.hasData && bereiche.isEmpty);
        if (!neu && _bereich == null && bereiche.isNotEmpty) {
          _bereich = bereiche.first.id;
        }
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            const ErryFeldTitel('Name'),
            ErryEingabe(
              key: const ValueKey('feld:Name'),
              controller: _name,
              fokus: _fokus,
              platzhalter: 'Entwerfen 4',
              onSubmitted: (_) => _anlegen(),
            ),
            const SizedBox(height: ErrySpace.x4),
            const ErryFeldTitel('Bereich'),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: [
                for (final b in bereiche)
                  ErryKnopf(
                    label: b.name,
                    aktiv: !neu && _bereich == b.id,
                    radius: ErryRadius.m,
                    onTap: () => setState(() {
                      _bereich = b.id;
                      _neuerBereich = false;
                    }),
                  ),
                ErryKnopf(
                  label: '+ Neuer Bereich',
                  aktiv: neu,
                  radius: ErryRadius.m,
                  onTap: () => setState(() => _neuerBereich = true),
                ),
              ],
            ),
            if (neu) ...[
              const SizedBox(height: ErrySpace.x2),
              ErryEingabe(
                key: const ValueKey('feld:Bereich'),
                controller: _bereichName,
                platzhalter: 'Uni, Apps, Leben …',
                onSubmitted: (_) => _anlegen(),
              ),
            ],
            const SizedBox(height: ErrySpace.x4),
            const ErryFeldTitel('Beginnt mit'),
            Row(
              children: [
                ErryKnopf(
                  label: 'Board',
                  aktiv: _art == SeitenArt.board,
                  radius: ErryRadius.m,
                  onTap: () => setState(() => _art = SeitenArt.board),
                ),
                const SizedBox(width: 6),
                ErryKnopf(
                  label: 'Text',
                  aktiv: _art == SeitenArt.text,
                  radius: ErryRadius.m,
                  onTap: () => setState(() => _art = SeitenArt.text),
                ),
              ],
            ),
            ErryDialogKnoepfe(
              haupt: 'Anlegen',
              onHaupt: _anlegen,
              onAbbrechen: widget.onAbbrechen,
            ),
          ],
        );
      },
    );
  }
}

/// Allgemeiner Dialog zum Umbenennen.
Future<void> _umbenennen(
  BuildContext context, {
  required String titel,
  required String alt,
  required Future<void> Function(String) speichern,
}) => erryDialogZeigen<void>(
  context,
  titel: titel,
  inhalt: (ctx, schliessen) =>
      _Umbenennen(alt: alt, speichern: speichern, schliessen: schliessen),
);

class _Umbenennen extends StatefulWidget {
  const _Umbenennen({
    required this.alt,
    required this.speichern,
    required this.schliessen,
  });

  final String alt;
  final Future<void> Function(String) speichern;
  final void Function([void]) schliessen;

  @override
  State<_Umbenennen> createState() => _UmbenennenState();
}

class _UmbenennenState extends State<_Umbenennen> {
  late final _c = TextEditingController(text: widget.alt);
  final _fokus = FocusNode();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _fokus.requestFocus();
      _c.selection = TextSelection(baseOffset: 0, extentOffset: _c.text.length);
    });
  }

  @override
  void dispose() {
    _c.dispose();
    _fokus.dispose();
    super.dispose();
  }

  Future<void> _ok() async {
    final t = _c.text.trim();
    if (t.isNotEmpty && t != widget.alt) await widget.speichern(t);
    widget.schliessen();
  }

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      ErryEingabe(controller: _c, fokus: _fokus, onSubmitted: (_) => _ok()),
      ErryDialogKnoepfe(
        haupt: 'Sichern',
        onHaupt: _ok,
        onAbbrechen: widget.schliessen,
      ),
    ],
  );
}

Future<void> projektUmbenennen(BuildContext context, Projekt p) {
  final daten = Umgebung.daten(context);
  return _umbenennen(
    context,
    titel: 'Projekt umbenennen',
    alt: p.name,
    speichern: (n) => daten.speichernProjekt(p.kopie(name: n)),
  );
}

Future<void> bereichUmbenennen(BuildContext context, Bereich b) {
  final daten = Umgebung.daten(context);
  return _umbenennen(
    context,
    titel: 'Bereich umbenennen',
    alt: b.name,
    speichern: (n) => daten.speichernBereich(b.kopie(name: n)),
  );
}

Future<void> seiteUmbenennen(BuildContext context, Seite s) {
  final daten = Umgebung.daten(context);
  return _umbenennen(
    context,
    titel: 'Seite umbenennen',
    alt: s.titel,
    speichern: (n) => daten.speichernSeite(s.kopie(titel: n)),
  );
}

/// Farbe eines Projekts aus den 8 Projekt-Punkten wählen (STIL.md, 5).
Future<void> projektFarbeDialog(BuildContext context, Projekt p) {
  final daten = Umgebung.daten(context);
  return erryDialogZeigen<void>(
    context,
    titel: 'Farbe für „${p.name}“',
    breite: 320,
    inhalt: (ctx, schliessen) => Wrap(
      spacing: ErrySpace.x2,
      runSpacing: ErrySpace.x2,
      children: [
        for (final (i, f) in ProjektFarbe.values.indexed)
          GestureDetector(
            onTap: () async {
              await daten.speichernProjekt(p.kopie(farbe: i));
              schliessen();
            },
            child: ErryActiveCard(
              active: p.farbe == i,
              radius: ErryRadius.m,
              child: SizedBox(
                width: 56,
                height: 40,
                child: Center(
                  child: Container(
                    width: 16,
                    height: 16,
                    decoration: BoxDecoration(
                      color: f.farbe,
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ),
                ),
              ),
            ),
          ),
      ],
    ),
  );
}
