import 'dart:async';
import 'dart:math' as math;

import 'package:erry_ui/erry_ui.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/physics.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import 'package:erry_core/erry_core.dart';

import 'auswahl.dart';
import 'auswahl_maler.dart';
import 'bedienung.dart';
import 'befehle.dart';
import 'bilder.dart';
import 'element_stil.dart';
import 'pdf_seiten.dart';
import 'kamera.dart';
import 'maler.dart';
import 'szene.dart';
import 'werkzeug.dart';
import 'freihand.dart';

/// Das Board als eine Fläche (PHASE-2.md, Schritt 2): zeichnet die [szene]
/// durch die [kamera] und verarbeitet Verschieben und Zoomen von Trackpad,
/// Maus, Touch und Tastatur.
class BoardAnsicht extends StatefulWidget {
  const BoardAnsicht({
    required this.szene,
    required this.kamera,
    this.raster = true,
    this.autofokus = true,
    this.werkzeug = Werkzeug.auswahl,
    this.onTippen,
    this.onDoppelTippen,
    this.onAufgezogen,
    this.onGezeichnet,
    this.onRadiert,
    this.stift,
    this.ohneText,
    this.ueberlagerung,
    this.auswahl,
    this.seiteId,
    this.onOperation,
    this.onEscape,
    this.bilder,
    this.pdfs,
    this.vorschauen,
    this.onSystemEinfuegen,
    this.onKontextmenue,
    super.key,
  });

  /// Rechtsklick: globale Position fürs Menü und das Element darunter
  /// (schon ausgewählt; null: freie Fläche, Auswahl aufgehoben).
  final void Function(Offset global, BoardElement? treffer)? onKontextmenue;

  /// Auswahl; ohne sie ist das Board nur zum Ansehen.
  final Auswahl? auswahl;

  /// Seite, auf die eingefügt wird.
  final String? seiteId;

  /// Eine fertige Änderung (Verschieben, Löschen, Einfügen …) zum Speichern.
  final void Function(BoardOperation op)? onOperation;

  /// Escape ohne Auswahl (z. B. zurück zum Auswahl-Werkzeug).
  final VoidCallback? onEscape;

  /// Dekodierte Bilder für den Maler.
  final BildSpeicher? bilder;

  /// Gerenderte PDF-Seiten für den Maler.
  final PdfSpeicher? pdfs;

  /// Vorschaubilder für Datei-Karten.
  final BildSpeicher? vorschauen;

  /// ⌘V: Die App schaut zuerst in die Zwischenablage des Systems (Bilder,
  /// Dateien). Gibt sie `true` zurück, hat sie eingefügt; sonst werden
  /// kopierte Board-Elemente eingefügt.
  final Future<bool> Function()? onSystemEinfuegen;

  final Szene szene;
  final Kamera kamera;
  final bool raster;
  final bool autofokus;
  final Werkzeug werkzeug;

  /// Klick ohne Ziehen: Board-Punkt und das oberste Element darunter.
  final void Function(Offset welt, BoardElement? treffer)? onTippen;

  /// Doppelklick.
  final void Function(Offset welt, BoardElement? treffer)? onDoppelTippen;

  /// Mit einem Anlege-Werkzeug aufgezogen: Start und Ende auf dem Board.
  final void Function(Offset start, Offset ende)? onAufgezogen;

  /// Mit dem Stift gezeichnet: Punkte auf dem Board (PHASE-4.md, 8).
  final ValueChanged<List<Offset>>? onGezeichnet;

  /// Mit dem Radierer getroffene Freihand-Striche.
  final ValueChanged<Set<String>>? onRadiert;

  /// Farbe, Stärke und Deckkraft für die Vorschau beim Zeichnen (ohne:
  /// `text-1`, Standardstärke).
  final (Color, double, double)? stift;

  /// Element, dessen Text gerade im Textfeld bearbeitet wird.
  final String? ohneText;

  /// Liegt über dem Board (z. B. das Textfeld beim Bearbeiten).
  final Widget? ueberlagerung;

  @override
  State<BoardAnsicht> createState() => BoardAnsichtState();
}

class BoardAnsichtState extends State<BoardAnsicht>
    with TickerProviderStateMixin {
  final _texte = TextSpeicher();
  late final _animation = AnimationController(
    vsync: this,
    duration: ErryMotion.zoomTastatur,
  );
  Size _groesse = Size.zero;
  double _letzteSkalierung = 1;

  /// Zwei-Finger-Geste auf dem Touchscreen (iPhone, iPad).
  bool _touch = false;
  double _touchSkalierung = 1;

  /// Schwung nach dem Wischen mit zwei Fingern (STIL.md, 11): macOS gibt
  /// seinen eigenen Nachlauf nicht an Flutter weiter, daher wird er hier
  /// mit derselben Reibung wie bei Apple nachgebildet.
  late final _schwung = createTicker(_schwungSchritt);
  VelocityTracker? _tempo;
  bool _gezoomt = false;
  FrictionSimulation? _schwungX;
  FrictionSimulation? _schwungY;
  Offset _schwungBisher = Offset.zero;
  Offset? _ziehen;

  /// Gedrückter Zeiger fürs Werkzeug: Start auf dem Bildschirm.
  Offset? _druckStart;
  bool _bewegt = false;
  DateTime _letzterTipp = DateTime(0);
  Offset _letzterTippOrt = Offset.zero;

  /// Tastatur-Fokus des Boards (für Kürzel wie ⌘Z oder Werkzeug-Tasten).
  final _fokus = FocusNode(debugLabel: 'Board');

  /// Holt den Tastatur-Fokus aufs Board (z. B. nach dem Bearbeiten).
  void fokussieren() => _fokus.requestFocus();

  /// Zeigt ein Element mit neuer Höhe, ohne zu speichern (Text beim
  /// Tippen). Bleibt, bis der nächste Stand aus der Datenbank kommt.
  void hoeheVorschau(String id, double hoehe) {
    final e = widget.szene.element(id);
    if (e == null || (e.hoehe - hoehe).abs() < 0.5) return;
    widget.szene.vorschau([
      BoardElement.ausFeldern(e.id, {...e.felder, 'hoehe': hoehe}),
    ]);
    setState(() {});
  }

  /// Vorschau beim Aufziehen (Board-Koordinaten).
  final _vorschau = ValueNotifier<(Offset, Offset)?>(null);

  /// Strich, der gerade gezeichnet wird, und was der Radierer getroffen hat.
  final _strich = ValueNotifier<List<Offset>>(const []);
  final _radiert = <String>{};

  void _radieren(Offset bild) {
    final s = widget.szene;
    final welt = _k.bildZuWelt(bild);
    final treffer = s.amPunkt(welt, toleranz: ErryBoard.radiererFang / _k.zoom);
    if (treffer == null ||
        treffer.art != ElementArt.freihand ||
        !_radiert.add(treffer.id)) {
      return;
    }
    s.vorschau([
      for (final id in _radiert)
        if (s.gespeichert(id) case final e?)
          BoardElement.ausFeldern(id, {
            ...e.felder,
            's.${ElementStil.deckkraft}':
                ElementStil.deckkraftVon(e) * ErryBoard.radiererBlass,
          }),
    ]);
  }

  AuswahlBedienung? _bedienung;
  MouseCursor _zeiger = MouseCursor.defer;

  /// Zwischenablage für Board-Elemente (für alle Boards dieser Sitzung).
  static List<BoardElement> _ablage = const [];
  static int _eingefuegt = 0;

  AuswahlBedienung? get _b {
    final a = widget.auswahl;
    if (a == null) return null;
    final b = _bedienung;
    if (b != null && b.auswahl == a && b.szene == widget.szene) return b;
    return _bedienung = AuswahlBedienung(widget.szene, a, widget.kamera);
  }

  bool get _umschalt => HardwareKeyboard.instance.isShiftPressed;

  void _op(BoardOperation? op) {
    if (op == null || op.leer) return;
    widget.onOperation?.call(op);
  }

  // Befehle auf der Auswahl ---------------------------------------------------

  Set<String> get _ids => widget.auswahl?.ids ?? const {};

  /// Ausgewählt und nicht gesperrt: nur das lässt sich löschen und bewegen.
  Set<String> get _frei => {
    for (final id in _ids)
      if (widget.szene.element(id) case final e?
          when !ElementStil.gesperrtVon(e))
        id,
  };

  void loeschen() {
    final frei = _frei;
    if (frei.isEmpty) return;
    _op(BoardBefehle.loeschen(widget.szene, frei));
    widget.auswahl!.setzen(_ids.difference(frei));
  }

  void duplizieren() {
    final seite = widget.seiteId;
    if (_ids.isEmpty || seite == null) return;
    final (op, neu) = BoardBefehle.duplizieren(
      widget.szene,
      _ids,
      seiteId: seite,
    );
    _op(op);
    widget.auswahl!.setzen(neu);
  }

  /// Der Text, den das Board zuletzt beim Kopieren in die Zwischenablage
  /// des Systems geschrieben hat. So erkennt ⌘V, ob dort noch Errys eigene
  /// Kopie liegt (z. B. eine Link-Karte) oder etwas von außen.
  String? get zuletztKopiert => _zuletztKopiert;
  String? _zuletztKopiert;

  void kopieren({bool ausschneiden = false}) {
    if (_ids.isEmpty) return;
    final mitInhalt = widget.szene.mitKindern(_ids);
    _ablage = [
      for (final e in widget.szene.elemente)
        if (mitInhalt.contains(e.id)) e,
    ];
    _eingefuegt = 0;
    // Texte zusätzlich als normaler Text, z. B. für andere Programme.
    final text = _ablage
        .where((e) => !e.istGruppe)
        .map((e) => e.inhalt)
        .where(
          (t) =>
              t.isNotEmpty &&
              !const ['rechteck', 'ellipse', 'linie'].contains(t),
        )
        .join('\n\n');
    // Immer schreiben, auch leer: Sonst läge beim nächsten ⌘V noch ein
    // früher kopiertes Bild aus einem anderen Programm darin.
    _zuletztKopiert = text;
    unawaited(Clipboard.setData(ClipboardData(text: text)));
    if (ausschneiden) loeschen();
  }

  Future<void> einfuegen() async {
    final system = widget.onSystemEinfuegen;
    if (system != null && await system()) return;
    if (!mounted) return;
    final seite = widget.seiteId;
    if (_ablage.isEmpty || seite == null) return;
    _eingefuegt++;
    final (op, neu) = BoardBefehle.kopien(
      widget.szene,
      _ablage,
      seiteId: seite,
      versatz: Offset(16.0 * _eingefuegt, 16.0 * _eingefuegt),
      name: 'Einfügen',
    );
    _op(op);
    widget.auswahl?.setzen(neu);
  }

  /// Alles auswählen: Gruppen als Ganzes, in einer betretenen Gruppe nur
  /// ihr Inhalt.
  void allesAuswaehlen() {
    final a = widget.auswahl;
    if (a == null) return;
    final innen = a.innen;
    a.setzen(
      innen != null
          ? widget.szene.kinderVon(innen)
          : {
              for (final e in widget.szene.elemente)
                if ((!e.istGruppe || e.eltern == null) &&
                    widget.szene.erreichbar(e.id))
                  widget.szene.waehlbar(e.id),
            },
    );
  }

  /// ⌘G: Auswahl gruppieren.
  void gruppieren() {
    final frei = _frei;
    final ergebnis = BoardBefehle.gruppieren(widget.szene, frei);
    if (ergebnis == null) return;
    _op(ergebnis.$1);
    widget.auswahl!.setzen({ergebnis.$2});
  }

  /// ⇧⌘G: ausgewählte Gruppen auflösen, ihre Teile bleiben ausgewählt.
  void aufloesen() {
    final ergebnis = BoardBefehle.aufloesen(widget.szene, _frei);
    if (ergebnis == null) return;
    _op(ergebnis.$1);
    widget.auswahl!.setzen(ergebnis.$2);
  }

  void schubsen(Offset richtung) {
    final frei = _frei;
    if (frei.isEmpty) return;
    final schritt = _umschalt ? 10.0 : 1.0;
    _op(BoardBefehle.verschieben(widget.szene, frei, richtung * schritt));
  }

  void escape() {
    final a = widget.auswahl;
    final innen = a?.innen;
    if (a != null && innen != null) {
      // Aus der Gruppe heraus: wieder die ganze Gruppe auswählen.
      a
        ..innen = null
        ..setzen({innen});
    } else if (_ids.isNotEmpty) {
      widget.auswahl!.leeren();
    } else {
      widget.onEscape?.call();
    }
  }

  void _hover(PointerHoverEvent e) {
    final b = _b;
    final neu = b == null || widget.werkzeug != Werkzeug.auswahl
        ? MouseCursor.defer
        : AuswahlBedienung.zeigerFuer(b.griffAmPunkt(e.localPosition));
    if (neu != _zeiger) setState(() => _zeiger = neu);
  }

  /// Ab dieser Bewegung (Bildschirm) ist es kein Klick mehr.
  static const _klickSpiel = 4.0;

  Kamera get _k => widget.kamera;

  @override
  void dispose() {
    _schwung.dispose();
    _animation.dispose();
    _vorschau.dispose();
    _strich.dispose();
    _fokus.dispose();
    super.dispose();
  }

  void _druck(PointerDownEvent e) {
    _schwungStoppen();
    // Ziehen mit Leertaste oder mittlerer Maustaste.
    final mitte = e.buttons & kMiddleMouseButton != 0;
    if (e.kind == PointerDeviceKind.mouse && (mitte || _leertaste)) {
      _ziehen = e.localPosition;
      return;
    }
    if (e.buttons & kSecondaryButton != 0) {
      _kontext(e);
      return;
    }
    if (e.buttons & kPrimaryButton == 0) return;
    // Klick aufs Board holt die Tastatur (und beendet ein offenes
    // Textfeld, weil es dabei den Fokus verliert).
    if (!_fokus.hasPrimaryFocus) _fokus.requestFocus();
    _druckStart = e.localPosition;
    _bewegt = false;
    if (widget.werkzeug == Werkzeug.stift) {
      _strich.value = [_k.bildZuWelt(e.localPosition)];
      return;
    }
    if (widget.werkzeug == Werkzeug.radierer) {
      _radiert.clear();
      _radieren(e.localPosition);
      return;
    }
    if (widget.werkzeug == Werkzeug.auswahl && widget.ohneText == null) {
      _b?.druck(e.localPosition, umschalt: _umschalt);
    }
  }

  /// Rechtsklick: Element darunter auswählen (wenn es nicht schon dazu
  /// gehört), dann das Menü der App.
  void _kontext(PointerDownEvent e) {
    final melden = widget.onKontextmenue;
    if (melden == null || widget.ohneText != null) return;
    if (!_fokus.hasPrimaryFocus) _fokus.requestFocus();
    final welt = _k.bildZuWelt(e.localPosition);
    final treffer = widget.szene.amPunkt(welt, toleranz: 4 / _k.zoom);
    final a = widget.auswahl;
    if (a != null) {
      if (treffer == null) {
        a.leeren();
      } else {
        final innen = a.innen;
        if (innen != null && !widget.szene.liegtIn(treffer.id, innen)) {
          a.innen = null;
        }
        final id = widget.szene.waehlbar(treffer.id, innen: a.innen);
        if (!a.enthaelt(id)) a.setzen({id});
      }
    }
    melden(e.position, treffer);
  }

  void nachVorne() => _op(BoardBefehle.nachVorne(widget.szene, _ids));

  void nachHinten() => _op(BoardBefehle.nachHinten(widget.szene, _ids));

  void _bewegung(PointerMoveEvent e) {
    final z = _ziehen;
    if (z != null) {
      _k.schieben(e.localPosition - z);
      _ziehen = e.localPosition;
      return;
    }
    final s = _druckStart;
    if (s == null) return;
    if (widget.werkzeug == Werkzeug.stift) {
      _strich.value = [..._strich.value, _k.bildZuWelt(e.localPosition)];
      return;
    }
    if (widget.werkzeug == Werkzeug.radierer) {
      _radieren(e.localPosition);
      return;
    }
    if ((e.localPosition - s).distance > _klickSpiel) _bewegt = true;
    if (!_bewegt) return;
    if (widget.werkzeug != Werkzeug.auswahl) {
      _vorschau.value = (_k.bildZuWelt(s), _k.bildZuWelt(e.localPosition));
    } else {
      _b
        ?..groesse = context.size ?? Size.zero
        ..bewegung(e.localPosition, umschalt: _umschalt, einrasten: !_taste);
    }
  }

  void _los(PointerUpEvent e) {
    _ziehen = null;
    final s = _druckStart;
    _druckStart = null;
    _vorschau.value = null;
    if (s == null) return;
    if (widget.werkzeug == Werkzeug.stift) {
      final punkte = _strich.value;
      _strich.value = const [];
      if (punkte.isNotEmpty) widget.onGezeichnet?.call(punkte);
      return;
    }
    if (widget.werkzeug == Werkzeug.radierer) {
      // Blass bleiben, bis die Striche im Papierkorb sind.
      if (_radiert.isEmpty) return;
      widget.szene.vorschauBisZumNaechstenStand();
      widget.onRadiert?.call({..._radiert});
      _radiert.clear();
      return;
    }
    final welt = _k.bildZuWelt(e.localPosition);
    if (widget.werkzeug == Werkzeug.auswahl) {
      _op(_b?.los(bewegt: _bewegt));
    }
    if (_bewegt) {
      if (widget.werkzeug != Werkzeug.auswahl) {
        widget.onAufgezogen?.call(_k.bildZuWelt(s), welt);
      }
      return;
    }
    final treffer = widget.szene.amPunkt(welt, toleranz: 4 / _k.zoom);
    final jetzt = DateTime.now();
    final doppelt =
        jetzt.difference(_letzterTipp) < const Duration(milliseconds: 350) &&
        (e.localPosition - _letzterTippOrt).distance < 8;
    _letzterTipp = doppelt ? DateTime(0) : jetzt;
    _letzterTippOrt = e.localPosition;
    final a = widget.auswahl;
    if (doppelt && treffer != null && a != null) {
      // Doppelklick auf eine Gruppe geht hinein und wählt das Teil darin.
      final id = widget.szene.waehlbar(treffer.id, innen: a.innen);
      if (id != treffer.id && widget.szene.element(id)!.istGruppe) {
        a
          ..innen = id
          ..setzen({widget.szene.waehlbar(treffer.id, innen: id)});
        return;
      }
    }
    if (doppelt) {
      widget.onDoppelTippen?.call(welt, treffer);
    } else {
      widget.onTippen?.call(welt, treffer);
    }
  }

  void _abbruch() {
    _b?.abbrechen();
    _strich.value = const [];
    if (_radiert.isNotEmpty) {
      _radiert.clear();
      widget.szene.vorschauEnde();
    }
    _ziehen = null;
    _druckStart = null;
    _vorschau.value = null;
  }

  bool get _taste {
    final k = HardwareKeyboard.instance;
    return k.isMetaPressed || k.isControlPressed;
  }

  bool get _leertaste => HardwareKeyboard.instance.logicalKeysPressed.contains(
    LogicalKeyboardKey.space,
  );

  /// Weicher Übergang zu [pan] und [zoom] (Tastatur-Zoom, „Alles zeigen“).
  void gleitenZu(Offset pan, double zoom) {
    _schwungStoppen();
    final p0 = _k.pan;
    final z0 = _k.zoom;
    if (ErryAccess.reduceMotion(context)) {
      _k.setzen(pan, zoom);
      return;
    }
    final kurve = CurvedAnimation(
      parent: _animation,
      curve: ErryMotion.ausklingend,
    );
    void schritt() {
      final t = kurve.value;
      // Zoom logarithmisch, damit er gleichmäßig wirkt.
      final z = math.exp(math.log(z0) + (math.log(zoom) - math.log(z0)) * t);
      // Mittelpunkt des Bildschirms bleibt auf der Linie zwischen den
      // beiden Ansichten.
      final mitte = _groesse.center(Offset.zero);
      final w0 = (mitte - p0) / z0;
      final w1 = (mitte - pan) / zoom;
      final w = Offset.lerp(w0, w1, t)!;
      _k.setzen(mitte - w * z, z);
    }

    _animation
      ..stop()
      ..reset();
    kurve.addListener(schritt);
    _animation.forward().whenComplete(() => kurve.removeListener(schritt));
  }

  void zoomStufe({required bool groesser}) {
    final ziel = Kamera.naechsteStufe(_k.zoom, groesser: groesser);
    final mitte = _groesse.center(Offset.zero);
    final welt = _k.bildZuWelt(mitte);
    gleitenZu(mitte - welt * ziel, ziel);
  }

  void zoom100() {
    final mitte = _groesse.center(Offset.zero);
    final welt = _k.bildZuWelt(mitte);
    gleitenZu(mitte - welt, 1);
  }

  /// Alles zeigen (⇧1); leeres Board: Ursprung bei 100 %.
  void allesZeigen() {
    final g = widget.szene.gesamt;
    if (g == null) {
      gleitenZu(_groesse.center(Offset.zero), 1);
      return;
    }
    final (pan, zoom) = Kamera.eingepasst(g, _groesse);
    gleitenZu(pan, zoom);
  }

  void _signal(PointerSignalEvent e) {
    // Auch das Auflegen der Finger während des Nachlaufs kommt hier an.
    _animation.stop();
    _schwungStoppen();
    if (e is PointerScrollEvent) {
      if (_taste) {
        _k.zoomUm(e.localPosition, math.exp(-e.scrollDelta.dy / 300));
      } else {
        _k.schieben(-e.scrollDelta);
      }
    } else if (e is PointerScaleEvent) {
      _k.zoomUm(e.localPosition, e.scale);
    }
  }

  void _panZoomStart(PointerPanZoomStartEvent e) {
    _animation.stop();
    _schwungStoppen();
    _letzteSkalierung = 1;
    _gezoomt = false;
    _tempo = VelocityTracker.withKind(PointerDeviceKind.trackpad)
      ..addPosition(e.timeStamp, Offset.zero);
  }

  void _panZoom(PointerPanZoomUpdateEvent e) {
    _animation.stop();
    final f = e.scale / _letzteSkalierung;
    _letzteSkalierung = e.scale;
    if ((f - 1).abs() > 0.0001) {
      _gezoomt = true;
      _k.zoomUm(e.localPosition, f);
    }
    _k.schieben(e.panDelta);
    _tempo?.addPosition(e.timeStamp, e.pan);
  }

  void _panZoomEnde(PointerPanZoomEndEvent e) {
    final tempo = _tempo;
    _tempo = null;
    // Nach dem Zoomen kein Nachlauf (wie in Freeform).
    if (tempo == null || _gezoomt || ErryAccess.reduceMotion(context)) return;
    final v = tempo.getVelocity().pixelsPerSecond;
    if (v.distance < ErryMotion.schwungMindestens) return;
    const genau = Tolerance(velocity: ErryMotion.schwungMindestens / 4);
    _schwungX = FrictionSimulation(
      ErryMotion.schwungReibung,
      0,
      v.dx,
      tolerance: genau,
    );
    _schwungY = FrictionSimulation(
      ErryMotion.schwungReibung,
      0,
      v.dy,
      tolerance: genau,
    );
    _schwungBisher = Offset.zero;
    unawaited(_schwung.start());
  }

  void _schwungSchritt(Duration vergangen) {
    final sx = _schwungX;
    final sy = _schwungY;
    if (sx == null || sy == null) return;
    final t = vergangen.inMicroseconds / Duration.microsecondsPerSecond;
    final weg = Offset(sx.x(t), sy.x(t));
    _k.schieben(weg - _schwungBisher);
    _schwungBisher = weg;
    if (sx.isDone(t) && sy.isDone(t)) _schwungStoppen();
  }

  void _schwungStoppen() {
    if (_schwung.isActive) _schwung.stop();
    _schwungX = null;
    _schwungY = null;
  }

  @override
  Widget build(BuildContext context) {
    final c = ErryTheme.of(context);
    final mac =
        defaultTargetPlatform == TargetPlatform.macOS ||
        defaultTargetPlatform == TargetPlatform.iOS;
    SingleActivator taste(LogicalKeyboardKey k, {bool shift = false}) =>
        SingleActivator(k, meta: mac, control: !mac, shift: shift);
    return CallbackShortcuts(
      bindings: {
        taste(LogicalKeyboardKey.equal): () => zoomStufe(groesser: true),
        taste(LogicalKeyboardKey.add): () => zoomStufe(groesser: true),
        taste(LogicalKeyboardKey.equal, shift: true): () =>
            zoomStufe(groesser: true),
        taste(LogicalKeyboardKey.minus): () => zoomStufe(groesser: false),
        taste(LogicalKeyboardKey.digit0): zoom100,
        const SingleActivator(LogicalKeyboardKey.digit1, shift: true):
            allesZeigen,
        if (widget.auswahl != null && widget.ohneText == null) ...{
          const SingleActivator(LogicalKeyboardKey.backspace): loeschen,
          const SingleActivator(LogicalKeyboardKey.delete): loeschen,
          taste(LogicalKeyboardKey.keyD): duplizieren,
          taste(LogicalKeyboardKey.keyC): kopieren,
          taste(LogicalKeyboardKey.keyX): () => kopieren(ausschneiden: true),
          taste(LogicalKeyboardKey.keyV): einfuegen,
          taste(LogicalKeyboardKey.keyA): allesAuswaehlen,
          taste(LogicalKeyboardKey.keyG): gruppieren,
          taste(LogicalKeyboardKey.keyG, shift: true): aufloesen,
          taste(LogicalKeyboardKey.keyF, shift: true): nachVorne,
          taste(LogicalKeyboardKey.keyB, shift: true): nachHinten,
          const SingleActivator(LogicalKeyboardKey.escape): escape,
          for (final (k, r) in [
            (LogicalKeyboardKey.arrowLeft, const Offset(-1, 0)),
            (LogicalKeyboardKey.arrowRight, const Offset(1, 0)),
            (LogicalKeyboardKey.arrowUp, const Offset(0, -1)),
            (LogicalKeyboardKey.arrowDown, const Offset(0, 1)),
          ]) ...{
            SingleActivator(k): () => schubsen(r),
            SingleActivator(k, shift: true): () => schubsen(r),
          },
        },
      },
      child: Focus(
        focusNode: _fokus,
        autofocus: widget.autofokus,
        child: LayoutBuilder(
          builder: (context, g) {
            _groesse = g.biggest;
            return ClipRect(
              // Inhalt nie über Seitenleiste und Topbar zeichnen.
              child: MouseRegion(
                cursor: _zeiger,
                onHover: _hover,
                child: Listener(
                  onPointerSignal: _signal,
                  onPointerPanZoomStart: _panZoomStart,
                  onPointerPanZoomUpdate: _panZoom,
                  onPointerPanZoomEnd: _panZoomEnde,
                  onPointerDown: _druck,
                  onPointerMove: _bewegung,
                  onPointerUp: _los,
                  onPointerCancel: (_) => _abbruch(),
                  child: RawGestureDetector(
                    gestures: {
                      // Touch: ein Finger verschiebt, zwei zoomen.
                      ScaleGestureRecognizer:
                          GestureRecognizerFactoryWithHandlers<
                            ScaleGestureRecognizer
                          >(
                            () => ScaleGestureRecognizer(
                              supportedDevices: {PointerDeviceKind.touch},
                            ),
                            (r) => r
                              ..onStart = (d) {
                                // Trackpad-Gesten erkennt dieser Erkenner
                                // trotz supportedDevices mit; die laufen
                                // schon über den Listener (sonst doppelt).
                                _touch = d.kind == PointerDeviceKind.touch;
                                if (!_touch) return;
                                _animation.stop();
                                _schwungStoppen();
                                _touchSkalierung = 1;
                              }
                              ..onUpdate = (d) {
                                if (!_touch) return;
                                // Mit Anlege-Werkzeug zieht ein Finger auf
                                // statt zu verschieben.
                                if (d.pointerCount < 2 &&
                                    widget.werkzeug != Werkzeug.auswahl) {
                                  return;
                                }
                                final f = d.scale / _touchSkalierung;
                                _touchSkalierung = d.scale;
                                if ((f - 1).abs() > 0.0001) {
                                  _k.zoomUm(d.localFocalPoint, f);
                                }
                                _k.schieben(d.focalPointDelta);
                              },
                          ),
                    },
                    child: Stack(
                      fit: StackFit.expand,
                      children: [
                        RepaintBoundary(
                          child: CustomPaint(
                            painter: BoardMaler(
                              szene: widget.szene,
                              kamera: _k,
                              farben: c,
                              texte: _texte,
                              raster: widget.raster,
                              ohneText: widget.ohneText,
                              bilder: widget.bilder,
                              pdfs: widget.pdfs,
                              vorschauen: widget.vorschauen,
                              pixelDichte: MediaQuery.devicePixelRatioOf(
                                context,
                              ),
                            ),
                          ),
                        ),
                        // Leichte Schicht darüber: Vorschau beim Aufziehen.
                        IgnorePointer(
                          child: CustomPaint(
                            painter: _VorschauMaler(
                              vorschau: _vorschau,
                              kamera: _k,
                              werkzeug: widget.werkzeug,
                              farbe: c.auswahl,
                            ),
                          ),
                        ),
                        IgnorePointer(
                          child: CustomPaint(
                            painter: _StiftMaler(
                              strich: _strich,
                              kamera: _k,
                              stift:
                                  widget.stift ??
                                  (c.text1, ErryBoard.stiftStaerke, 1.0),
                            ),
                          ),
                        ),
                        if (widget.auswahl case final a?)
                          IgnorePointer(
                            child: CustomPaint(
                              painter: AuswahlMaler(
                                szene: widget.szene,
                                auswahl: a,
                                kamera: _k,
                                farben: c,
                                griffe: widget.ohneText == null,
                              ),
                            ),
                          ),
                        ?widget.ueberlagerung,
                      ],
                    ),
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

/// Der Strich, während er gezeichnet wird: gleich in Farbe und Stärke.
class _StiftMaler extends CustomPainter {
  _StiftMaler({required this.strich, required this.kamera, required this.stift})
    : super(repaint: Listenable.merge([strich, kamera]));

  final ValueNotifier<List<Offset>> strich;
  final Kamera kamera;
  final (Color, double, double) stift;

  @override
  void paint(Canvas canvas, Size size) {
    final p = strich.value;
    if (p.isEmpty) return;
    final (farbe, staerke, deckkraft) = stift;
    canvas.drawPath(
      Freihand.pfad([for (final q in p) kamera.weltZuBild(q)]),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round
        ..strokeWidth = staerke * kamera.zoom
        ..color = farbe.withValues(alpha: farbe.a * deckkraft),
    );
  }

  @override
  bool shouldRepaint(_StiftMaler alt) => alt.stift != stift;
}

/// Gestrichelter Rahmen bzw. Linie beim Aufziehen (STIL.md, 9).
class _VorschauMaler extends CustomPainter {
  _VorschauMaler({
    required this.vorschau,
    required this.kamera,
    required this.werkzeug,
    required this.farbe,
  }) : super(repaint: Listenable.merge([vorschau, kamera]));

  final ValueNotifier<(Offset, Offset)?> vorschau;
  final Kamera kamera;
  final Werkzeug werkzeug;
  final Color farbe;

  @override
  void paint(Canvas canvas, Size size) {
    final v = vorschau.value;
    if (v == null) return;
    final a = kamera.weltZuBild(v.$1);
    final b = kamera.weltZuBild(v.$2);
    final p = Paint()
      ..color = farbe
      ..strokeWidth = 1
      ..style = PaintingStyle.stroke;
    if (werkzeug.zeichnetLinie) {
      _gestrichelt(canvas, a, b, p);
      return;
    }
    final r = Rect.fromPoints(a, b);
    _gestrichelt(canvas, r.topLeft, r.topRight, p);
    _gestrichelt(canvas, r.topRight, r.bottomRight, p);
    _gestrichelt(canvas, r.bottomRight, r.bottomLeft, p);
    _gestrichelt(canvas, r.bottomLeft, r.topLeft, p);
  }

  static void _gestrichelt(Canvas c, Offset a, Offset b, Paint p) {
    const strich = 4.0;
    final d = b - a;
    final laenge = d.distance;
    if (laenge == 0) return;
    final richtung = d / laenge;
    for (var t = 0.0; t < laenge; t += strich * 2) {
      c.drawLine(
        a + richtung * t,
        a + richtung * math.min(t + strich, laenge),
        p,
      );
    }
  }

  @override
  bool shouldRepaint(_VorschauMaler alt) =>
      alt.werkzeug != werkzeug || alt.farbe != farbe;
}
