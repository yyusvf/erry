import 'dart:io' show Platform;
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:desktop_drop/desktop_drop.dart';
import 'package:erry_ui/erry_ui.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:lucide_icons_flutter/lucide_icons_300.dart';
import 'package:pdfrx/pdfrx.dart';

import 'bausteine.dart';
import 'model.dart';

/// Board des Prototyps. Bewusst mit einfachen Widgets gebaut – die schnelle
/// Zeichenschicht für viele Elemente ist Thema von Schritt 4.
class BoardAnsicht extends StatefulWidget {
  const BoardAnsicht({required this.seite, super.key});

  final Seite seite;

  @override
  State<BoardAnsicht> createState() => BoardAnsichtState();
}

enum _Modus { nichts, verschieben, skalieren, schwenken }

class BoardAnsichtState extends State<BoardAnsicht> {
  String? _auswahl;
  _Modus _modus = _Modus.nichts;
  Alignment _griff = Alignment.bottomRight;
  Offset _start = Offset.zero;
  Rect _startRect = Rect.zero;
  double _letzteSkalierung = 1;
  Offset? _kontextmenue;
  bool _ziehtDatei = false;
  Size _groesse = Size.zero;

  Seite get s => widget.seite;

  BoardElement? get ausgewaehlt =>
      s.elemente.where((e) => e.id == _auswahl).firstOrNull;

  // ---------- Koordinaten ----------

  Offset zuWelt(Offset bildschirm) => (bildschirm - s.pan) / s.zoom;
  Offset zuBildschirm(Offset welt) => welt * s.zoom + s.pan;

  void _zoomUm(Offset punkt, double faktor) {
    final neu = (s.zoom * faktor).clamp(0.1, 8.0);
    final welt = zuWelt(punkt);
    s.zoom = neu;
    s.pan = punkt - welt * neu;
  }

  // ---------- Befehle (auch aus Menüs und Tastenkürzeln) ----------

  void zoomRein() => setState(() => _zoomUm(_mitte, 1.25));
  void zoomRaus() => setState(() => _zoomUm(_mitte, 0.8));
  void zoomZuruecksetzen() => setState(() {
    final welt = zuWelt(_mitte);
    s.zoom = 1;
    s.pan = _mitte - welt;
  });

  Offset get _mitte => Offset(_groesse.width / 2, _groesse.height / 2);

  void loeschen() {
    if (_auswahl == null) return;
    setState(() {
      s.elemente.removeWhere((e) => e.id == _auswahl);
      _auswahl = null;
      _kontextmenue = null;
    });
  }

  void duplizieren() {
    final e = ausgewaehlt;
    if (e == null) return;
    final z = Zustand.of(context);
    setState(() {
      final k = e.kopie(z.neueId());
      s.elemente.add(k);
      _auswahl = k.id;
      _kontextmenue = null;
    });
  }

  void nachVorne() {
    final e = ausgewaehlt;
    if (e == null) return;
    setState(() {
      s.elemente
        ..remove(e)
        ..add(e);
      _kontextmenue = null;
    });
  }

  void auswahlAufheben() => setState(() {
    _auswahl = null;
    _kontextmenue = null;
  });

  void neuesElement(ElementArt art) {
    final z = Zustand.of(context);
    final mitte = zuWelt(_mitte);
    final e = BoardElement(
      id: z.neueId(),
      art: art,
      rect: Rect.fromCenter(
        center: mitte,
        width: art == ElementArt.notiz ? 180 : 260,
        height: art == ElementArt.notiz ? 110 : 50,
      ),
      text: art == ElementArt.notiz ? 'Neue Notiz' : 'Neuer Text',
    );
    setState(() {
      s.elemente.add(e);
      _auswahl = e.id;
    });
    Zustand.of(context).geaendert();
  }

  /// Fügt ein Bild oder PDF ein (aus Drag & Drop oder Zwischenablage).
  Future<void> dateiEinfuegen(
    Uint8List bytes,
    String name,
    Offset? bildschirmPunkt,
  ) async {
    final z = Zustand.of(context);
    final ort = zuWelt(bildschirmPunkt ?? _mitte);
    final istPdf =
        name.toLowerCase().endsWith('.pdf') ||
        (bytes.length > 4 &&
            bytes[0] == 0x25 &&
            bytes[1] == 0x50 &&
            bytes[2] == 0x44 &&
            bytes[3] == 0x46);
    try {
      BoardElement e;
      if (istPdf) {
        await pdfrxFlutterInitialize();
        final doc = await PdfDocument.openData(bytes, sourceName: name);
        final seite = doc.pages.first;
        const breite = 420.0;
        final hoehe = breite * seite.height / seite.width;
        final bild = await seite.renderForDisplay(
          fullWidth: breite * 3,
          fullHeight: hoehe * 3,
          backgroundColor: 0xFFFFFFFF,
        );
        e = BoardElement(
          id: z.neueId(),
          art: ElementArt.pdf,
          rect: Rect.fromLTWH(ort.dx, ort.dy, breite, hoehe),
          bild: bild,
          untertitel: '$name · Seite 1 von ${doc.pages.length}',
        );
        await doc.dispose();
      } else {
        final codec = await ui.instantiateImageCodec(bytes);
        final frame = await codec.getNextFrame();
        final bild = frame.image;
        final breite = math.min(480.0, bild.width.toDouble());
        final hoehe = breite * bild.height / bild.width;
        e = BoardElement(
          id: z.neueId(),
          art: ElementArt.bild,
          rect: Rect.fromLTWH(ort.dx, ort.dy, breite, hoehe),
          bild: bild,
          untertitel: name,
        );
      }
      if (!mounted) return;
      setState(() {
        s.elemente.add(e);
        _auswahl = e.id;
      });
      z.geaendert();
    } catch (_) {
      // Unbekanntes Format – im Prototyp still ignorieren.
    }
  }

  // ---------- Eingaben ----------

  bool get _modifier {
    final k = HardwareKeyboard.instance;
    return k.isMetaPressed || k.isControlPressed;
  }

  void _signal(PointerSignalEvent e) {
    if (e is PointerScrollEvent) {
      setState(() {
        if (_modifier) {
          _zoomUm(e.localPosition, math.exp(-e.scrollDelta.dy / 300));
        } else {
          s.pan -= e.scrollDelta;
        }
      });
    } else if (e is PointerScaleEvent) {
      setState(() => _zoomUm(e.localPosition, e.scale));
    }
  }

  void _panZoomStart(PointerPanZoomStartEvent e) => _letzteSkalierung = 1;

  void _panZoomUpdate(PointerPanZoomUpdateEvent e) {
    setState(() {
      final faktor = e.scale / _letzteSkalierung;
      _letzteSkalierung = e.scale;
      if ((faktor - 1).abs() > 0.0001) {
        _zoomUm(e.localPosition, faktor);
      }
      s.pan += e.panDelta;
    });
  }

  BoardElement? _treffer(Offset bildschirm) {
    final w = zuWelt(bildschirm);
    for (final e in s.elemente.reversed) {
      if (e.rect.contains(w)) return e;
    }
    return null;
  }

  Alignment? _griffBei(Offset bildschirm) {
    final e = ausgewaehlt;
    if (e == null) return null;
    final r = Rect.fromPoints(
      zuBildschirm(e.rect.topLeft),
      zuBildschirm(e.rect.bottomRight),
    );
    for (final a in [
      Alignment.topLeft,
      Alignment.topRight,
      Alignment.bottomLeft,
      Alignment.bottomRight,
    ]) {
      final p = a.withinRect(r);
      if ((p - bildschirm).distance < 9) return a;
    }
    return null;
  }

  void _runter(PointerDownEvent e) {
    if (e.kind == PointerDeviceKind.mouse &&
        e.buttons == kSecondaryMouseButton) {
      final t = _treffer(e.localPosition);
      setState(() {
        _auswahl = t?.id;
        _kontextmenue = t == null ? null : e.localPosition;
      });
      return;
    }
    if (e.buttons == kMiddleMouseButton) {
      _modus = _Modus.schwenken;
      _start = e.localPosition;
      return;
    }
    _kontextmenue = null;
    final griff = _griffBei(e.localPosition);
    if (griff != null) {
      _modus = _Modus.skalieren;
      _griff = griff;
      _start = e.localPosition;
      _startRect = ausgewaehlt!.rect;
      return;
    }
    final t = _treffer(e.localPosition);
    setState(() => _auswahl = t?.id);
    if (t != null) {
      _modus = _Modus.verschieben;
      _start = e.localPosition;
      _startRect = t.rect;
    } else {
      _modus = _Modus.schwenken;
      _start = e.localPosition;
    }
  }

  void _bewegen(PointerMoveEvent e) {
    final d = (e.localPosition - _start) / s.zoom;
    setState(() {
      switch (_modus) {
        case _Modus.verschieben:
          ausgewaehlt?.rect = _startRect.shift(d);
        case _Modus.skalieren:
          final el = ausgewaehlt;
          if (el == null) return;
          final festerPunkt = Alignment(
            -_griff.x,
            -_griff.y,
          ).withinRect(_startRect);
          final gezogen = _griff.withinRect(_startRect) + d;
          var r = Rect.fromPoints(festerPunkt, gezogen);
          if (el.art == ElementArt.bild || el.art == ElementArt.pdf) {
            // Seitenverhältnis behalten.
            final v = _startRect.width / _startRect.height;
            final b = math.max(r.width, r.height * v);
            r = Rect.fromPoints(
              festerPunkt,
              festerPunkt +
                  Offset(
                    b * (gezogen.dx >= festerPunkt.dx ? 1 : -1),
                    b / v * (gezogen.dy >= festerPunkt.dy ? 1 : -1),
                  ),
            );
          }
          if (r.width > 20 && r.height > 20) el.rect = r;
        case _Modus.schwenken:
          s.pan += e.localPosition - _start;
          _start = e.localPosition;
        case _Modus.nichts:
          break;
      }
    });
  }

  void _hoch(PointerUpEvent e) {
    if (_modus != _Modus.nichts && _modus != _Modus.schwenken) {
      Zustand.of(context).geaendert();
    }
    _modus = _Modus.nichts;
  }

  @override
  Widget build(BuildContext context) {
    final c = ErryTheme.of(context);
    return LayoutBuilder(
      builder: (context, constraints) {
        _groesse = constraints.biggest;
        final flaeche = _flaeche(c);
        // In der Testumgebung gibt es kein natives Drag & Drop.
        if (Platform.environment.containsKey('FLUTTER_TEST')) return flaeche;
        return DropTarget(
          acceptedKinds: const {DropItemKind.file},
          onEnter: (_) => setState(() => _ziehtDatei = true),
          onLeave: () => setState(() => _ziehtDatei = false),
          onDrop: (details) async {
            setState(() => _ziehtDatei = false);
            var versatz = Offset.zero;
            for (final item in details.items.whereType<DropFileItem>()) {
              final bytes = await item.file.readAsBytes();
              await dateiEinfuegen(
                bytes,
                item.name,
                details.localPosition + versatz,
              );
              versatz += const Offset(30, 30);
            }
          },
          child: flaeche,
        );
      },
    );
  }

  Widget _flaeche(ErryColors c) {
    return Listener(
      onPointerSignal: _signal,
      onPointerPanZoomStart: _panZoomStart,
      onPointerPanZoomUpdate: _panZoomUpdate,
      onPointerDown: _runter,
      onPointerMove: _bewegen,
      onPointerUp: _hoch,
      child: MouseRegion(
        cursor: _modus == _Modus.schwenken
            ? SystemMouseCursors.grabbing
            : SystemMouseCursors.basic,
        child: ClipRect(
          child: Stack(
            children: [
              Positioned.fill(
                child: CustomPaint(
                  painter: _Raster(c.flaeche, c.raster, s.pan, s.zoom),
                ),
              ),
              Positioned.fill(
                child: IgnorePointer(
                  child: Transform(
                    transform: Matrix4.identity()
                      ..translateByDouble(s.pan.dx, s.pan.dy, 0, 1)
                      ..scaleByDouble(s.zoom, s.zoom, 1, 1),
                    child: Stack(
                      clipBehavior: Clip.none,
                      children: [
                        for (final e in s.elemente)
                          Positioned.fromRect(
                            rect: e.rect,
                            child: _ElementBild(e),
                          ),
                      ],
                    ),
                  ),
                ),
              ),
              if (ausgewaehlt != null)
                Positioned.fill(
                  child: IgnorePointer(
                    child: CustomPaint(
                      painter: _AuswahlMaler(
                        Rect.fromPoints(
                          zuBildschirm(ausgewaehlt!.rect.topLeft),
                          zuBildschirm(ausgewaehlt!.rect.bottomRight),
                        ),
                        c.auswahl,
                        c.halo,
                      ),
                    ),
                  ),
                ),
              if (_ziehtDatei)
                Positioned.fill(
                  child: IgnorePointer(
                    child: Container(
                      margin: const EdgeInsets.all(ErrySpace.x2),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(ErryRadius.l),
                        border: Border.all(color: c.auswahl, width: 1.5),
                        color: c.hover,
                      ),
                    ),
                  ),
                ),
              Positioned(
                left: ErrySpace.x3,
                bottom: ErrySpace.x4,
                child: ErryGlass(
                  radius: ErryRadius.m,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 5,
                    ),
                    child: Text(
                      '${(s.zoom * 100).round()} %',
                      style: ErryText.klein.copyWith(color: c.text2),
                    ),
                  ),
                ),
              ),
              Positioned(
                left: 0,
                right: 0,
                bottom: ErrySpace.x4,
                child: Center(child: _Werkzeuge(this)),
              ),
              if (_kontextmenue != null)
                Positioned(
                  left: _kontextmenue!.dx,
                  top: _kontextmenue!.dy,
                  child: _Kontextmenue(this),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ElementBild extends StatelessWidget {
  const _ElementBild(this.e);

  final BoardElement e;

  @override
  Widget build(BuildContext context) {
    switch (e.art) {
      case ElementArt.bild:
      case ElementArt.pdf:
        if (e.bild != null) {
          return DecoratedBox(
            decoration: BoxDecoration(
              color: const Color(0xFFFFFFFF),
              border: e.art == ElementArt.pdf
                  ? Border.all(color: const Color(0x24000000), width: 0.5)
                  : null,
            ),
            child: RawImage(
              image: e.bild,
              fit: BoxFit.fill,
              filterQuality: FilterQuality.medium,
            ),
          );
        }
        return DecoratedBox(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(3),
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: e.farben ?? const [Color(0xFFCCCCCC), Color(0xFF999999)],
            ),
          ),
        );
      case ElementArt.text:
        final c = ErryTheme.of(context);
        final zeilen = (e.text ?? '').split('\n');
        return Text.rich(
          TextSpan(
            children: [
              TextSpan(
                text: zeilen.first,
                style: ErryText.zwischenueberschrift.copyWith(color: c.text1),
              ),
              if (zeilen.length > 1)
                TextSpan(
                  text: '\n${zeilen.skip(1).join('\n')}',
                  style: ErryText.fliesstext.copyWith(color: c.text2),
                ),
            ],
          ),
        );
      case ElementArt.notiz:
        return Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: const Color(0xFFF7E7C6),
            borderRadius: BorderRadius.circular(2),
            boxShadow: const [
              BoxShadow(
                color: Color(0x14000000),
                offset: Offset(0, 2),
                blurRadius: 6,
              ),
            ],
          ),
          child: Text(
            e.text ?? '',
            style: ErryText.fliesstext.copyWith(color: const Color(0xFF5B3F12)),
          ),
        );
    }
  }
}

class _Werkzeuge extends StatelessWidget {
  const _Werkzeuge(this.board);

  final BoardAnsichtState board;

  @override
  Widget build(BuildContext context) {
    return ErryGlass(
      child: Padding(
        padding: const EdgeInsets.all(5),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Knopf(
              icon: LucideIcons300.mousePointer2,
              aktiv: true,
              radius: ErryRadius.m,
              hoehe: 30,
              breite: 32,
              tooltip: 'Auswahl',
              onTap: () {},
            ),
            Knopf(
              icon: LucideIcons300.type,
              radius: ErryRadius.m,
              hoehe: 30,
              breite: 32,
              tooltip: 'Text',
              onTap: () => board.neuesElement(ElementArt.text),
            ),
            Knopf(
              icon: LucideIcons300.stickyNote,
              radius: ErryRadius.m,
              hoehe: 30,
              breite: 32,
              tooltip: 'Notiz',
              onTap: () => board.neuesElement(ElementArt.notiz),
            ),
            Knopf(
              icon: LucideIcons300.shapes,
              radius: ErryRadius.m,
              hoehe: 30,
              breite: 32,
              tooltip: 'Form',
              onTap: () {},
            ),
            Knopf(
              icon: LucideIcons300.image,
              radius: ErryRadius.m,
              hoehe: 30,
              breite: 32,
              tooltip: 'Bild – ziehen oder einfügen',
              onTap: () {},
            ),
            Knopf(
              icon: LucideIcons300.pencil,
              radius: ErryRadius.m,
              hoehe: 30,
              breite: 32,
              tooltip: 'Stift',
              onTap: () {},
            ),
          ],
        ),
      ),
    );
  }
}

class _Kontextmenue extends StatelessWidget {
  const _Kontextmenue(this.board);

  final BoardAnsichtState board;

  @override
  Widget build(BuildContext context) {
    Widget eintrag(IconData icon, String text, String kuerzel, VoidCallback f) {
      final c = ErryTheme.of(context);
      return SizedBox(
        width: 210,
        child: Knopf(
          onTap: f,
          radius: ErryRadius.m,
          hoehe: 30,
          icon: icon,
          label: '$text${' ' * 4}$kuerzel'.trimRight(),
          farbe: c.text1,
        ),
      );
    }

    final mod = Platform.isMacOS ? '⌘' : 'Strg+';
    return Aufgleiten(
      child: ErryGlass(
        child: Padding(
          padding: const EdgeInsets.all(5),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              eintrag(
                LucideIcons300.bringToFront,
                'Nach vorne',
                '',
                board.nachVorne,
              ),
              eintrag(
                LucideIcons300.copy,
                'Duplizieren',
                '${mod}D',
                board.duplizieren,
              ),
              eintrag(LucideIcons300.trash2, 'Löschen', '⌫', board.loeschen),
            ],
          ),
        ),
      ),
    );
  }
}

class _Raster extends CustomPainter {
  _Raster(this.flaeche, this.punkt, this.pan, this.zoom);

  final Color flaeche;
  final Color punkt;
  final Offset pan;
  final double zoom;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawRect(Offset.zero & size, Paint()..color = flaeche);
    // Raster beim Herauszoomen ausdünnen, damit es nicht flimmert.
    var abstand = 22 * zoom;
    while (abstand < 14) {
      abstand *= 2;
    }
    final p = Paint()..color = punkt;
    final ox = pan.dx % abstand;
    final oy = pan.dy % abstand;
    final r = zoom < 0.5 ? 0.8 : 1.0;
    for (var x = ox; x < size.width; x += abstand) {
      for (var y = oy; y < size.height; y += abstand) {
        canvas.drawCircle(Offset(x, y), r, p);
      }
    }
  }

  @override
  bool shouldRepaint(_Raster old) =>
      old.pan != pan ||
      old.zoom != zoom ||
      old.flaeche != flaeche ||
      old.punkt != punkt;
}

/// Auswahl nach STIL.md, 9: Rahmen 1,25 mit Halo 2, Griffe 8 × 8.
class _AuswahlMaler extends CustomPainter {
  _AuswahlMaler(this.r, this.auswahl, this.halo);

  final Rect r;
  final Color auswahl;
  final Color halo;

  @override
  void paint(Canvas canvas, Size size) {
    final rr = RRect.fromRectAndRadius(r.inflate(1), const Radius.circular(2));
    canvas.drawRRect(
      rr,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.25 + 4
        ..color = halo,
    );
    canvas.drawRRect(
      rr,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.25
        ..color = auswahl,
    );
    for (final a in [
      Alignment.topLeft,
      Alignment.topRight,
      Alignment.bottomLeft,
      Alignment.bottomRight,
    ]) {
      final m = a.withinRect(r.inflate(1));
      final g = RRect.fromRectAndRadius(
        Rect.fromCenter(center: m, width: 8, height: 8),
        const Radius.circular(2),
      );
      canvas.drawRRect(g.inflate(1.5), Paint()..color = halo);
      canvas.drawRRect(g, Paint()..color = const Color(0xFFFFFFFF));
      canvas.drawRRect(
        g,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.25
          ..color = auswahl,
      );
    }
  }

  @override
  bool shouldRepaint(_AuswahlMaler old) =>
      old.r != r || old.auswahl != auswahl || old.halo != halo;
}
