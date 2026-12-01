import 'dart:ui' as ui;

import 'package:flutter/widgets.dart';

import 'theme.dart';
import 'tokens.dart';

/// Breite einer Haarlinie: genau ein Bildschirmpixel (docs/STIL.md, 4).
double hairline(BuildContext context) =>
    1 / MediaQuery.devicePixelRatioOf(context);

/// Eine Haarlinie, waagrecht oder senkrecht.
class ErryHairline extends StatelessWidget {
  const ErryHairline({this.vertical = false, super.key});

  final bool vertical;

  @override
  Widget build(BuildContext context) {
    final w = hairline(context);
    return SizedBox(
      width: vertical ? w : double.infinity,
      height: vertical ? double.infinity : w,
      child: ColoredBox(color: ErryTheme.of(context).linie),
    );
  }
}

/// Aktiv-Karte: was ausgewählt ist, wird zur kleinen weißen Karte.
class ErryActiveCard extends StatelessWidget {
  const ErryActiveCard({
    required this.child,
    this.radius = ErryRadius.s,
    this.active = true,
    super.key,
  });

  final Widget child;
  final double radius;
  final bool active;

  @override
  Widget build(BuildContext context) {
    final c = ErryTheme.of(context);
    return AnimatedContainer(
      duration: ErryMotion.hover,
      curve: ErryMotion.ausklingend,
      decoration: BoxDecoration(
        color: active ? c.karte : const Color(0x00000000),
        borderRadius: BorderRadius.circular(radius),
        border: Border.all(
          color: active ? const Color(0x0F000000) : const Color(0x00000000),
          width: 0.5,
        ),
        boxShadow: active ? ErryShadow.aktivKarte : const [],
      ),
      child: child,
    );
  }
}

/// Stärke des Glases (docs/STIL.md, Abschnitt 4).
enum GlassStrength {
  /// Werkzeugpalette, Panels, Menüs, Tooltips.
  normal,

  /// Dialoge, Schnellsuche.
  stark,
}

/// Glas: Blur, weicher Schatten, Glow-Rand, Außenkante.
///
/// Der Blur ist auf die eigene Form begrenzt. Der Schatten wird nur
/// außerhalb der Form gemalt, damit das Glas nicht abdunkelt.
/// Mit [opaque] (bei Last oder „Transparenz reduzieren“) entfällt der Blur.
class ErryGlass extends StatelessWidget {
  const ErryGlass({
    required this.child,
    this.strength = GlassStrength.normal,
    this.radius = ErryRadius.l,
    this.opaque = false,
    super.key,
  });

  final Widget child;
  final GlassStrength strength;
  final double radius;
  final bool opaque;

  @override
  Widget build(BuildContext context) {
    final c = ErryTheme.of(context);
    final stark = strength == GlassStrength.stark;
    final deckend = opaque || ErryAccess.reduceTransparency(context);
    final rr = BorderRadius.circular(radius);
    final sigma = stark
        ? ErryGlassRecipe.blurSigmaStark
        : ErryGlassRecipe.blurSigma;

    Widget surface = DecoratedBox(
      decoration: BoxDecoration(
        color: deckend ? c.glasDeckend : (stark ? c.glasStark : c.glas),
        borderRadius: rr,
      ),
      child: child,
    );
    if (!deckend) {
      surface = BackdropFilter(
        filter: ui.ImageFilter.compose(
          outer: ui.ColorFilter.matrix(_saturation(ErryGlassRecipe.saettigung)),
          inner: ui.ImageFilter.blur(sigmaX: sigma, sigmaY: sigma),
        ),
        child: surface,
      );
    }

    return CustomPaint(
      painter: _OuterShadowPainter(
        radius: radius,
        shadows: stark ? ErryShadow.overlay : ErryShadow.schwebend,
      ),
      foregroundPainter: _GlassEdgePainter(
        radius: radius,
        glow: c.glowRand,
        edge: const Color(0x14000000),
        hairline: hairline(context),
      ),
      child: ClipRRect(borderRadius: rr, child: surface),
    );
  }

  static List<double> _saturation(double s) {
    const r = 0.2126, g = 0.7152, b = 0.0722;
    final i = 1 - s;
    return [
      r * i + s, g * i, b * i, 0, 0, //
      r * i, g * i + s, b * i, 0, 0, //
      r * i, g * i, b * i + s, 0, 0, //
      0, 0, 0, 1, 0,
    ];
  }
}

class _OuterShadowPainter extends CustomPainter {
  _OuterShadowPainter({required this.radius, required this.shadows});

  final double radius;
  final List<BoxShadow> shadows;

  @override
  void paint(Canvas canvas, Size size) {
    final rrect = RRect.fromRectAndRadius(
      Offset.zero & size,
      Radius.circular(radius),
    );
    canvas.save();
    // Nur außerhalb der Form malen.
    canvas.clipPath(
      Path()
        ..fillType = PathFillType.evenOdd
        ..addRect((Offset.zero & size).inflate(200))
        ..addRRect(rrect),
    );
    for (final s in shadows) {
      canvas.drawRRect(rrect.shift(s.offset), s.toPaint());
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(_OuterShadowPainter old) =>
      old.radius != radius || old.shadows != shadows;
}

class _GlassEdgePainter extends CustomPainter {
  _GlassEdgePainter({
    required this.radius,
    required this.glow,
    required this.edge,
    required this.hairline,
  });

  final double radius;
  final Color glow;
  final Color edge;
  final double hairline;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final rrect = RRect.fromRectAndRadius(rect, Radius.circular(radius));

    // Glow-Rand: innen umlaufend 0,5 mit 60 %, oben eine hellere Lichtkante.
    final inner = rrect.deflate(0.75);
    canvas.drawRRect(
      inner,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 0.5
        ..color = glow.withValues(alpha: glow.a * 0.6),
    );
    canvas.save();
    canvas.clipRect(Rect.fromLTWH(0, 0, size.width, radius));
    canvas.drawRRect(
      rrect.deflate(0.5),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1
        ..shader = ui.Gradient.linear(Offset.zero, Offset(0, radius), [
          glow,
          glow.withValues(alpha: 0),
        ]),
    );
    canvas.restore();

    // Außenkante: ein Bildschirmpixel.
    canvas.drawRRect(
      rrect.inflate(hairline / 2),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = hairline
        ..color = edge,
    );
  }

  @override
  bool shouldRepaint(_GlassEdgePainter old) =>
      old.glow != glow || old.radius != radius || old.hairline != hairline;
}

/// Schleier hinter Dialogen: abgedunkelt und unscharf (STIL.md, 4).
class ErrySchleier extends StatelessWidget {
  const ErrySchleier({required this.farbe, super.key});

  final Color farbe;

  @override
  Widget build(BuildContext context) {
    if (ErryAccess.reduceTransparency(context)) return ColoredBox(color: farbe);
    return BackdropFilter(
      filter: ui.ImageFilter.blur(
        sigmaX: ErryGlassRecipe.blurSigmaSchleier,
        sigmaY: ErryGlassRecipe.blurSigmaSchleier,
      ),
      child: ColoredBox(color: farbe),
    );
  }
}
