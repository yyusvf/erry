import 'dart:async';
import 'dart:math' as math;

import 'package:erry_board/erry_board.dart';
import 'package:erry_core/erry_core.dart';
import 'package:erry_data/erry_data.dart';
import 'package:erry_ui/erry_ui.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:lucide_icons_flutter/lucide_icons_300.dart';

/// Eine Board-Seite im Arbeitsmodus (PHASE-2.md): Elemente aus der
/// Datenbank, gezeichnet von der Board-Engine, mit Werkzeugpalette,
/// Anlegen, Textbearbeitung und Rückgängig.
class BoardSeite extends StatefulWidget {
  const BoardSeite({required this.daten, required this.seiteId, super.key});

  final ErryDaten daten;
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
        (treffer.art == ElementArt.text || treffer.art == ElementArt.notiz)) {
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
            if (x.art == ElementArt.text && (x.hoehe - hoehe).abs() > 0.5)
              'hoehe': hoehe,
          };
        }),
      ),
    );
  }

  // -------------------------------------------------------------------------

  @override
  Widget build(BuildContext context) {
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
        },
      },
      child: Stack(
        children: [
          Positioned.fill(
            child: MouseRegion(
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
          Positioned(
            left: 0,
            right: 0,
            bottom: ErrySpace.x4,
            child: Center(
              child: _Palette(aktiv: _werkzeug, onWahl: werkzeug),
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
  const _Palette({required this.aktiv, required this.onWahl});

  final Werkzeug aktiv;
  final ValueChanged<Werkzeug> onWahl;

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
        ],
      ),
    ),
  );
}
