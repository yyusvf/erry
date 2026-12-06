import 'dart:convert';
import 'dart:io';
import 'dart:isolate';
import 'dart:math' as math;
import 'dart:typed_data';

import 'package:image/image.dart' as img;

/// Testdaten für das Stress-Board (KONZEPT.md, 6): 300 Fotos in
/// 4000 × 3000 als JPEG und ein Plansatz mit 80 Seiten A1. Alles wird hier
/// erzeugt und in [ordner] aufgehoben, damit der nächste Lauf schneller
/// startet. Nichts wird heruntergeladen.
class StressDaten {
  StressDaten(this.ordner);

  final Directory ordner;

  static const fotos = 300;
  static const fotoBreite = 4000;
  static const fotoHoehe = 3000;
  static const planSeiten = 80;

  File foto(int i) => File('${ordner.path}/foto_$i.jpg');
  File get plansatz => File('${ordner.path}/plansatz.pdf');

  /// Erzeugt, was fehlt; [melden] bekommt kurze Fortschrittstexte.
  Future<void> vorbereiten(void Function(String) melden) async {
    await ordner.create(recursive: true);
    final fehlend = [
      for (var i = 0; i < fotos; i++)
        if (!foto(i).existsSync()) i,
    ];
    const parallel = 6;
    for (var s = 0; s < fehlend.length; s += parallel) {
      final teil = fehlend.skip(s).take(parallel).toList();
      await Future.wait([
        for (final i in teil)
          Isolate.run(() => _fotoSchreiben(i, foto(i).path)),
      ]);
      melden('Fotos ${s + teil.length} von ${fehlend.length}');
    }
    if (!plansatz.existsSync()) {
      melden('Plansatz');
      await plansatz.writeAsBytes(planPdf());
    }
  }
}

/// Ein Foto mit weichem Verlauf, Formen und Rauschen, damit JPEG so groß
/// wird wie bei echten Fotos (einige MB).
Future<void> _fotoSchreiben(int nr, String pfad) async {
  final z = math.Random(nr);
  final b = img.Image(
    width: StressDaten.fotoBreite,
    height: StressDaten.fotoHoehe,
  );
  final r0 = z.nextInt(200);
  final g0 = z.nextInt(200);
  final b0 = z.nextInt(200);
  for (var y = 0; y < b.height; y++) {
    final t = y / b.height;
    for (var x = 0; x < b.width; x++) {
      final u = x / b.width;
      final rausch = z.nextInt(24);
      b.setPixelRgb(
        x,
        y,
        (r0 + 55 * u + rausch).toInt(),
        (g0 + 55 * t + rausch).toInt(),
        (b0 + 30 * (u + t) + rausch).toInt(),
      );
    }
  }
  for (var k = 0; k < 12; k++) {
    img.fillCircle(
      b,
      x: z.nextInt(b.width),
      y: z.nextInt(b.height),
      radius: 150 + z.nextInt(500),
      color: img.ColorRgb8(z.nextInt(256), z.nextInt(256), z.nextInt(256)),
    );
  }
  await File(pfad).writeAsBytes(img.encodeJpg(b, quality: 85));
}

/// Plansatz: 80 Seiten A1 quer mit vielen Linien und Beschriftungen, von
/// Hand als PDF geschrieben.
Uint8List planPdf() {
  const breite = 2384;
  const hoehe = 1684;
  const n = StressDaten.planSeiten;
  final objekte = <String>[
    '<< /Type /Catalog /Pages 2 0 R >>',
    '<< /Type /Pages /Kids [${[for (var i = 0; i < n; i++) '${4 + i * 2} 0 R'].join(' ')}] /Count $n >>',
    '<< /Type /Font /Subtype /Type1 /BaseFont /Helvetica >>',
  ];
  for (var i = 0; i < n; i++) {
    final inhalt = _planSeite(i, breite, hoehe);
    objekte
      ..add(
        '<< /Type /Page /Parent 2 0 R /MediaBox [0 0 $breite $hoehe] '
        '/Resources << /Font << /F1 3 0 R >> >> /Contents ${5 + i * 2} 0 R >>',
      )
      ..add(
        '<< /Length ${latin1.encode(inhalt).length} >>\nstream\n$inhalt\nendstream',
      );
  }
  final aus = StringBuffer('%PDF-1.4\n');
  final stellen = <int>[];
  var laenge = latin1.encode(aus.toString()).length;
  for (var i = 0; i < objekte.length; i++) {
    stellen.add(laenge);
    final teil = '${i + 1} 0 obj\n${objekte[i]}\nendobj\n';
    aus.write(teil);
    laenge += latin1.encode(teil).length;
  }
  aus.write('xref\n0 ${objekte.length + 1}\n0000000000 65535 f \n');
  for (final s in stellen) {
    aus.write('${s.toString().padLeft(10, '0')} 00000 n \n');
  }
  aus.write(
    'trailer\n<< /Size ${objekte.length + 1} /Root 1 0 R >>\n'
    'startxref\n$laenge\n%%EOF\n',
  );
  return Uint8List.fromList(latin1.encode(aus.toString()));
}

String _planSeite(int nr, int breite, int hoehe) {
  final z = math.Random(1000 + nr);
  final s = StringBuffer()
    // Feines Raster.
    ..writeln('0.82 0.82 0.86 RG 0.3 w');
  for (var x = 60; x < breite - 60; x += 24) {
    s.writeln('$x 60 m $x ${hoehe - 60} l S');
  }
  for (var y = 60; y < hoehe - 60; y += 24) {
    s.writeln('60 $y m ${breite - 60} $y l S');
  }
  // Wände und Möbel.
  s.writeln('0.15 0.15 0.17 RG');
  for (var k = 0; k < 400; k++) {
    final x = 80 + z.nextInt(breite - 400);
    final y = 80 + z.nextInt(hoehe - 300);
    final w = 40 + z.nextInt(300);
    final h = 30 + z.nextInt(200);
    s.writeln('${k % 7 == 0 ? 4 : 1} w $x $y $w $h re S');
  }
  s.writeln('0.15 0.15 0.17 rg');
  for (var k = 0; k < 120; k++) {
    s.writeln(
      'BT /F1 ${6 + z.nextInt(10)} Tf ${80 + z.nextInt(breite - 300)} '
      '${80 + z.nextInt(hoehe - 200)} Td (Raum ${nr + 1}.$k) Tj ET',
    );
  }
  s.writeln('BT /F1 48 Tf 80 ${hoehe - 120} Td (Plan ${nr + 1} von 80) Tj ET');
  return s.toString();
}
