import 'dart:async';
import 'dart:io' show Platform;
import 'dart:math' as math;

import 'package:erry_board/erry_board.dart';
import 'package:erry_core/erry_core.dart';
import 'package:erry_data/erry_data.dart';
import 'package:erry_ui/erry_ui.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:lucide_icons_flutter/lucide_icons_300.dart';
import 'package:super_drag_and_drop/super_drag_and_drop.dart';

import '../umgebung.dart';
import 'bilder_holen.dart';
import 'einstellungen_panel.dart';
import 'pdf_quelle.dart';

/// Eine Board-Seite im Arbeitsmodus (PHASE-2.md): Elemente aus der
/// Datenbank, gezeichnet von der Board-Engine, mit Werkzeugpalette,
/// Anlegen, Textbearbeitung und Rückgängig.
class BoardSeite extends StatefulWidget {
  const BoardSeite({
    required this.daten,
    required this.projektId,
    required this.seiteId,
    super.key,
  });

  final ErryDaten daten;
  final String projektId;
  final String seiteId;

  @override
  State<BoardSeite> createState() => _BoardSeiteState();
}

class _BoardSeiteState extends State<BoardSeite> {
  final _szene = Szene();
  final _kamera = Kamera();
  final _ansicht = GlobalKey<BoardAnsichtState>();
  final _verlauf = Verlauf();
  final _auswahl = Auswahl();

  /// Dekodierte Bilder (KONZEPT.md, 6): auf dem iPhone ein kleineres
  /// Speicherbudget.
  late final _bilder = BildSpeicher(
    laden: _daten.dateiLesen,
    budget: (Platform.isIOS ? 96 : 256) * 1024 * 1024,
  );

  /// PDF-Seiten und -Kacheln (PHASE-2.md, Schritt 6).
  late final _pdfQuelle = PdfQuelle(_daten.dateiLesen);
  late final _pdfs = PdfSpeicher(
    rendern: _pdfQuelle.rendern,
    budget: (Platform.isIOS ? 64 : 192) * 1024 * 1024,
  );

  StreamSubscription<List<BoardElement>>? _abo;
  bool _geladen = false;
  Werkzeug _werkzeug = Werkzeug.auswahl;

  /// Element, dessen Text gerade bearbeitet wird.
  String? _bearbeitet;

  /// Neu angelegtes Element, das bearbeitet werden soll, sobald es aus der
  /// Datenbank zurückkommt.
  String? _bearbeitenSobaldDa;

  ErryDaten get _daten => widget.daten;

  @override
  void initState() {
    super.initState();
    _abo = _daten.elemente(widget.seiteId).listen((liste) {
      if (!mounted) return;
      setState(() {
        _szene.aktualisieren(liste);
        // Gelöschtes (auch von anderen Geräten) aus der Auswahl nehmen.
        _auswahl.bereinigen((id) => _szene.element(id) != null);
        final neu = _bearbeitenSobaldDa;
        if (neu != null && _szene.element(neu) != null) {
          _bearbeitet = neu;
          _bearbeitenSobaldDa = null;
        }
      });
      if (!_geladen) {
        _geladen = true;
        WidgetsBinding.instance.addPostFrameCallback((_) => _startAnsicht());
      }
    });
  }

  /// Beim Öffnen: alles zeigen bzw. leeres Board mittig bei 100 %.
  void _startAnsicht() {
    final box = context.findRenderObject() as RenderBox?;
    if (box == null || !box.hasSize) return;
    final g = _szene.gesamt;
    if (g == null) {
      _kamera.setzen(box.size.center(Offset.zero), 1);
    } else {
      final (pan, zoom) = Kamera.eingepasst(g, box.size);
      _kamera.setzen(pan, zoom);
    }
  }

  @override
  void dispose() {
    _abo?.cancel();
    _kamera.dispose();
    _auswahl.dispose();
    _bilder.dispose();
    _pdfs.dispose();
    _pdfQuelle.schliessen();
    super.dispose();
  }

  // -------------------------------------------------------------------------
  // Operationen
  // -------------------------------------------------------------------------

  Future<void> _ausfuehren(BoardOperation op) async {
    if (op.leer) return;
    await _daten.boardAnwenden(op);
    _verlauf.merken(op);
  }

  Future<void> _zurueck() async {
    final op = _verlauf.zurueck();
    if (op != null) await _daten.boardAnwenden(op);
  }

  Future<void> _vor() async {
    final op = _verlauf.vor();
    if (op != null) await _daten.boardAnwenden(op);
  }

  /// Legt ein Element mit dem aktuellen Werkzeug in [r] an (Board-
  /// Koordinaten); Text und Notiz gehen gleich ins Bearbeiten.
  Future<void> _anlegen(Rect r) async {
    final w = _werkzeug;
    final art = w.art;
    if (art == null) return;
    final e = BoardElement(
      id: neueId(),
      seiteId: widget.seiteId,
      art: art,
      x: r.left,
      y: r.top,
      breite: r.width,
      hoehe: r.height,
      reihenfolge: await _daten.elementReihenfolgeOben(widget.seiteId),
      inhalt: art == ElementArt.form ? w.formInhalt : '',
      stil: await _daten.standardStil(art, widget.projektId),
    );
    // Nach dem Anlegen zurück zur Auswahl (wie in Freeform).
    setState(() {
      _werkzeug = Werkzeug.auswahl;
      if (art == ElementArt.text || art == ElementArt.notiz) {
        _bearbeitenSobaldDa = e.id;
      }
    });
    await _ausfuehren(BoardOperation.anlegen([e], jetzt: DateTime.now()));
    _auswahl.setzen({e.id});
  }

  /// Legt Bilder und PDF-Seiten aufs Board, nebeneinander mittig um
  /// [mitte] (Board-Koordinaten; ohne: Mitte der Ansicht). Ein Schritt zum
  /// Rückgängigmachen. Gibt zurück, ob etwas hinzukam.
  Future<bool> _dateienHinzufuegen(List<RohDatei> roh, {Offset? mitte}) async {
    final standardBild = await _daten.standardStil(
      ElementArt.bild,
      widget.projektId,
    );
    final standardPdf = await _daten.standardStil(
      ElementArt.pdf,
      widget.projektId,
    );
    // Jedes Stück: Größe auf dem Board und wie das Element entsteht.
    final stuecke =
        <(Size, Future<BoardElement> Function(double x, double y, String r))>[];
    for (final r in roh) {
      if (PdfQuelle.istPdf(r.inhalt, r.name)) {
        final seiten = await PdfQuelle.seiten(r.inhalt);
        if (seiten == null || seiten.isEmpty || !mounted) continue;
        var anzahl = 1;
        if (seiten.length > 1) {
          final alle = await _seitenFragen(r.name, seiten.length);
          if (alle == null) continue;
          if (alle) anzahl = seiten.length;
        }
        final datei = await _daten.dateiAblegen(r.inhalt, 'pdf');
        final name = r.name.toLowerCase().endsWith('.pdf')
            ? r.name.substring(0, r.name.length - 4)
            : r.name;
        for (var i = 0; i < anzahl; i++) {
          final s = seiten[i];
          // Längere Seite höchstens pdfGroesse, kleine Seiten in Punkten.
          final f = math.min(
            1.0,
            ErryBoard.pdfGroesse / math.max(s.breite, s.hoehe),
          );
          final g = Size(s.breite * f, s.hoehe * f);
          stuecke.add((
            g,
            (x, y, reihenfolge) async => BoardElement(
              id: neueId(),
              seiteId: widget.seiteId,
              art: ElementArt.pdf,
              x: x,
              y: y,
              breite: g.width,
              hoehe: g.height,
              reihenfolge: reihenfolge,
              inhalt: anzahl > 1 ? '$name · Seite ${i + 1}' : name,
              datei: datei,
              stil: {...standardPdf, 'seite': i},
            ),
          ));
        }
        continue;
      }
      final b = await bildVorbereiten(r);
      if (b == null) continue;
      // Längere Seite höchstens bildGroesse, kleine Bilder in Pixelgröße.
      final f = math.min(
        1.0,
        ErryBoard.bildGroesse / math.max(b.breite, b.hoehe),
      );
      final g = Size(b.breite * f, b.hoehe * f);
      stuecke.add((
        g,
        (x, y, reihenfolge) async {
          final datei = await _daten.dateiAblegen(b.inhalt, b.endung);
          final original = b.original;
          final originalDatei = original == null
              ? null
              : await _daten.dateiAblegen(original.inhalt, original.endung);
          return BoardElement(
            id: neueId(),
            seiteId: widget.seiteId,
            art: ElementArt.bild,
            x: x,
            y: y,
            breite: g.width,
            hoehe: g.height,
            reihenfolge: reihenfolge,
            inhalt: b.name,
            datei: datei,
            stil: {...standardBild, 'original': ?originalDatei},
          );
        },
      ));
    }
    if (stuecke.isEmpty || !mounted) return false;
    final box = context.findRenderObject() as RenderBox?;
    final ort =
        mitte ??
        _kamera.bildZuWelt(
          box != null && box.hasSize
              ? box.size.center(Offset.zero)
              : Offset.zero,
        );
    final gesamt =
        stuecke.fold<double>(0, (s, t) => s + t.$1.width) +
        ErryBoard.bildAbstand * (stuecke.length - 1);
    var x = ort.dx - gesamt / 2;
    var reihenfolge = await _daten.elementReihenfolgeOben(widget.seiteId);
    final neu = <BoardElement>[];
    for (final (g, bauen) in stuecke) {
      neu.add(await bauen(x, ort.dy - g.height / 2, reihenfolge));
      x += g.width + ErryBoard.bildAbstand;
      reihenfolge = zwischen(reihenfolge, null);
    }
    if (!mounted) return false;
    setState(() => _werkzeug = Werkzeug.auswahl);
    final nurBilder = neu.every((e) => e.art == ElementArt.bild);
    final nurPdf = neu.every((e) => e.art == ElementArt.pdf);
    await _ausfuehren(
      BoardOperation.anlegen(
        neu,
        jetzt: DateTime.now(),
        name: nurBilder
            ? (neu.length == 1 ? 'Bild hinzufügen' : 'Bilder hinzufügen')
            : nurPdf
            ? 'PDF hinzufügen'
            : 'Dateien hinzufügen',
      ),
    );
    _auswahl.setzen([for (final e in neu) e.id]);
    return true;
  }

  /// Fragt bei PDFs mit mehreren Seiten: nur die erste (false) oder alle
  /// nebeneinander (true)? Null: abgebrochen.
  Future<bool?> _seitenFragen(
    String name,
    int anzahl,
  ) => erryDialogZeigen<bool>(
    context,
    titel: 'PDF einfügen',
    inhalt: (ctx, schliessen) => Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          '„$name“ hat $anzahl Seiten.',
          style: ErryText.oberflaeche.copyWith(color: ErryTheme.of(ctx).text1),
        ),
        Padding(
          padding: const EdgeInsets.only(top: ErrySpace.x6),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              ErryKnopf(label: 'Abbrechen', onTap: schliessen),
              const SizedBox(width: ErrySpace.x2),
              ErryKnopf(label: 'Erste Seite', onTap: () => schliessen(false)),
              const SizedBox(width: ErrySpace.x2),
              ErryKnopf(
                label: 'Alle $anzahl Seiten',
                aktiv: true,
                onTap: () => schliessen(true),
              ),
            ],
          ),
        ),
      ],
    ),
  );

  Future<void> _bildAuswaehlen() async {
    final roh = await dateienAuswaehlen();
    if (roh.isNotEmpty) await _dateienHinzufuegen(roh);
  }

  /// ⌘V: Bilder aus der Zwischenablage haben Vorrang vor kopierten
  /// Board-Elementen (Erry schreibt beim Kopieren immer Text hinein).
  Future<bool> _systemEinfuegen() async {
    final roh = await dateienAusZwischenablage();
    if (roh.isEmpty) return false;
    return _dateienHinzufuegen(roh);
  }

  Future<void> _abgelegt(PerformDropEvent e) async {
    final mitte = _kamera.bildZuWelt(e.position.local);
    final roh = <RohDatei>[];
    for (final item in e.session.items) {
      final leser = item.dataReader;
      if (leser == null) continue;
      if (await dateiAus(leser) case final b?) roh.add(b);
    }
    if (roh.isNotEmpty) await _dateienHinzufuegen(roh, mitte: mitte);
  }

  /// Bilder aus Finder, Explorer oder Browser hineinziehen. In Widget-Tests
  /// fehlt der native Teil dafür, dort ohne.
  Widget _ablegbar(Widget kind) {
    if (Platform.environment.containsKey('FLUTTER_TEST')) return kind;
    return DropRegion(
      formats: dateiFormate,
      hitTestBehavior: HitTestBehavior.opaque,
      onDropOver: (e) =>
          e.session.allowedOperations.contains(DropOperation.copy)
          ? DropOperation.copy
          : DropOperation.none,
      onPerformDrop: _abgelegt,
      child: kind,
    );
  }

  void _tippen(Offset welt, BoardElement? treffer) {
    // Läuft gerade ein Textfeld, hat der Klick es schon beendet (das Board
    // holt sich beim Drücken den Fokus).
    if (_bearbeitet != null) return;
    if (_werkzeug != Werkzeug.auswahl) {
      unawaited(_anlegen(_werkzeug.standard(welt)));
    }
  }

  void _doppelTippen(Offset welt, BoardElement? treffer) {
    if (treffer != null &&
        ElementStil.hatText(treffer) &&
        !ElementStil.gesperrtVon(treffer)) {
      setState(() => _bearbeitet = treffer.id);
    } else if (treffer == null && _werkzeug == Werkzeug.auswahl) {
      // Doppelklick auf freie Fläche: neuer Text dort (wie in Freeform).
      setState(() => _werkzeug = Werkzeug.text);
      unawaited(_anlegen(Werkzeug.text.standard(welt)));
    }
  }

  void _aufgezogen(Offset start, Offset ende) {
    if (_werkzeug == Werkzeug.linie) {
      // Linie: Rechteck von Start bis Ende; die Diagonale ist die Linie.
      final r = Rect.fromLTRB(start.dx, start.dy, ende.dx, ende.dy);
      unawaited(_anlegen(r));
      return;
    }
    final r = Rect.fromPoints(start, ende);
    final klein =
        math.max(r.width, r.height) * _kamera.zoom < ErryBoard.aufziehenMin;
    unawaited(_anlegen(klein ? _werkzeug.standard(start) : r));
  }

  void _textFertig(String text, double hoehe) {
    final id = _bearbeitet;
    setState(() => _bearbeitet = null);
    _ansicht.currentState?.fokussieren();
    final e = id == null ? null : _szene.element(id);
    if (e == null) return;
    if (e.art == ElementArt.text && text.trim().isEmpty) {
      // Leerer Text verschwindet (in den Papierkorb, rückgängig möglich).
      unawaited(
        _ausfuehren(BoardOperation.loeschen([e], jetzt: DateTime.now())),
      );
      return;
    }
    unawaited(
      _ausfuehren(
        BoardOperation.aendern('Text', [e], (x) {
          return {
            if (x.inhalt != text) 'inhalt': text,
            if (x.art == ElementArt.text &&
                (x.hoehe - (hoehe + 2 * ElementStil.innenabstandVon(x))).abs() >
                    0.5)
              'hoehe': hoehe + 2 * ElementStil.innenabstandVon(x),
          };
        }),
      ),
    );
  }

  // -------------------------------------------------------------------------

  // -------------------------------------------------------------------------
  // Einstellungs-Panel
  // -------------------------------------------------------------------------

  List<BoardElement> get _ausgewaehlt => [
    for (final e in _szene.elemente)
      if (_auswahl.enthaelt(e.id)) e,
  ];

  /// Änderung aus dem Panel für alle ausgewählten Elemente. Gesperrtes
  /// lässt sich nur entsperren. Text-Elemente wachsen mit ihrem Text.
  void _panelAendern(String name, Map<String, Object?> neu) {
    const nurLage = {'x', 'y', 'drehung'};
    final sperren = neu.keys.every((k) => k == 's.${ElementStil.gesperrt}');
    final op = BoardOperation.aendern(name, _ausgewaehlt, (e) {
      if (ElementStil.gesperrtVon(e) && !sperren) return const {};
      final f = e.felder;
      final n = <String, Object?>{
        for (final x in neu.entries)
          if (f[x.key] != x.value) x.key: x.value,
      };
      if (n.isEmpty) return n;
      if (e.art == ElementArt.text &&
          !n.containsKey('hoehe') &&
          !n.keys.every(nurLage.contains)) {
        final h = textHoehe(BoardElement.ausFeldern(e.id, {...f, ...n}));
        if ((h - e.hoehe).abs() > 0.5) n['hoehe'] = h;
      }
      return n;
    });
    unawaited(_ausfuehren(op));
  }

  /// „Als Standard festlegen“: Stil des ersten ausgewählten Elements (ohne
  /// Inhalts-Werte wie die PDF-Seite).
  Future<String> _alsStandard({required bool projekt}) async {
    final e = _ausgewaehlt.firstOrNull;
    if (e == null) return '';
    await _daten.standardSetzen(
      BoardStandard(
        art: e.art,
        projektId: projekt ? widget.projektId : null,
        stil: {
          for (final x in e.stil.entries)
            if (!ElementStil.nurInhalt.contains(x.key)) x.key: x.value,
        },
      ),
    );
    return projekt
        ? 'Festgelegt für neue Elemente in diesem Projekt.'
        : 'Festgelegt für neue Elemente in allen Projekten.';
  }

  Widget _panel(BuildContext context) {
    final c = ErryTheme.of(context);
    final offen = Umgebung.nav(context).einstellungen;
    final reduziert = ErryAccess.reduceMotion(context);
    const breite = ErrySize.einstellungsPanel + 1; // mit Haarlinie
    return AnimatedContainer(
      duration: reduziert ? ErryMotion.reduziert : ErryMotion.seitenleiste,
      curve: ErryMotion.seitenleisteKurve,
      width: offen ? breite : 0,
      child: ClipRect(
        child: OverflowBox(
          alignment: Alignment.topLeft,
          minWidth: breite,
          maxWidth: breite,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const ErryHairline(vertical: true),
              Expanded(
                child: ColoredBox(
                  color: c.rahmen,
                  child: ListenableBuilder(
                    listenable: _auswahl,
                    builder: (context, _) => EinstellungsPanel(
                      auswahl: _ausgewaehlt,
                      onAendern: _panelAendern,
                      onStandard: _alsStandard,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final board = _board(context);
    // Kein Panel auf dem iPhone (KONZEPT.md, 6). Es liegt außerhalb der
    // Board-Kürzel, damit Tippen in seinen Feldern keine Werkzeuge wählt.
    if (Platform.isIOS) return board;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Expanded(child: board),
        _panel(context),
      ],
    );
  }

  Widget _board(BuildContext context) {
    final mac =
        defaultTargetPlatform == TargetPlatform.macOS ||
        defaultTargetPlatform == TargetPlatform.iOS;
    SingleActivator taste(LogicalKeyboardKey k, {bool shift = false}) =>
        SingleActivator(k, meta: mac, control: !mac, shift: shift);
    final bearbeitet = _bearbeitet == null
        ? null
        : _szene.element(_bearbeitet!);
    void werkzeug(Werkzeug w) => setState(() => _werkzeug = w);
    return CallbackShortcuts(
      // Solange ein Textfeld offen ist, gehören ⌘Z und Buchstaben ihm.
      bindings: {
        if (_bearbeitet == null) ...{
          taste(LogicalKeyboardKey.keyZ): _zurueck,
          taste(LogicalKeyboardKey.keyZ, shift: true): _vor,
          const SingleActivator(LogicalKeyboardKey.keyV): () =>
              werkzeug(Werkzeug.auswahl),
          const SingleActivator(LogicalKeyboardKey.keyT): () =>
              werkzeug(Werkzeug.text),
          const SingleActivator(LogicalKeyboardKey.keyN): () =>
              werkzeug(Werkzeug.notiz),
          const SingleActivator(LogicalKeyboardKey.keyR): () =>
              werkzeug(Werkzeug.rechteck),
          const SingleActivator(LogicalKeyboardKey.keyO): () =>
              werkzeug(Werkzeug.ellipse),
          const SingleActivator(LogicalKeyboardKey.keyL): () =>
              werkzeug(Werkzeug.linie),
          const SingleActivator(LogicalKeyboardKey.keyB): () =>
              unawaited(_bildAuswaehlen()),
        },
      },
      child: Stack(
        children: [
          Positioned.fill(
            child: _ablegbar(
              MouseRegion(
                cursor: _werkzeug == Werkzeug.auswahl
                    ? MouseCursor.defer
                    : SystemMouseCursors.precise,
                child: BoardAnsicht(
                  key: _ansicht,
                  szene: _szene,
                  kamera: _kamera,
                  werkzeug: _werkzeug,
                  onTippen: _tippen,
                  onDoppelTippen: _doppelTippen,
                  onAufgezogen: _aufgezogen,
                  ohneText: _bearbeitet,
                  auswahl: _auswahl,
                  seiteId: widget.seiteId,
                  onOperation: (op) => unawaited(_ausfuehren(op)),
                  onEscape: () => werkzeug(Werkzeug.auswahl),
                  bilder: _bilder,
                  pdfs: _pdfs,
                  onSystemEinfuegen: _systemEinfuegen,
                  ueberlagerung: bearbeitet == null
                      ? null
                      : TextBearbeiter(
                          key: ValueKey('text:${bearbeitet.id}'),
                          element: bearbeitet,
                          kamera: _kamera,
                          onFertig: _textFertig,
                        ),
                ),
              ),
            ),
          ),
          Positioned(
            left: 0,
            right: 0,
            bottom: ErrySpace.x4,
            child: Center(
              child: _Palette(
                aktiv: _werkzeug,
                onWahl: werkzeug,
                onBild: () => unawaited(_bildAuswaehlen()),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Werkzeugpalette aus Glas unten mittig (STIL.md, 9). Feinschliff folgt in
/// Schritt 8.
class _Palette extends StatelessWidget {
  const _Palette({
    required this.aktiv,
    required this.onWahl,
    required this.onBild,
  });

  final Werkzeug aktiv;
  final ValueChanged<Werkzeug> onWahl;
  final VoidCallback onBild;

  static const _knoepfe = [
    (Werkzeug.auswahl, LucideIcons300.mousePointer2, 'Auswahl (V)'),
    (Werkzeug.text, LucideIcons300.type, 'Text (T)'),
    (Werkzeug.notiz, LucideIcons300.stickyNote, 'Notiz (N)'),
    (Werkzeug.rechteck, LucideIcons300.square, 'Rechteck (R)'),
    (Werkzeug.ellipse, LucideIcons300.circle, 'Ellipse (O)'),
    (Werkzeug.linie, LucideIcons300.minus, 'Linie (L)'),
  ];

  @override
  Widget build(BuildContext context) => ErryGlass(
    child: Padding(
      padding: const EdgeInsets.all(ErrySpace.x1),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (final (w, icon, name) in _knoepfe)
            ErryKnopf(
              icon: icon,
              aktiv: w == aktiv,
              breite: ErrySize.werkzeugknopf.width,
              hoehe: ErrySize.werkzeugknopf.height,
              hinweis: name,
              onTap: () => onWahl(w),
            ),
          ErryKnopf(
            icon: LucideIcons300.image,
            breite: ErrySize.werkzeugknopf.width,
            hoehe: ErrySize.werkzeugknopf.height,
            hinweis: 'Bild (B)',
            onTap: onBild,
          ),
        ],
      ),
    ),
  );
}
