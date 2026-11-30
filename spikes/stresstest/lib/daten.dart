import 'dart:io';
import 'dart:isolate';
import 'dart:math' as math;
import 'dart:typed_data';

import 'package:image/image.dart' as img;
import 'package:path_provider/path_provider.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

/// Testdaten für das Stress-Board (KONZEPT.md, 6):
/// 300 Fotos in 4000 × 3000 und ein 80-seitiger Plansatz.
/// Alles wird lokal erzeugt, nichts heruntergeladen.
class Testdaten {
  Testdaten(this.ordner);

  final Directory ordner;

  static const int fotos = 300;
  static const int vorlagen = 30;
  static const int pdfSeiten = 80;
  static const int breite = 4000;
  static const int hoehe = 3000;

  /// Detailstufen (lange Kante in Pixeln). 0 = Original.
  static const List<int> stufen = [256, 1024, 2048, 0];

  String foto(int i, int stufe) =>
      '${ordner.path}/foto_${i.toString().padLeft(3, '0')}_$stufe.jpg';
  String get pdf => '${ordner.path}/plansatz.pdf';
  File get _fertig => File('${ordner.path}/fertig.txt');

  bool get vorhanden => _fertig.existsSync();

  static Future<Testdaten> oeffnen() async {
    final basis = await getApplicationSupportDirectory();
    final o = Directory('${basis.path}/stress');
    await o.create(recursive: true);
    return Testdaten(o);
  }

  /// Erzeugt alle Daten. [fortschritt] bekommt Werte von 0 bis 1.
  Future<void> erzeugen(void Function(double, String) fortschritt) async {
    // 1) 30 Vorlagen mit allen Stufen, parallel in Isolates.
    var fertig = 0;
    const parallel = 4;
    for (var start = 0; start < vorlagen; start += parallel) {
      final jobs = [
        for (var i = start; i < math.min(start + parallel, vorlagen); i++)
          Isolate.run(() => _vorlageErzeugen(i, ordner.path)),
      ];
      await Future.wait(jobs);
      fertig += jobs.length;
      fortschritt(fertig / vorlagen * 0.7, 'Fotos $fertig von $vorlagen');
    }
    // 2) Je Foto eine eigene Datei (sonst würde der Cache schummeln).
    for (var i = vorlagen; i < fotos; i++) {
      for (final s in stufen) {
        await File(foto(i % vorlagen, s)).copy(foto(i, s));
      }
      if (i % 30 == 0) {
        fortschritt(0.7 + i / fotos * 0.2, 'Kopien $i von $fotos');
      }
    }
    // 3) Plansatz.
    fortschritt(0.92, 'Plansatz mit $pdfSeiten Seiten');
    final bytes = await Isolate.run(_plansatz);
    await File(pdf).writeAsBytes(bytes);
    await _fertig.writeAsString(DateTime.now().toIso8601String());
    fortschritt(1, 'Fertig');
  }

  static Future<void> _vorlageErzeugen(int nr, String pfad) async {
    final rnd = math.Random(nr * 7919);
    final daten = Uint8List(breite * hoehe * 3);
    // Weiche Verläufe in Materialtönen plus feines Korn, damit die JPEGs
    // ähnlich groß werden wie echte Fotos.
    final basis = [
      [203, 117, 80],
      [211, 176, 138],
      [185, 198, 171],
      [230, 201, 132],
      [140, 110, 82],
      [237, 230, 218],
    ];
    final a = basis[nr % basis.length];
    final b = basis[(nr + 2) % basis.length];
    final fx = 0.002 + rnd.nextDouble() * 0.004;
    final fy = 0.002 + rnd.nextDouble() * 0.004;
    var seed = nr * 2654435761 + 1;
    var p = 0;
    for (var y = 0; y < hoehe; y++) {
      final ty = y / hoehe;
      final wy = math.sin(y * fy);
      for (var x = 0; x < breite; x++) {
        final t = (x / breite * 0.6 + ty * 0.4 + 0.15 * wy * math.cos(x * fx))
            .clamp(0.0, 1.0);
        seed ^= seed << 13;
        seed ^= seed >> 17;
        seed ^= seed << 5;
        final korn = (seed & 31) - 16;
        daten[p++] = (a[0] + (b[0] - a[0]) * t + korn).clamp(0, 255).toInt();
        daten[p++] = (a[1] + (b[1] - a[1]) * t + korn).clamp(0, 255).toInt();
        daten[p++] = (a[2] + (b[2] - a[2]) * t + korn).clamp(0, 255).toInt();
      }
    }
    final original = img.Image.fromBytes(
      width: breite,
      height: hoehe,
      bytes: daten.buffer,
      numChannels: 3,
    );
    String datei(int s) => '$pfad/foto_${nr.toString().padLeft(3, '0')}_$s.jpg';
    await File(datei(0)).writeAsBytes(img.encodeJpg(original, quality: 85));
    for (final s in [2048, 1024, 256]) {
      final klein = img.copyResize(
        original,
        width: s,
        interpolation: img.Interpolation.average,
      );
      await File(datei(s)).writeAsBytes(img.encodeJpg(klein, quality: 85));
    }
  }

  /// 80 Seiten A1 quer mit grundrissartigen Linien und Beschriftungen.
  static Future<Uint8List> _plansatz() async {
    final doc = pw.Document();
    const format = PdfPageFormat(2384, 1684); // A1 quer
    for (var s = 0; s < pdfSeiten; s++) {
      final rnd = math.Random(s);
      doc.addPage(
        pw.Page(
          pageFormat: format,
          margin: pw.EdgeInsets.zero,
          build: (_) => pw.Stack(
            children: [
              pw.CustomPaint(
                size: PdfPoint(format.width, format.height),
                painter: (c, size) {
                  c
                    ..setStrokeColor(PdfColors.grey800)
                    ..setLineWidth(0.6);
                  // Raster wie Achsen eines Plans.
                  for (var x = 60.0; x < size.x; x += 120) {
                    c.drawLine(x, 40, x, size.y - 40);
                  }
                  for (var y = 60.0; y < size.y; y += 120) {
                    c.drawLine(40, y, size.x - 40, y);
                  }
                  c.strokePath();
                  // Wände.
                  c.setLineWidth(4);
                  for (var i = 0; i < 160; i++) {
                    final x = 80 + rnd.nextDouble() * (size.x - 160);
                    final y = 80 + rnd.nextDouble() * (size.y - 160);
                    final l = 40 + rnd.nextDouble() * 400;
                    if (rnd.nextBool()) {
                      c.drawLine(x, y, math.min(x + l, size.x - 80), y);
                    } else {
                      c.drawLine(x, y, x, math.min(y + l, size.y - 80));
                    }
                  }
                  c.strokePath();
                },
              ),
              pw.Positioned(
                left: 80,
                bottom: 60,
                child: pw.Text(
                  'Hotel-Lobby · Plan ${s + 1} von $pdfSeiten · M 1:50',
                  style: const pw.TextStyle(fontSize: 28),
                ),
              ),
            ],
          ),
        ),
      );
    }
    return doc.save();
  }
}
