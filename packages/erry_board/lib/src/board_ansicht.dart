import 'dart:math' as math;

import 'package:erry_ui/erry_ui.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import 'kamera.dart';
import 'maler.dart';
import 'szene.dart';

/// Das Board als eine Fläche (PHASE-2.md, Schritt 2): zeichnet die [szene]
/// durch die [kamera] und verarbeitet Verschieben und Zoomen von Trackpad,
/// Maus, Touch und Tastatur.
class BoardAnsicht extends StatefulWidget {
  const BoardAnsicht({
    required this.szene,
    required this.kamera,
    this.raster = true,
    this.autofokus = true,
    super.key,
  });

  final Szene szene;
  final Kamera kamera;
  final bool raster;
  final bool autofokus;

  @override
  State<BoardAnsicht> createState() => BoardAnsichtState();
}

class BoardAnsichtState extends State<BoardAnsicht>
    with SingleTickerProviderStateMixin {
  final _texte = TextSpeicher();
  late final _animation = AnimationController(
    vsync: this,
    duration: ErryMotion.zoomTastatur,
  );
  Size _groesse = Size.zero;
  double _letzteSkalierung = 1;
  Offset? _ziehen;

  Kamera get _k => widget.kamera;

  @override
  void dispose() {
    _animation.dispose();
    super.dispose();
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
    _animation.stop();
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

  void _panZoom(PointerPanZoomUpdateEvent e) {
    _animation.stop();
    final f = e.scale / _letzteSkalierung;
    _letzteSkalierung = e.scale;
    if ((f - 1).abs() > 0.0001) _k.zoomUm(e.localPosition, f);
    _k.schieben(e.panDelta);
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
      },
      child: Focus(
        autofocus: widget.autofokus,
        child: LayoutBuilder(
          builder: (context, g) {
            _groesse = g.biggest;
            return Listener(
              onPointerSignal: _signal,
              onPointerPanZoomStart: (_) {
                _animation.stop();
                _letzteSkalierung = 1;
              },
              onPointerPanZoomUpdate: _panZoom,
              onPointerDown: (e) {
                // Ziehen mit Leertaste oder mittlerer Maustaste.
                final mitte = e.buttons & kMiddleMouseButton != 0;
                if (e.kind == PointerDeviceKind.mouse &&
                    (mitte || _leertaste)) {
                  _ziehen = e.localPosition;
                }
              },
              onPointerMove: (e) {
                final z = _ziehen;
                if (z == null) return;
                _k.schieben(e.localPosition - z);
                _ziehen = e.localPosition;
              },
              onPointerUp: (_) => _ziehen = null,
              onPointerCancel: (_) => _ziehen = null,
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
                          ..onStart = (_) {
                            _animation.stop();
                            _letzteSkalierung = 1;
                          }
                          ..onUpdate = (d) {
                            final f = d.scale / _letzteSkalierung;
                            _letzteSkalierung = d.scale;
                            if ((f - 1).abs() > 0.0001) {
                              _k.zoomUm(d.localFocalPoint, f);
                            }
                            _k.schieben(d.focalPointDelta);
                          },
                      ),
                },
                child: RepaintBoundary(
                  child: CustomPaint(
                    size: Size.infinite,
                    painter: BoardMaler(
                      szene: widget.szene,
                      kamera: _k,
                      farben: c,
                      texte: _texte,
                      raster: widget.raster,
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
