import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:erry_ui/erry_ui.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import 'bildcache.dart';
import 'szene.dart';

/// Kamera: Verschiebung und Zoom.
class Kamera extends ChangeNotifier {
  Offset pan = const Offset(40, 40);
  double zoom = 0.3;

  void setzen(Offset p, double z) {
    pan = p;
    zoom = z;
    notifyListeners();
  }

  void zoomUm(Offset punkt, double faktor) {
    final neu = (zoom * faktor).clamp(0.02, 8.0);
    final welt = (punkt - pan) / zoom;
    zoom = neu;
    pan = punkt - welt * neu;
    notifyListeners();
  }

  void schieben(Offset d) {
    pan += d;
    notifyListeners();
  }
}

/// Das Board als eine einzige Zeichenschicht – kein Widget pro BoardElement.
class StressBoard extends StatefulWidget {
  const StressBoard({
    required this.szene,
    required this.cache,
    required this.kamera,
    super.key,
  });

  final Szene szene;
  final BildCache cache;
  final Kamera kamera;

  @override
  State<StressBoard> createState() => _StressBoardState();
}

class _StressBoardState extends State<StressBoard> {
  double _letzteSkalierung = 1;
  Offset? _letzterPunkt;

  bool get _modifier {
    final k = HardwareKeyboard.instance;
    return k.isMetaPressed || k.isControlPressed;
  }

  @override
  Widget build(BuildContext context) {
    final c = ErryTheme.of(context);
    final k = widget.kamera;
    return Listener(
      onPointerSignal: (e) {
        if (e is PointerScrollEvent) {
          _modifier
              ? k.zoomUm(e.localPosition, math.exp(-e.scrollDelta.dy / 300))
              : k.schieben(-e.scrollDelta);
        } else if (e is PointerScaleEvent) {
          k.zoomUm(e.localPosition, e.scale);
        }
      },
      onPointerPanZoomStart: (_) => _letzteSkalierung = 1,
      onPointerPanZoomUpdate: (e) {
        final f = e.scale / _letzteSkalierung;
        _letzteSkalierung = e.scale;
        if ((f - 1).abs() > 0.0001) k.zoomUm(e.localPosition, f);
        k.schieben(e.panDelta);
      },
      onPointerDown: (e) => _letzterPunkt = e.localPosition,
      onPointerMove: (e) {
        final l = _letzterPunkt;
        if (l != null) k.schieben(e.localPosition - l);
        _letzterPunkt = e.localPosition;
      },
      onPointerUp: (_) => _letzterPunkt = null,
      child: RepaintBoundary(
        child: CustomPaint(
          size: Size.infinite,
          painter: BoardMaler(
            szene: widget.szene,
            cache: widget.cache,
            kamera: k,
            farben: c,
            dpr: MediaQuery.devicePixelRatioOf(context),
          ),
        ),
      ),
    );
  }
}

class BoardMaler extends CustomPainter {
  BoardMaler({
    required this.szene,
    required this.cache,
    required this.kamera,
    required this.farben,
    required this.dpr,
  }) : super(repaint: Listenable.merge([kamera, cache]));

  final Szene szene;
  final BildCache cache;
  final Kamera kamera;
  final ErryColors farben;
  final double dpr;

  static const _fotoStufen = [256, 1024, 2048, 0];
  static const _pdfStufen = [512, 1536, 4096];

  /// Für die Messung: wie viele Elemente zuletzt gezeichnet wurden.
  static int zuletztSichtbar = 0;

  @override
  void paint(Canvas canvas, Size size) {
    cache.neuesBild();
    canvas.drawRect(Offset.zero & size, Paint()..color = farben.flaeche);
    final z = kamera.zoom;
    final sicht = Rect.fromLTWH(
      -kamera.pan.dx / z,
      -kamera.pan.dy / z,
      size.width / z,
      size.height / z,
    );
    final sichtbar = szene.index.suchen(sicht);
    zuletztSichtbar = sichtbar.length;

    canvas
      ..save()
      ..translate(kamera.pan.dx, kamera.pan.dy)
      ..scale(z);
    final bildFarbe = Paint()..filterQuality = FilterQuality.medium;
    final platzhalter = Paint()..color = farben.text3.withValues(alpha: 0.25);
    for (final e in sichtbar) {
      final pixelBreite = e.rect.width * z * dpr;
      switch (e.art) {
        case Art.foto:
          final stufe = _fotoStufen.firstWhere(
            (s) => s == 0 || s >= pixelBreite,
          );
          final bild = cache.holen('foto:${e.index}:$stufe', [
            for (final s in _fotoStufen.reversed)
              if (s != stufe) 'foto:${e.index}:$s',
          ]);
          _bild(canvas, e.rect, bild, bildFarbe, platzhalter);
        case Art.pdf:
          final stufe = _pdfStufen.firstWhere(
            (s) => s >= pixelBreite,
            orElse: () => _pdfStufen.last,
          );
          final bild = cache.holen('pdf:${e.index}:$stufe', [
            for (final s in _pdfStufen.reversed)
              if (s != stufe) 'pdf:${e.index}:$s',
          ]);
          canvas.drawRect(e.rect, Paint()..color = const Color(0xFFFFFFFF));
          _bild(canvas, e.rect, bild, bildFarbe, platzhalter);
        case Art.notiz:
          canvas.drawRect(e.rect, Paint()..color = const Color(0xFFF7E7C6));
          _text(canvas, e, pixelBreite, const Color(0xFF5B3F12));
        case Art.text:
          _text(canvas, e, pixelBreite, farben.text1);
        case Art.form:
          canvas.drawRRect(
            RRect.fromRectAndRadius(e.rect, const Radius.circular(8)),
            Paint()
              ..style = PaintingStyle.stroke
              ..strokeWidth = 2 / z
              ..color = farben.text2,
          );
      }
    }
    canvas.restore();
  }

  void _bild(
    Canvas canvas,
    Rect ziel,
    ui.Image? bild,
    Paint farbe,
    Paint platzhalter,
  ) {
    if (bild == null) {
      canvas.drawRect(ziel, platzhalter);
      return;
    }
    canvas.drawImageRect(
      bild,
      Rect.fromLTWH(0, 0, bild.width.toDouble(), bild.height.toDouble()),
      ziel,
      farbe,
    );
  }

  /// Text nur setzen, wenn er groß genug zum Lesen ist (Detailstufe für Text).
  void _text(Canvas canvas, BoardElement e, double pixelBreite, Color farbe) {
    if (pixelBreite < 60 || e.text == null) {
      canvas.drawRect(
        Rect.fromLTWH(e.rect.left + 8, e.rect.top + 10, e.rect.width * 0.7, 8),
        Paint()..color = farbe.withValues(alpha: 0.3),
      );
      return;
    }
    final absatz = e.absatz ??=
        (ui.ParagraphBuilder(
                ui.ParagraphStyle(
                  fontFamily: 'packages/erry_ui/Inter',
                  fontSize: 15,
                ),
              )
              ..pushStyle(ui.TextStyle(color: farbe))
              ..addText(e.text!))
            .build()
          ..layout(ui.ParagraphConstraints(width: e.rect.width - 16));
    canvas.drawParagraph(absatz, e.rect.topLeft + const Offset(8, 8));
  }

  @override
  bool shouldRepaint(BoardMaler old) =>
      old.farben != farben || old.dpr != dpr || old.szene != szene;
}
