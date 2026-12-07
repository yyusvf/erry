import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:math' as math;
import 'dart:typed_data';

import 'package:erry_board/erry_board.dart';
import 'package:erry_core/erry_core.dart';
import 'package:erry_data/erry_data.dart';
import 'package:erry_ui/erry_ui.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/widgets.dart';
import 'package:super_editor/super_editor.dart';

import '../board/datei_dienst.dart';
import '../eingang/eingang_karte.dart' show endungVon;

/// Bilder, Link-Karten und Datei-Karten in Text-Seiten (PHASE-3.md,
/// Schritt 4). Im Editor ein eigener Block, der den [TextBlock] aus Errys
/// Format unverändert mitträgt: So geht beim Hin- und Zurückübersetzen
/// nichts verloren, auch keine Angaben, die erst eine neuere App kennt.
@immutable
class MedienKnoten extends BlockNode {
  MedienKnoten(this.block, {super.metadata}) {
    initAddToMetadata({'blockType': const NamedAttribution('erryMedien')});
  }

  final TextBlock block;

  @override
  String get id => block.id;

  late final String _kodiert = jsonEncode(block.json);

  @override
  String? copyContent(dynamic selection) {
    if (selection is! UpstreamDownstreamNodeSelection) return null;
    // Kopiert wird der Name bzw. die Adresse, nicht die Datei.
    return selection.isCollapsed ? null : block.text;
  }

  @override
  bool hasEquivalentContent(DocumentNode other) =>
      other is MedienKnoten && other._kodiert == _kodiert;

  @override
  DocumentNode copyWithAddedMetadata(Map<String, dynamic> newProperties) =>
      MedienKnoten(block, metadata: {...metadata, ...newProperties});

  @override
  DocumentNode copyAndReplaceMetadata(Map<String, dynamic> newMetadata) =>
      MedienKnoten(block, metadata: newMetadata);

  MedienKnoten copy() => MedienKnoten(block, metadata: {...metadata});

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is MedienKnoten && other.id == id && other._kodiert == _kodiert;

  @override
  int get hashCode => Object.hash(id, _kodiert);
}

/// Zeichnet [MedienKnoten] (STIL.md, 7 „Text-Seiten“). [oeffnen]: Doppelklick.
class MedienBaustein implements ComponentBuilder {
  const MedienBaustein({
    required this.daten,
    required this.oeffnen,
    required this.anteilSetzen,
  });

  final ErryDaten daten;
  final void Function(TextBlock block) oeffnen;

  /// Neue Breite eines Bildes als Anteil der Lesebreite (Griffe).
  final void Function(String nodeId, double anteil) anteilSetzen;

  @override
  SingleColumnLayoutComponentViewModel? createViewModel(
    Document document,
    DocumentNode node,
  ) {
    if (node is! MedienKnoten) return null;
    return _MedienModell(
      nodeId: node.id,
      createdAt: node.metadata[NodeMetadata.createdAt] as DateTime?,
      block: node.block,
      kodiert: node._kodiert,
    );
  }

  @override
  Widget? createComponent(
    SingleColumnDocumentComponentContext componentContext,
    SingleColumnLayoutComponentViewModel componentViewModel,
  ) {
    if (componentViewModel is! _MedienModell) return null;
    final sel = componentViewModel.selection?.nodeSelection;
    return _Medium(
      componentKey: componentContext.componentKey,
      daten: daten,
      block: componentViewModel.block,
      ausgewaehlt: sel is UpstreamDownstreamNodeSelection && !sel.isCollapsed,
      auswahlFarbe: componentViewModel.selectionColor,
      oeffnen: () => oeffnen(componentViewModel.block),
      anteilSetzen: (a) => anteilSetzen(componentViewModel.nodeId, a),
    );
  }
}

class _MedienModell extends SingleColumnLayoutComponentViewModel
    with SelectionAwareViewModelMixin {
  _MedienModell({
    required super.nodeId,
    required this.block,
    required this.kodiert,
    super.createdAt,
    super.maxWidth,
    super.padding = EdgeInsets.zero,
    DocumentNodeSelection? selection,
    Color selectionColor = const Color(0x00000000),
  }) {
    super.selection = selection;
    super.selectionColor = selectionColor;
  }

  final TextBlock block;
  final String kodiert;

  @override
  _MedienModell copy() => _MedienModell(
    nodeId: nodeId,
    block: block,
    kodiert: kodiert,
    createdAt: createdAt,
    maxWidth: maxWidth,
    padding: padding,
    selection: selection,
    selectionColor: selectionColor,
  );

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      super == other && other is _MedienModell && other.kodiert == kodiert;

  @override
  int get hashCode => Object.hash(super.hashCode, kodiert);
}

class _Medium extends StatefulWidget {
  const _Medium({
    required this.componentKey,
    required this.daten,
    required this.block,
    required this.ausgewaehlt,
    required this.auswahlFarbe,
    required this.oeffnen,
    required this.anteilSetzen,
  });

  final GlobalKey componentKey;
  final ErryDaten daten;
  final TextBlock block;
  final bool ausgewaehlt;
  final Color auswahlFarbe;
  final VoidCallback oeffnen;
  final ValueChanged<double> anteilSetzen;

  @override
  State<_Medium> createState() => _MediumState();
}

class _MediumState extends State<_Medium> {
  bool _hover = false;
  Duration? _letzterKlick;

  /// Doppelklick öffnet. Bewusst über rohe Zeiger-Ereignisse: Die Gesten
  /// (Klick setzt den Cursor, Ziehen markiert) gehören dem Editor.
  void _zeiger(PointerDownEvent e) {
    if (e.buttons != kPrimaryButton) return;
    final vorher = _letzterKlick;
    _letzterKlick = e.timeStamp;
    if (vorher != null && e.timeStamp - vorher < kDoubleTapTimeout) {
      _letzterKlick = null;
      widget.oeffnen();
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = ErryTheme.of(context);
    final b = widget.block;
    final bild = b.art == BlockArt.bild;
    final radius = BorderRadius.circular(bild ? ErryRadius.s : ErryRadius.m);
    final schluessel = ValueKey('textMedium:${b.text}');
    // Ausgewählt: Fläche in `markierung` über dem Bild bzw. der Karte.
    final auswahl = widget.ausgewaehlt
        ? Positioned.fill(
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: widget.auswahlFarbe,
                borderRadius: radius,
              ),
            ),
          )
        : null;
    final karte = AnimatedContainer(
      duration: ErryMotion.hover,
      height: ErrySize.textKarte,
      decoration: BoxDecoration(
        color: c.rahmen,
        borderRadius: radius,
        border: Border.all(
          color: _hover ? c.text3 : c.linie,
          width: _hover ? 1 : hairline(context),
        ),
      ),
      child: ClipRRect(
        borderRadius: radius,
        child: _Karte(daten: widget.daten, block: b),
      ),
    );
    // Bilder: nur die Griffe nehmen Zeiger an, den Rest bekommt der Editor.
    final inhalt = bild
        ? _Bild(
            daten: widget.daten,
            block: b,
            schluessel: schluessel,
            auswahl: auswahl,
            griffe: _hover || widget.ausgewaehlt,
            onAnteil: widget.anteilSetzen,
          )
        : IgnorePointer(
            child: KeyedSubtree(
              key: schluessel,
              child: Stack(children: [karte, ?auswahl]),
            ),
          );
    return Listener(
      onPointerDown: _zeiger,
      child: MouseRegion(
        onEnter: (_) => setState(() => _hover = true),
        onExit: (_) => setState(() => _hover = false),
        child: BoxComponent(key: widget.componentKey, child: inhalt),
      ),
    );
  }
}

/// Lädt Dateien für die Anzeige (pro Name einmal, damit beim Tippen
/// nichts flackert).
class _Laden {
  static final _dateien = <String, Future<File?>>{};
  static final _vorschauen = <String, Future<Uint8List?>>{};

  static Future<File?> datei(ErryDaten daten, String name) {
    if (_dateien.length > 300) _dateien.clear();
    return _dateien[name] ??= daten.dateiLokal(name);
  }

  static Future<Uint8List?> vorschau(ErryDaten daten, String name) {
    if (_vorschauen.length > 300) _vorschauen.clear();
    return _vorschauen[name] ??= DateiDienst(daten).vorschau(name);
  }
}

/// Bilder, die Flutter selbst lesen kann; alles andere zeigt Quick Look.
const _bildEndungen = {'png', 'jpg', 'jpeg', 'gif', 'webp', 'bmp'};

/// Bild in voller Lesebreite oder schmaler. Beim Hover oder ausgewählt
/// Griffe wie auf dem Board (STIL.md, 9): rechte Kante und Ecke unten
/// rechts; Ziehen ändert die Breite live, gespeichert wird beim Loslassen.
class _Bild extends StatefulWidget {
  const _Bild({
    required this.daten,
    required this.block,
    required this.schluessel,
    required this.auswahl,
    required this.griffe,
    required this.onAnteil,
  });

  final ErryDaten daten;
  final TextBlock block;
  final Key schluessel;
  final Widget? auswahl;
  final bool griffe;
  final ValueChanged<double> onAnteil;

  @override
  State<_Bild> createState() => _BildState();
}

class _BildState extends State<_Bild> {
  /// Breite beim Ziehen (in Punkten), sonst null.
  double? _ziehBreite;

  @override
  Widget build(BuildContext context) {
    final c = ErryTheme.of(context);
    final b = widget.block;
    final pb = (b.angaben[TextBlock.breiteSchluessel] as num?)?.toDouble();
    final ph = (b.angaben[TextBlock.hoeheSchluessel] as num?)?.toDouble();
    final verhaeltnis = pb != null && ph != null && pb > 0 && ph > 0
        ? pb / ph
        : 4 / 3;
    final name = b.datei;
    return LayoutBuilder(
      builder: (context, grenzen) {
        // Platz rechts und unten für die halb überstehenden Griffe.
        const rand = ErryBoard.griff / 2;
        final voll = grenzen.maxWidth - rand;
        // Nie größer als das Bild selbst (kleine Bildschirmfotos).
        final groesste = pb != null && pb < voll ? pb : voll;
        final kleinste = voll * ErrySize.textBildMin;
        var breite = _ziehBreite ?? voll * b.anteil;
        breite = breite.clamp(math.min(kleinste, groesste), groesste);
        final hoehe = breite / verhaeltnis;
        final platz = Container(width: breite, height: hoehe, color: c.rahmen);
        final pixel = (breite * MediaQuery.devicePixelRatioOf(context)).round();
        final bild = ClipRRect(
          borderRadius: BorderRadius.circular(ErryRadius.s),
          child: name == null
              ? platz
              : FutureBuilder<File?>(
                  future: _Laden.datei(widget.daten, name),
                  builder: (context, s) {
                    final f = s.data;
                    if (f == null) return platz;
                    return Image.file(
                      f,
                      width: breite,
                      height: hoehe,
                      fit: BoxFit.cover,
                      cacheWidth: pixel,
                      gaplessPlayback: true,
                      frameBuilder: (_, kind, frame, sofort) =>
                          frame == null && !sofort ? platz : kind,
                      errorBuilder: (_, _, _) => platz,
                    );
                  },
                ),
        );
        Widget griff(Offset mitte, MouseCursor zeiger, String name) =>
            Positioned(
              left: mitte.dx - ErryBoard.griff / 2,
              top: mitte.dy - ErryBoard.griff / 2,
              child: MouseRegion(
                cursor: zeiger,
                child: GestureDetector(
                  key: ValueKey('bildGriff:$name'),
                  behavior: HitTestBehavior.opaque,
                  onPanStart: (_) => setState(() => _ziehBreite = breite),
                  onPanUpdate: (d) => setState(
                    () => _ziehBreite = (_ziehBreite ?? breite) + d.delta.dx,
                  ),
                  onPanEnd: (_) {
                    // Aus dem letzten Stand rechnen, nicht aus diesem Bild
                    // (schnelles Ziehen kommt ohne Zwischenbild an).
                    final z = (_ziehBreite ?? breite).clamp(
                      math.min(kleinste, groesste),
                      groesste,
                    );
                    final neu = z / voll;
                    setState(() => _ziehBreite = null);
                    widget.onAnteil(neu >= 0.995 ? 1 : neu);
                  },
                  child: Container(
                    width: ErryBoard.griff,
                    height: ErryBoard.griff,
                    decoration: BoxDecoration(
                      color: c.flaeche,
                      borderRadius: BorderRadius.circular(
                        ErryBoard.griffRadius,
                      ),
                      border: Border.all(
                        color: c.auswahl,
                        width: ErryBoard.auswahlRahmen,
                      ),
                    ),
                  ),
                ),
              ),
            );
        final zeigen = widget.griffe || _ziehBreite != null;
        return Align(
          alignment: Alignment.centerLeft,
          child: SizedBox(
            width: breite + rand,
            height: hoehe + rand,
            child: Stack(
              children: [
                IgnorePointer(
                  child: SizedBox(
                    key: widget.schluessel,
                    width: breite,
                    height: hoehe,
                    child: Stack(children: [bild, ?widget.auswahl]),
                  ),
                ),
                if (zeigen) ...[
                  griff(
                    Offset(breite, hoehe / 2),
                    SystemMouseCursors.resizeLeftRight,
                    'rechts',
                  ),
                  griff(
                    Offset(breite, hoehe),
                    SystemMouseCursors.resizeUpLeftDownRight,
                    'ecke',
                  ),
                ],
              ],
            ),
          ),
        );
      },
    );
  }
}

/// Flache Link- oder Datei-Karte: Vorschau links, daneben Name und
/// Adresse bzw. Größe.
class _Karte extends StatelessWidget {
  const _Karte({required this.daten, required this.block});

  final ErryDaten daten;
  final TextBlock block;

  @override
  Widget build(BuildContext context) {
    final c = ErryTheme.of(context);
    final b = block;
    final link = b.art == BlockArt.link;
    final alsElement = BoardElement(
      id: b.id,
      seiteId: '',
      art: link ? ElementArt.link : ElementArt.datei,
      x: 0,
      y: 0,
      breite: 0,
      hoehe: 0,
      reihenfolge: '',
      inhalt: b.text,
      stil: b.angaben,
    );
    final titel = link
        ? (b.titel.trim().isEmpty ? b.text : b.titel.trim())
        : (b.text.isEmpty ? 'Datei' : b.text);
    final zweite = link
        ? ElementStil.adresseVon(alsElement)
        : [
            ElementStil.formatVon(alsElement),
            ElementStil.groesseVon(alsElement),
          ].where((t) => t.isNotEmpty).join(' · ');
    return Row(
      children: [
        Container(
          width: ErrySize.textKarte,
          height: ErrySize.textKarte,
          decoration: BoxDecoration(
            border: Border(
              right: BorderSide(color: c.linie, width: hairline(context)),
            ),
          ),
          child: _KartenVorschau(
            daten: daten,
            block: b,
            ersatz: link ? '' : ElementStil.formatVon(alsElement),
          ),
        ),
        const SizedBox(width: ErrySpace.x3),
        Expanded(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                titel,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: ErryText.oberflaecheAktiv.copyWith(color: c.text1),
              ),
              if (zweite.isNotEmpty)
                Text(
                  zweite,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: ErryText.klein.copyWith(color: c.text3),
                ),
            ],
          ),
        ),
        const SizedBox(width: ErrySpace.x3),
      ],
    );
  }
}

class _KartenVorschau extends StatelessWidget {
  const _KartenVorschau({
    required this.daten,
    required this.block,
    required this.ersatz,
  });

  final ErryDaten daten;
  final TextBlock block;
  final String ersatz;

  @override
  Widget build(BuildContext context) {
    final c = ErryTheme.of(context);
    final platz = Center(
      child: Text(
        ersatz,
        maxLines: 1,
        style: ErryText.beschriftung.copyWith(color: c.text3),
      ),
    );
    final name = block.datei;
    if (name == null) return platz;
    final pixel = (ErrySize.textKarte * MediaQuery.devicePixelRatioOf(context))
        .round();
    final fuellend =
        block.art == BlockArt.link || _bildEndungen.contains(endungVon(name));
    if (fuellend) {
      return FutureBuilder<File?>(
        future: _Laden.datei(daten, name),
        builder: (context, s) {
          final f = s.data;
          if (f == null) return platz;
          return Image.file(
            f,
            fit: BoxFit.cover,
            width: double.infinity,
            height: double.infinity,
            cacheWidth: pixel,
            gaplessPlayback: true,
            errorBuilder: (_, _, _) => platz,
          );
        },
      );
    }
    return FutureBuilder<Uint8List?>(
      future: _Laden.vorschau(daten, name),
      builder: (context, s) {
        final v = s.data;
        if (v == null) return platz;
        return Padding(
          padding: const EdgeInsets.all(ErrySpace.x2),
          child: Image.memory(
            v,
            fit: BoxFit.contain,
            cacheWidth: pixel,
            gaplessPlayback: true,
            errorBuilder: (_, _, _) => platz,
          ),
        );
      },
    );
  }
}
