import 'dart:math' as math;

import 'package:erry_board/erry_board.dart';
import 'package:erry_core/erry_core.dart';
import 'package:erry_ui/erry_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:lucide_icons_flutter/lucide_icons_300.dart';

/// Einstellungs-Panel rechts neben dem Board (KONZEPT.md, 6; STIL.md, 2
/// und 9): alle Eigenschaften der Auswahl in einklappbaren Abschnitten.
/// Unterschiedliche Werte einer Mehrfachauswahl stehen als „gemischt“.
class EinstellungsPanel extends StatefulWidget {
  const EinstellungsPanel({
    required this.auswahl,
    required this.onAendern,
    required this.onStandard,
    this.onAnordnen,
    this.titel,
    this.teile,
    this.ohneAuswahl,
    this.ebenen = const [],
    this.auswahlEbene,
    this.onInEbene,
    this.stile = const [],
    this.stilId,
    this.abweichend = 0,
    this.onStil,
    this.onStilSpeichern,
    this.onStilZuruecksetzen,
    this.onStilUebernehmen,
    this.onStilLoeschen,
    super.key,
  });

  /// Ausrichten und Verteilen der Auswahl (ab zwei Elementen).
  final void Function(Anordnen wie)? onAnordnen;

  /// Ausgewählte Elemente (leer: nichts ausgewählt). Bei Gruppen ihr
  /// Inhalt, damit sich der Stil aller Teile auf einmal einstellen lässt.
  final List<BoardElement> auswahl;

  /// Benannte Stile (PHASE-4.md, 6): verfügbare Stile, der gemeinsame
  /// Stil der Auswahl (null: keiner oder gemischt) und wie viele Werte
  /// davon abweichen.
  final List<BenannterStil> stile;
  final String? stilId;
  final int abweichend;
  final ValueChanged<BenannterStil?>? onStil;
  final VoidCallback? onStilSpeichern;
  final VoidCallback? onStilZuruecksetzen;
  final VoidCallback? onStilUebernehmen;
  final VoidCallback? onStilLoeschen;

  /// Inhalt, solange nichts ausgewählt ist (die Ebenen-Liste).
  final Widget? ohneAuswahl;

  /// Ebenen des Boards (unten nach oben) und die der Auswahl (null:
  /// gemischt); ab zwei Ebenen gibt es den Abschnitt „Ebene“.
  final List<BoardElement> ebenen;
  final String? auswahlEbene;
  final ValueChanged<String>? onInEbene;

  /// Überschrift statt der Elementart (z. B. „Gruppe“).
  final String? titel;

  /// Wie viele Dinge ausgewählt sind (eine Gruppe zählt einmal); ab zwei
  /// gibt es „Anordnen“.
  final int? teile;

  /// Felder aller ausgewählten Elemente ändern (ein Schritt fürs
  /// Rückgängigmachen); Stil-Werte als `s.<name>`.
  final void Function(String name, Map<String, Object?> neu) onAendern;

  /// Stil des ausgewählten Elements als Standard festlegen; [projekt]:
  /// nur für dieses Projekt, sonst für die ganze App. Liefert eine kurze
  /// Bestätigung.
  final Future<String> Function({required bool projekt}) onStandard;

  @override
  State<EinstellungsPanel> createState() => _EinstellungsPanelState();
}

class _EinstellungsPanelState extends State<EinstellungsPanel> {
  final _zu = <String>{};
  String? _bestaetigt;
  final _standardKnopf = GlobalKey();

  List<BoardElement> get _a => widget.auswahl;

  @override
  void didUpdateWidget(EinstellungsPanel alt) {
    super.didUpdateWidget(alt);
    final vorher = {for (final e in alt.auswahl) e.id};
    final jetzt = {for (final e in _a) e.id};
    if (vorher.length != jetzt.length || !vorher.containsAll(jetzt)) {
      _bestaetigt = null;
    }
  }

  /// Gemeinsamer Wert aller ausgewählten Elemente, sonst null (gemischt).
  T? _gemeinsam<T>(T Function(BoardElement) f) {
    final v = f(_a.first);
    return _a.every((e) => f(e) == v) ? v : null;
  }

  bool _alle(bool Function(BoardElement) f) => _a.every(f);

  void _stil(String name, String schluessel, Object? wert) =>
      widget.onAendern(name, {'s.$schluessel': wert});

  Widget _abschnitt(String titel, List<Widget> kinder) => ErryAbschnitt(
    titel: titel,
    offen: !_zu.contains(titel),
    onUmschalten: () => setState(() {
      if (!_zu.remove(titel)) _zu.add(titel);
    }),
    children: kinder,
  );

  static const _ohneBezeichnung = <String, String>{
    'text': 'Text',
    'notiz': 'Notiz',
    'form': 'Form',
    'bild': 'Bild',
    'pdf': 'PDF-Seite',
    'datei': 'Datei',
    'link': 'Link',
    'rahmen': 'Rahmen',
    'gruppe': 'Gruppe',
    'freihand': 'Freihand',
  };

  String get _titel {
    if (widget.titel case final t?) return t;
    if (_a.length > 1) return '${_a.length} Elemente';
    final e = _a.single;
    if (e.art == ElementArt.form) {
      return switch (e.inhalt) {
        'ellipse' => 'Ellipse',
        'linie' => 'Linie',
        _ => 'Rechteck',
      };
    }
    return _ohneBezeichnung[e.art.name]!;
  }

  @override
  Widget build(BuildContext context) {
    final c = ErryTheme.of(context);
    if (_a.isEmpty && widget.ohneAuswahl != null) {
      return SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SizedBox(
              height: ErryPanel.kopf,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: ErrySpace.x4),
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    'Board',
                    style: ErryText.oberflaeche.copyWith(color: c.text2),
                  ),
                ),
              ),
            ),
            const ErryHairline(),
            _abschnitt('Ebenen', [widget.ohneAuswahl!]),
          ],
        ),
      );
    }
    if (_a.isEmpty) {
      return Padding(
        padding: const EdgeInsets.all(ErrySpace.x4),
        child: Text(
          'Wähle etwas auf dem Board aus, um es einzustellen.',
          style: ErryText.oberflaeche.copyWith(color: c.text3),
        ),
      );
    }
    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(
            height: ErryPanel.kopf,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: ErrySpace.x4),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      _titel,
                      style: ErryText.oberflaeche.copyWith(color: c.text2),
                    ),
                  ),
                  if (_alle(ElementStil.gesperrtVon))
                    Icon(LucideIcons300.lock, size: 14, color: c.text3),
                ],
              ),
            ),
          ),
          const ErryHairline(),
          if (_alle(ElementStil.gesperrtVon)) ...[
            Padding(
              padding: const EdgeInsets.all(ErrySpace.x4),
              child: Text(
                'Gesperrt: zum Ändern erst entsperren.',
                style: ErryText.oberflaeche.copyWith(color: c.text3),
              ),
            ),
            const ErryHairline(),
            _sperren(),
          ] else
            ..._alles(c),
        ],
      ),
    );
  }

  List<Widget> _alles(ErryColors c) => [
    if ((widget.teile ?? _a.length) > 1 && widget.onAnordnen != null)
      _anordnen(),
    if (widget.onStil != null && !_a.any((e) => e.istRahmen)) _stil_(c),
    if (_alle((e) => e.istRahmen)) _blatt(),
    if (widget.ebenen.length > 1 && widget.onInEbene != null) _ebene(),
    if (_alle(ElementStil.hatText)) _text(c),
    if (_alle(ElementStil.hatFuellung)) _fuellung(),
    if (!_a.any((e) => e.istRahmen)) _rahmen(c),
    if (_alle(ElementStil.istLinie)) _enden(),
    _schattenDeckkraft(),
    // Bei Gruppen würden X und Y alle Teile aufeinanderlegen.
    if (widget.teile == null || widget.teile == _a.length) _geometrie(),
    _sperren(),
    _standard(c),
  ];

  Widget _text(ErryColors c) => _abschnitt('Text', [
    ErrySchriftwahl(
      wert: _gemeinsam((e) => ElementStil.schriftVon(e).id),
      onWahl: (id) => _stil('Schrift', ElementStil.schrift, id),
    ),
    ErryPanelZeile(
      'Größe',
      ErryZahlFeld(
        wert: _gemeinsam(ElementStil.schriftGroesseVon),
        einheit: 'pt',
        min: 4,
        max: 400,
        hinweis: 'schriftgroesse',
        onFertig: (v) => _stil('Schriftgröße', ElementStil.schriftGroesse, v),
      ),
    ),
    ErryPanelZeile(
      'Gewicht',
      ErryZahlFeld(
        wert: _gemeinsam(ElementStil.gewichtVon),
        min: 100,
        max: 900,
        schritt: 100,
        hinweis: 'gewicht',
        onFertig: (v) => _stil(
          'Schriftgewicht',
          ElementStil.gewicht,
          ((v / 100).round() * 100).clamp(100, 900).toDouble(),
        ),
      ),
    ),
    ErryPanelZeile(
      'Farbe',
      ErryFarbwahl(
        wert: _gemeinsam(
          (e) => ElementStil.hex(ElementStil.textFarbeVon(e, c)),
        ),
        farben: const [...ErryBoard.farbenNeutral, ...ErryBoard.farbenAkzent],
        mitKeine: false,
        hinweis: 'textfarbe',
        onWahl: (v) => _stil('Textfarbe', ElementStil.textFarbe, v),
      ),
    ),
    ErryPanelZeile(
      'Zeilen',
      ErryZahlFeld(
        wert: _gemeinsam(ElementStil.zeilenabstandVon),
        einheit: '×',
        min: 0.8,
        max: 4,
        schritt: 0.1,
        stellen: 1,
        hinweis: 'zeilenabstand',
        onFertig: (v) => _stil('Zeilenabstand', ElementStil.zeilenabstand, v),
      ),
    ),
    ErryPanelZeile(
      'Zeichen',
      ErryZahlFeld(
        wert: _gemeinsam(ElementStil.zeichenabstandVon),
        einheit: 'pt',
        min: -10,
        max: 50,
        schritt: 0.5,
        stellen: 1,
        hinweis: 'zeichenabstand',
        onFertig: (v) => _stil('Zeichenabstand', ElementStil.zeichenabstand, v),
      ),
    ),
    ErryPanelZeile(
      'Ausrichtung',
      ErryWahl<String>(
        wert: _gemeinsam(ElementStil.ausrichtungVon),
        optionen: const [
          ErryOption(
            'links',
            icon: LucideIcons300.textAlignStart,
            hinweis: 'ausrichtung:links',
          ),
          ErryOption(
            'mitte',
            icon: LucideIcons300.textAlignCenter,
            hinweis: 'ausrichtung:mitte',
          ),
          ErryOption(
            'rechts',
            icon: LucideIcons300.textAlignEnd,
            hinweis: 'ausrichtung:rechts',
          ),
          ErryOption(
            'block',
            icon: LucideIcons300.textAlignJustify,
            hinweis: 'ausrichtung:block',
          ),
        ],
        onWahl: (v) => _stil('Ausrichtung', ElementStil.ausrichtung, v),
      ),
    ),
    ErryPanelZeile(
      'Vertikal',
      ErryWahl<String>(
        wert: _gemeinsam(ElementStil.vertikalVon),
        optionen: const [
          ErryOption(
            'oben',
            icon: LucideIcons300.alignStartHorizontal,
            hinweis: 'vertikal:oben',
          ),
          ErryOption(
            'mitte',
            icon: LucideIcons300.alignCenterHorizontal,
            hinweis: 'vertikal:mitte',
          ),
          ErryOption(
            'unten',
            icon: LucideIcons300.alignEndHorizontal,
            hinweis: 'vertikal:unten',
          ),
        ],
        onWahl: (v) => _stil('Vertikal ausrichten', ElementStil.vertikal, v),
      ),
    ),
    ErryPanelZeile(
      'Innen',
      ErryZahlFeld(
        wert: _gemeinsam(ElementStil.innenabstandVon),
        einheit: 'pt',
        min: 0,
        max: 200,
        hinweis: 'innenabstand',
        onFertig: (v) => _stil('Innenabstand', ElementStil.innenabstand, v),
      ),
    ),
  ]);

  Widget _fuellung() => _abschnitt('Füllung', [
    ErryFarbwahl(
      wert: _gemeinsam((e) {
        final f = ElementStil.fuellungVon(e);
        return f == null ? ElementStil.keine : ElementStil.hex(f);
      }),
      farben: const [
        ...ErryBoard.farbenNeutral,
        ...ErryBoard.farbenAkzent,
        ...ErryBoard.notizFarben,
      ],
      hinweis: 'fuellung',
      onWahl: (v) => _stil('Füllung', ElementStil.fuellung, v),
    ),
  ]);

  /// Bei Linien und Freihand heißt der Rand „Strich“.
  Widget _rahmen(ErryColors c) => _abschnitt(
    _alle((e) => ElementStil.istLinie(e) || e.art == ElementArt.freihand)
        ? 'Strich'
        : 'Rahmen',
    [
      ErryPanelZeile(
        'Stärke',
        ErryZahlFeld(
          wert: _gemeinsam(ElementStil.rahmenStaerkeVon),
          einheit: 'pt',
          min: 0,
          max: 100,
          schritt: 0.5,
          stellen: 1,
          hinweis: 'rahmenstaerke',
          onFertig: (v) => _stil('Rahmenstärke', ElementStil.rahmenStaerke, v),
        ),
      ),
      ErryPanelZeile(
        'Stil',
        ErryWahl<String>(
          wert: _gemeinsam(ElementStil.rahmenStilVon),
          optionen: const [
            // Kurze Zeichen statt Wörter: Die Reihe ist schmal.
            ErryOption('linie', text: '——', hinweis: 'rahmenstil:linie'),
            ErryOption('strich', text: '– – –', hinweis: 'rahmenstil:strich'),
            ErryOption('punkt', text: '· · · ·', hinweis: 'rahmenstil:punkt'),
          ],
          onWahl: (v) => _stil('Rahmenstil', ElementStil.rahmenStil, v),
        ),
      ),
      if (_alle(ElementStil.hatEcken))
        ErryPanelZeile(
          'Ecken',
          ErryZahlFeld(
            wert: _gemeinsam(ElementStil.eckenVon),
            einheit: 'pt',
            min: 0,
            max: 1000,
            hinweis: 'ecken',
            onFertig: (v) => _stil('Ecken', ElementStil.ecken, v),
          ),
        ),
      ErryPanelZeile(
        'Farbe',
        ErryFarbwahl(
          wert: _gemeinsam(
            (e) => ElementStil.hex(ElementStil.rahmenFarbeVon(e, c)),
          ),
          farben: const [...ErryBoard.farbenNeutral, ...ErryBoard.farbenAkzent],
          mitKeine: false,
          hinweis: 'rahmenfarbe',
          onWahl: (v) {
            // Eine Farbe ohne Stärke wäre unsichtbar: dann gleich eine Linie.
            widget.onAendern('Rahmenfarbe', {
              's.${ElementStil.rahmenFarbe}': v,
              if (_a.any((e) => ElementStil.rahmenStaerkeVon(e) == 0))
                's.${ElementStil.rahmenStaerke}': ErryBoard.formRahmen,
            });
          },
        ),
      ),
    ],
  );

  Widget _schattenDeckkraft() => _abschnitt('Schatten und Deckkraft', [
    ErryPanelZeile(
      'Schatten',
      ErryWahl<bool>(
        wert: _gemeinsam(ElementStil.schattenVon),
        optionen: const [
          ErryOption(false, text: 'Aus', hinweis: 'schatten:aus'),
          ErryOption(true, text: 'An', hinweis: 'schatten:an'),
        ],
        onWahl: (v) => _stil('Schatten', ElementStil.schatten, v),
      ),
    ),
    ErryPanelZeile(
      'Deckkraft',
      ErryZahlFeld(
        wert: _gemeinsam(
          (e) => (ElementStil.deckkraftVon(e) * 100).roundToDouble(),
        ),
        einheit: '%',
        min: 0,
        max: 100,
        hinweis: 'deckkraft',
        onFertig: (v) => _stil('Deckkraft', ElementStil.deckkraft, v / 100),
      ),
    ),
  ]);

  Widget _geometrie() {
    Widget zahl(
      String bezeichnung,
      String feld,
      double Function(BoardElement) wert, {
      double min = -1e6,
      String einheit = 'pt',
    }) => ErryPanelZeile(
      bezeichnung,
      ErryZahlFeld(
        wert: _gemeinsam((e) => wert(e).roundToDouble()),
        einheit: einheit,
        min: min,
        max: 1e6,
        hinweis: feld,
        onFertig: (v) => widget.onAendern(bezeichnung, {
          feld: feld == 'drehung' ? v * math.pi / 180 : v,
        }),
      ),
    );
    final linie = _a.any(ElementStil.istLinie);
    final rahmen = _a.any((e) => e.istRahmen);
    return _abschnitt('Position, Größe und Drehung', [
      zahl('X', 'x', (e) => e.x),
      zahl('Y', 'y', (e) => e.y),
      if (!linie) ...[
        zahl('Breite', 'breite', (e) => e.breite, min: 1),
        zahl('Höhe', 'hoehe', (e) => e.hoehe, min: 1),
      ],
      if (!rahmen)
        zahl(
          'Drehung',
          'drehung',
          (e) => e.drehung * 180 / math.pi,
          einheit: '°',
        ),
    ]);
  }

  /// Linienenden und Verlauf (PHASE-4.md, 7).
  Widget _enden() {
    Widget ende(String titel, String schluessel, IconData pfeil) =>
        ErryPanelZeile(
          titel,
          ErryWahl<String>(
            wert: _gemeinsam((e) => e.stil[schluessel] as String? ?? 'keins'),
            optionen: [
              ErryOption(
                'keins',
                icon: LucideIcons300.minus,
                hinweis: '$schluessel:keins',
              ),
              ErryOption('pfeil', icon: pfeil, hinweis: '$schluessel:pfeil'),
              ErryOption(
                'punkt',
                icon: LucideIcons300.circleSmall,
                hinweis: '$schluessel:punkt',
              ),
              ErryOption(
                'strich',
                icon: LucideIcons300.separatorVertical,
                hinweis: '$schluessel:strich',
              ),
            ],
            onWahl: (v) => _stil(titel, schluessel, v),
          ),
        );
    return _abschnitt('Enden', [
      ende('Anfang', ElementStil.anfang, LucideIcons300.moveLeft),
      ende('Ende', ElementStil.ende, LucideIcons300.moveRight),
      ErryPanelZeile(
        'Verlauf',
        ErryWahl<String>(
          wert: _gemeinsam(ElementStil.verlaufVon),
          optionen: const [
            ErryOption(
              'gerade',
              icon: LucideIcons300.slash,
              hinweis: 'verlauf:gerade',
            ),
            ErryOption(
              'winkel',
              icon: LucideIcons300.cornerRightDown,
              hinweis: 'verlauf:winkel',
            ),
          ],
          onWahl: (v) => _stil('Verlauf', ElementStil.verlauf, v),
        ),
      ),
    ]);
  }

  /// Ausrichten am gemeinsamen Umriss, Verteilen ab drei Elementen.
  Widget _anordnen() {
    Widget reihe(List<(Anordnen, IconData)> knoepfe) => ErryWahl<Anordnen>(
      wert: null,
      optionen: [
        for (final (wie, icon) in knoepfe)
          ErryOption(wie, icon: icon, hinweis: 'anordnen:${wie.name}'),
      ],
      onWahl: (wie) => widget.onAnordnen!(wie),
    );
    return _abschnitt('Anordnen', [
      ErryPanelZeile(
        'Waagrecht',
        reihe(const [
          (Anordnen.links, LucideIcons300.alignStartVertical),
          (Anordnen.mitteWaagrecht, LucideIcons300.alignCenterVertical),
          (Anordnen.rechts, LucideIcons300.alignEndVertical),
        ]),
      ),
      ErryPanelZeile(
        'Senkrecht',
        reihe(const [
          (Anordnen.oben, LucideIcons300.alignStartHorizontal),
          (Anordnen.mitteSenkrecht, LucideIcons300.alignCenterHorizontal),
          (Anordnen.unten, LucideIcons300.alignEndHorizontal),
        ]),
      ),
      if ((widget.teile ?? _a.length) > 2)
        ErryPanelZeile(
          'Verteilen',
          reihe(const [
            (
              Anordnen.verteilenWaagrecht,
              LucideIcons300.alignHorizontalSpaceBetween,
            ),
            (
              Anordnen.verteilenSenkrecht,
              LucideIcons300.alignVerticalSpaceBetween,
            ),
          ]),
        ),
    ]);
  }

  /// Rahmen in Papierformat (PHASE-4.md, 3): Name, Format, Ausrichtung.
  /// Das Format ergibt sich aus der Größe; eine andere Größe heißt „frei“.
  Widget _blatt() {
    final hoch = _gemeinsam((e) => e.hoehe >= e.breite);
    final format = _gemeinsam((e) => e.papierFormat);
    return _abschnitt('Rahmen', [
      ErryPanelZeile(
        'Name',
        ErryTextFeld(
          wert: _gemeinsam((e) => e.inhalt),
          platzhalter: format ?? 'Rahmen',
          hinweis: 'rahmenname',
          onFertig: (t) => widget.onAendern('Name', {'inhalt': t}),
        ),
      ),
      ErryPanelZeile(
        'Format',
        ErryWahl<String>(
          wert: format,
          optionen: [
            for (final f in ErryBoard.papierFormate.keys)
              ErryOption(f, text: f, hinweis: 'format:$f'),
          ],
          onWahl: (f) {
            final g = ErryBoard.papierFormate[f]!;
            final quer = hoch == false;
            widget.onAendern('Format', {
              'breite': quer ? g.height : g.width,
              'hoehe': quer ? g.width : g.height,
            });
          },
        ),
      ),
      ErryPanelZeile(
        'Ausrichtung',
        ErryWahl<bool>(
          wert: hoch,
          optionen: const [
            ErryOption(
              true,
              icon: LucideIcons300.rectangleVertical,
              hinweis: 'hoch',
            ),
            ErryOption(
              false,
              icon: LucideIcons300.rectangleHorizontal,
              hinweis: 'quer',
            ),
          ],
          onWahl: (neuHoch) {
            if (neuHoch == hoch) return;
            final e = _a.first;
            final lang = math.max(e.breite, e.hoehe);
            final kurz = math.min(e.breite, e.hoehe);
            widget.onAendern('Ausrichtung', {
              'breite': neuHoch ? kurz : lang,
              'hoehe': neuHoch ? lang : kurz,
            });
          },
        ),
      ),
    ]);
  }

  /// Stil-Auswahl: „Ohne“ und die Stile von Projekt und App; bei
  /// Abweichungen zurücksetzen oder in den Stil übernehmen.
  Widget _stil_(ErryColors c) {
    Widget zeile(String text, bool aktiv, VoidCallback tap, String hinweis) =>
        Padding(
          padding: const EdgeInsets.only(bottom: ErrySpace.x1),
          child: ErryKnopf(
            label: text,
            aktiv: aktiv,
            linksbuendig: true,
            hoehe: ErryPanel.zeile,
            hinweis: hinweis,
            onTap: tap,
          ),
        );
    final ohne = _alle((e) => e.stilId == null);
    return _abschnitt('Stil', [
      zeile('Ohne Stil', ohne, () => widget.onStil!(null), 'stil:ohne'),
      for (final st in widget.stile)
        zeile(
          st.projektId == null ? st.name : '${st.name} (Projekt)',
          st.id == widget.stilId,
          () => widget.onStil!(st),
          'stil:${st.name}',
        ),
      if (widget.stilId != null && widget.abweichend > 0) ...[
        Padding(
          padding: const EdgeInsets.symmetric(vertical: ErrySpace.x1),
          child: Text(
            widget.abweichend == 1
                ? '1 Wert weicht vom Stil ab.'
                : '${widget.abweichend} Werte weichen vom Stil ab.',
            style: ErryText.beschriftung.copyWith(color: c.text2),
          ),
        ),
        Row(
          children: [
            Expanded(
              child: ErryKnopf(
                label: 'Zurücksetzen',
                hoehe: ErryPanel.zeile,
                hinweis: 'stil-zuruecksetzen',
                onTap: widget.onStilZuruecksetzen,
              ),
            ),
            const SizedBox(width: ErrySpace.x2),
            Expanded(
              child: ErryKnopf(
                label: 'In Stil übernehmen',
                hoehe: ErryPanel.zeile,
                hinweis: 'stil-uebernehmen',
                onTap: widget.onStilUebernehmen,
              ),
            ),
          ],
        ),
      ],
      const SizedBox(height: ErrySpace.x1),
      Row(
        children: [
          Expanded(
            child: ErryKnopf(
              icon: LucideIcons300.plus,
              label: 'Als Stil speichern …',
              hoehe: ErryPanel.zeile,
              hinweis: 'stil-speichern',
              onTap: widget.onStilSpeichern,
            ),
          ),
          if (widget.stilId != null) ...[
            const SizedBox(width: ErrySpace.x2),
            ErryKnopf(
              icon: LucideIcons300.trash2,
              hoehe: ErryPanel.zeile,
              hinweis: 'stil-loeschen',
              onTap: widget.onStilLoeschen,
            ),
          ],
        ],
      ),
    ]);
  }

  /// In welcher Ebene die Auswahl liegt; ein Klick legt sie in eine andere.
  Widget _ebene() => _abschnitt('Ebene', [
    for (final e in widget.ebenen.reversed)
      Padding(
        padding: const EdgeInsets.only(bottom: ErrySpace.x1),
        child: ErryKnopf(
          icon: LucideIcons300.layers2,
          label: e.inhalt.isEmpty ? 'Ebene' : e.inhalt,
          aktiv: e.id == widget.auswahlEbene,
          linksbuendig: true,
          hoehe: ErryPanel.zeile,
          hinweis: 'in-ebene:${e.inhalt}',
          onTap: () => widget.onInEbene!(e.id),
        ),
      ),
  ]);

  Widget _sperren() => _abschnitt('Sperren', [
    ErryWahl<bool>(
      wert: _gemeinsam(ElementStil.gesperrtVon),
      optionen: const [
        ErryOption(
          false,
          icon: LucideIcons300.lockOpen,
          text: 'Frei',
          hinweis: 'sperren:frei',
        ),
        ErryOption(
          true,
          icon: LucideIcons300.lock,
          text: 'Gesperrt',
          hinweis: 'sperren:gesperrt',
        ),
      ],
      onWahl: (v) => widget.onAendern(v ? 'Sperren' : 'Entsperren', {
        's.${ElementStil.gesperrt}': v ? true : null,
      }),
    ),
  ]);

  Widget _standard(ErryColors c) {
    final eineArt = _gemeinsam((e) => e.art) != null;
    return Padding(
      padding: const EdgeInsets.all(ErrySpace.x4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ErryKnopf(
            key: _standardKnopf,
            label: 'Als Standard festlegen',
            erhaben: true,
            hinweis: 'als-standard',
            onTap: eineArt ? _standardMenue : null,
          ),
          const SizedBox(height: ErrySpace.x2),
          Text(
            _bestaetigt ??
                (eineArt
                    ? 'Neue Elemente dieser Art sehen dann so aus.'
                    : 'Nur für Elemente einer Art.'),
            style: ErryText.klein.copyWith(color: c.text3),
          ),
        ],
      ),
    );
  }

  void _standardMenue() {
    final box = _standardKnopf.currentContext?.findRenderObject() as RenderBox?;
    if (box == null) return;
    final pos = box.localToGlobal(Offset(0, box.size.height + ErrySpace.x1));
    Future<void> festlegen({required bool projekt}) async {
      final text = await widget.onStandard(projekt: projekt);
      if (mounted) setState(() => _bestaetigt = text);
    }

    erryMenueZeigen(context, pos, [
      MenueEintrag(
        'Für dieses Projekt',
        () => festlegen(projekt: true),
        icon: LucideIcons300.folder,
      ),
      MenueEintrag(
        'Für alle Projekte',
        () => festlegen(projekt: false),
        icon: LucideIcons300.globe,
      ),
    ]);
  }
}
