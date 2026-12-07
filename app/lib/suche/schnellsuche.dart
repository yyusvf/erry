import 'dart:async';

import 'package:erry_core/erry_core.dart';
import 'package:erry_data/erry_data.dart';
import 'package:erry_ui/erry_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:lucide_icons_flutter/lucide_icons_300.dart';

import '../kalender/termine_ui.dart' show projektFarbe;
import '../navigation.dart';
import '../umgebung.dart';

/// Schnellsuche im Glas-Overlay (⌘K bzw. Strg+K; PHASE-1.md, Schritt 8).
/// Ohne Eingabe springt sie zu Projekten, mit Eingabe durchsucht sie
/// Projekte, Seiten samt Text und Aufgaben. ↑ ↓ wählen, ⏎ öffnet, Esc
/// schließt.
void schnellsucheZeigen(BuildContext context) {
  final overlay = Overlay.of(context);
  final daten = Umgebung.daten(context);
  final nav = Umgebung.nav(context);
  late final OverlayEntry eintrag;
  var offen = true;
  void schliessen() {
    if (!offen) return;
    offen = false;
    eintrag.remove();
  }

  eintrag = OverlayEntry(
    builder: (ctx) =>
        _Schnellsuche(daten: daten, nav: nav, schliessen: schliessen),
  );
  overlay.insert(eintrag);
}

/// Ergebnisse für [eingabe]: ohne Eingabe alle Projekte zum Springen,
/// sonst die Treffer der Volltextsuche. Mac (⌘K) und iPhone (Tab „Suche“)
/// nutzen dieselbe Liste.
Future<List<SuchZeile>> suchzeilen(
  ErryDaten d,
  Navigation nav,
  String eingabe,
) async {
  final projekte = await d.projekte().first;
  final projekt = {for (final p in projekte) p.id: p};
  final text = eingabe.trim();
  if (text.isEmpty) {
    return [
      for (final p in projekte)
        SuchZeile(
          art: TrefferArt.projekt,
          titel: p.name,
          projekt: p,
          oeffnen: () => nav.projektOeffnen(p.id),
        ),
    ];
  }
  return [
    for (final t in await d.suchen(text))
      SuchZeile(
        art: t.art,
        titel: t.titel,
        projekt: projekt[t.projektId],
        // Zeilen des Textes als eine Zeile zeigen.
        ausschnitt: t.ausschnitt.replaceAll(RegExp(r'\s*\n\s*'), ' · '),
        oeffnen: switch (t.art) {
          TrefferArt.projekt => () => nav.uebersicht(t.id),
          TrefferArt.seite => () => nav.seiteOeffnen(t.projektId, t.id),
          TrefferArt.aufgabe => () => nav.uebersicht(t.projektId),
          TrefferArt.eingang => nav.eingang,
        },
      ),
  ];
}

/// Ein Eintrag in der Ergebnisliste.
class SuchZeile {
  const SuchZeile({
    required this.art,
    required this.titel,
    required this.projekt,
    required this.oeffnen,
    this.ausschnitt = '',
  });

  final TrefferArt art;
  final String titel;
  final Projekt? projekt;
  final String ausschnitt;
  final VoidCallback oeffnen;
}

class _Schnellsuche extends StatefulWidget {
  const _Schnellsuche({
    required this.daten,
    required this.nav,
    required this.schliessen,
  });

  final ErryDaten daten;
  final Navigation nav;
  final VoidCallback schliessen;

  @override
  State<_Schnellsuche> createState() => _SchnellsucheState();
}

class _SchnellsucheState extends State<_Schnellsuche> {
  final _eingabe = TextEditingController();
  final _fokus = FocusNode();
  Timer? _warten;
  List<SuchZeile> _zeilen = const [];
  int _gewaehlt = 0;
  int _anfrage = 0;

  @override
  void initState() {
    super.initState();
    _eingabe.addListener(_geaendert);
    WidgetsBinding.instance.addPostFrameCallback((_) => _fokus.requestFocus());
    _suchen();
  }

  @override
  void dispose() {
    _warten?.cancel();
    _eingabe.dispose();
    _fokus.dispose();
    super.dispose();
  }

  void _geaendert() {
    _warten?.cancel();
    _warten = Timer(const Duration(milliseconds: 60), _suchen);
  }

  Future<void> _suchen() async {
    final nr = ++_anfrage;
    final zeilen = await suchzeilen(widget.daten, widget.nav, _eingabe.text);
    if (!mounted || nr != _anfrage) return;
    setState(() {
      _zeilen = zeilen;
      _gewaehlt = 0;
    });
  }

  void _oeffnen(int i) {
    if (i < 0 || i >= _zeilen.length) return;
    widget.schliessen();
    _zeilen[i].oeffnen();
  }

  KeyEventResult _taste(FocusNode _, KeyEvent e) {
    if (e is! KeyDownEvent && e is! KeyRepeatEvent) {
      return KeyEventResult.ignored;
    }
    final k = e.logicalKey;
    if (k == LogicalKeyboardKey.escape) {
      widget.schliessen();
    } else if (k == LogicalKeyboardKey.arrowDown) {
      setState(() => _gewaehlt = (_gewaehlt + 1).clamp(0, _zeilen.length - 1));
    } else if (k == LogicalKeyboardKey.arrowUp) {
      setState(() => _gewaehlt = (_gewaehlt - 1).clamp(0, _zeilen.length - 1));
    } else {
      return KeyEventResult.ignored;
    }
    return KeyEventResult.handled;
  }

  @override
  Widget build(BuildContext context) {
    final c = ErryTheme.of(context);
    final hoehe = MediaQuery.sizeOf(context).height;
    final leer = _eingabe.text.trim().isEmpty;
    return Stack(
      children: [
        Positioned.fill(
          child: GestureDetector(
            key: const ValueKey('suche-schliessen'),
            onTap: widget.schliessen,
            child: ErrySchleier(farbe: c.schleier),
          ),
        ),
        Positioned(
          top: hoehe * ErrySize.schnellsucheOben,
          left: 0,
          right: 0,
          child: Center(
            child: SizedBox(
              width: ErrySize.schnellsuche,
              child: Focus(
                onKeyEvent: _taste,
                child: ErryAufgleiten(
                  child: ErryGlass(
                    strength: GlassStrength.stark,
                    radius: ErryRadius.xl,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: ErrySpace.x4,
                            vertical: ErrySpace.x3,
                          ),
                          child: Row(
                            children: [
                              Icon(
                                LucideIcons300.search,
                                size: 18,
                                color: c.text2,
                              ),
                              const SizedBox(width: ErrySpace.x3),
                              Expanded(
                                child: ErryEingabe(
                                  key: const ValueKey('feld:Suche'),
                                  controller: _eingabe,
                                  fokus: _fokus,
                                  schlicht: true,
                                  platzhalter: 'Projekte, Seiten und Aufgaben durchsuchen',
                                  onSubmitted: (_) => _oeffnen(_gewaehlt),
                                ),
                              ),
                            ],
                          ),
                        ),
                        if (_zeilen.isNotEmpty || !leer) const ErryHairline(),
                        if (_zeilen.isEmpty && !leer)
                          Padding(
                            padding: const EdgeInsets.all(ErrySpace.x4),
                            child: Text(
                              'Nichts gefunden.',
                              style: ErryText.oberflaeche.copyWith(
                                color: c.text3,
                              ),
                            ),
                          ),
                        if (_zeilen.isNotEmpty)
                          ConstrainedBox(
                            constraints: BoxConstraints(
                              maxHeight: hoehe * 0.55,
                            ),
                            child: ListView.builder(
                              shrinkWrap: true,
                              padding: const EdgeInsets.all(ErrySpace.x1 + 2),
                              itemCount: _zeilen.length,
                              itemBuilder: (context, i) => TrefferZeile(
                                zeile: _zeilen[i],
                                gewaehlt: i == _gewaehlt,
                                onTap: () => _oeffnen(i),
                                onHover: () => setState(() => _gewaehlt = i),
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

/// Eine Zeile in der Ergebnisliste der Suche.
class TrefferZeile extends StatelessWidget {
  const TrefferZeile({
    required this.zeile,
    required this.gewaehlt,
    required this.onTap,
    this.onHover,
    super.key,
  });

  final SuchZeile zeile;
  final bool gewaehlt;
  final VoidCallback onTap;
  final VoidCallback? onHover;

  @override
  Widget build(BuildContext context) {
    final c = ErryTheme.of(context);
    final z = zeile;
    final icon = switch (z.art) {
      TrefferArt.projekt => LucideIcons300.folder,
      TrefferArt.seite => LucideIcons300.fileText,
      TrefferArt.aufgabe => LucideIcons300.squareCheck,
      TrefferArt.eingang => LucideIcons300.inbox,
    };
    final ort = z.art == TrefferArt.eingang ? 'Eingang' : z.projekt?.name;
    return MouseRegion(
      onEnter: (_) => onHover?.call(),
      child: GestureDetector(
        onTap: onTap,
        child: KeyedSubtree(
          key: ValueKey('treffer:${z.titel}'),
          child: ErryActiveCard(
            active: gewaehlt,
            radius: ErryRadius.m,
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: ErrySpace.x3,
                vertical: ErrySpace.x2,
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: const EdgeInsets.only(top: 2),
                    child: z.art == TrefferArt.projekt && z.projekt != null
                        ? SizedBox(
                            width: 16,
                            height: 16,
                            child: Center(
                              child: ErryProjektPunkt(projektFarbe(z.projekt!)),
                            ),
                          )
                        : Icon(icon, size: 16, color: c.text2),
                  ),
                  const SizedBox(width: ErrySpace.x3),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          z.titel,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: ErryText.oberflaecheAktiv.copyWith(
                            color: c.text1,
                          ),
                        ),
                        if (z.ausschnitt.contains(Treffer.markeAn))
                          Padding(
                            padding: const EdgeInsets.only(top: 2),
                            child: Text.rich(
                              _ausschnitt(z.ausschnitt, c),
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                      ],
                    ),
                  ),
                  if (ort != null && z.art != TrefferArt.projekt)
                    Padding(
                      padding: const EdgeInsets.only(left: ErrySpace.x3),
                      child: Text(
                        ort,
                        style: ErryText.klein.copyWith(color: c.text3),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  /// Ausschnitt mit hervorgehobenem Fundwort.
  static TextSpan _ausschnitt(String s, ErryColors c) {
    final teile = <TextSpan>[];
    final grund = ErryText.klein.copyWith(color: c.text2);
    final fund = ErryText.klein.copyWith(
      color: c.text1,
      fontWeight: FontWeight.w600,
    );
    var rest = s;
    while (rest.isNotEmpty) {
      final an = rest.indexOf(Treffer.markeAn);
      if (an < 0) {
        teile.add(TextSpan(text: rest, style: grund));
        break;
      }
      if (an > 0) {
        teile.add(TextSpan(text: rest.substring(0, an), style: grund));
      }
      final aus = rest.indexOf(Treffer.markeAus, an);
      final ende = aus < 0 ? rest.length : aus;
      teile.add(TextSpan(text: rest.substring(an + 1, ende), style: fund));
      rest = aus < 0 ? '' : rest.substring(aus + 1);
    }
    return TextSpan(children: teile);
  }
}
