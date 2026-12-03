import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/painting.dart';

/// Materialbilder für den Beispiel-Modus (Terrazzo, Eiche, Bouclé), aus
/// Code gemalt statt heruntergeladen. Feste Zufallszahlen: jedes Mal gleich,
/// damit die Datei nach Inhalt nur einmal abgelegt wird.
Future<Uint8List> materialBild(String art, int breite, int hoehe) async {
  final r = ui.PictureRecorder();
  final c = Canvas(r);
  final z = math.Random(switch (art) {
    'terrazzo' => 1,
    'eiche' => 2,
    _ => 3,
  });
  final g = Size(breite.toDouble(), hoehe.toDouble());
  switch (art) {
    case 'terrazzo':
      _terrazzo(c, g, z);
    case 'eiche':
      _eiche(c, g, z);
    default:
      _boucle(c, g, z);
  }
  final bild = await r.endRecording().toImage(breite, hoehe);
  final daten = await bild.toByteData(format: ui.ImageByteFormat.png);
  bild.dispose();
  return daten!.buffer.asUint8List();
}

void _terrazzo(Canvas c, Size g, math.Random z) {
  c.drawRect(Offset.zero & g, Paint()..color = const Color(0xFFE8E3DA));
  const farben = [
    Color(0xFFB9B2A7),
    Color(0xFF8F8A84),
    Color(0xFFC98E6E),
    Color(0xFF9DAA92),
    Color(0xFFF4F1EB),
    Color(0xFF6F6A66),
  ];
  for (var i = 0; i < 2600; i++) {
    final m = Offset(z.nextDouble() * g.width, z.nextDouble() * g.height);
    final groesse = 2 + math.pow(z.nextDouble(), 3) * 26;
    final pfad = Path();
    final ecken = 5 + z.nextInt(4);
    for (var k = 0; k < ecken; k++) {
      final w = k / ecken * math.pi * 2 + z.nextDouble() * 0.6;
      final abstand = groesse * (0.6 + z.nextDouble() * 0.5);
      final p = m + Offset(math.cos(w), math.sin(w)) * abstand;
      k == 0 ? pfad.moveTo(p.dx, p.dy) : pfad.lineTo(p.dx, p.dy);
    }
    pfad.close();
    c.drawPath(pfad, Paint()..color = farben[z.nextInt(farben.length)]);
  }
}

void _eiche(Canvas c, Size g, math.Random z) {
  c.drawRect(
    Offset.zero & g,
    Paint()
      ..shader = ui.Gradient.linear(
        Offset.zero,
        Offset(g.width, 0),
        const [Color(0xFFC8A47A), Color(0xFFD3B189), Color(0xFFC29C70)],
        const [0, 0.55, 1],
      ),
  );
  // Maserung: leicht wellige Linien von oben nach unten.
  for (var i = 0; i < 220; i++) {
    final x0 = z.nextDouble() * g.width;
    final welle = 4 + z.nextDouble() * 14;
    final laenge = 0.002 + z.nextDouble() * 0.006;
    final phase = z.nextDouble() * 10;
    final pfad = Path()..moveTo(x0, 0);
    for (var y = 0.0; y <= g.height; y += 8) {
      pfad.lineTo(x0 + math.sin(y * laenge + phase) * welle, y);
    }
    final dunkel = z.nextDouble();
    c.drawPath(
      pfad,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 0.6 + z.nextDouble() * 2.4
        ..color = Color.lerp(
          const Color(0x30805A35),
          const Color(0x60694626),
          dunkel,
        )!,
    );
  }
  // Ein paar Poren.
  for (var i = 0; i < 1800; i++) {
    c.drawCircle(
      Offset(z.nextDouble() * g.width, z.nextDouble() * g.height),
      0.4 + z.nextDouble() * 0.9,
      Paint()..color = const Color(0x40553820),
    );
  }
}

void _boucle(Canvas c, Size g, math.Random z) {
  c.drawRect(Offset.zero & g, Paint()..color = const Color(0xFFE9E3D8));
  // Viele kleine Schlaufen in Weiß- und Beigetönen.
  for (var i = 0; i < 9000; i++) {
    final m = Offset(z.nextDouble() * g.width, z.nextDouble() * g.height);
    final hell = z.nextDouble();
    c.drawCircle(
      m,
      3 + z.nextDouble() * 6,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.2 + z.nextDouble() * 1.6
        ..color = Color.lerp(
          const Color(0xFFD2C8B8),
          const Color(0xFFFAF7F1),
          hell,
        )!,
    );
  }
  // Weicher Schatten der Struktur.
  for (var i = 0; i < 2500; i++) {
    c.drawCircle(
      Offset(z.nextDouble() * g.width, z.nextDouble() * g.height),
      1 + z.nextDouble() * 2,
      Paint()..color = const Color(0x22806F58),
    );
  }
}
