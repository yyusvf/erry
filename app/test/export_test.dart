import 'dart:io';
import 'dart:typed_data';

import 'package:erry/board/export.dart';
import 'package:erry_board/erry_board.dart';
import 'package:erry_core/erry_core.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as im;

/// Export eines Rahmens als PDF und PNG (PHASE-4.md, Schritt 4). Mit
/// `ERRY_EXPORT=Ordner` landen die Dateien dort zum Ansehen.
void main() {
  testWidgets('Rahmen als PDF und PNG', (t) async {
    final foto = im.Image(width: 400, height: 300);
    for (final p in foto) {
      p
        ..r = p.x * 255 ~/ 400
        ..g = p.y * 255 ~/ 300
        ..b = 160;
    }
    final dateien = {'foto': Uint8List.fromList(im.encodePng(foto))};
    Future<Uint8List?> lesen(String d) async => dateien[d];
    final export = RahmenExport(
      bilder: BildSpeicher(laden: lesen),
      pdfs: PdfSpeicher(
        rendern: (
          d,
          s, {
          required x,
          required y,
          required breite,
          required hoehe,
          required ganzBreite,
          required ganzHoehe,
        }) async => null,
      ),
      vorschauen: BildSpeicher(laden: lesen),
      dateiLesen: lesen,
    );
    BoardElement el(
      String id,
      ElementArt art,
      double x,
      double y,
      double b,
      double h, {
      String inhalt = '',
      String? datei,
      Map<String, Object?> stil = const {},
      String reihe = 'b',
    }) => BoardElement(
      id: id,
      seiteId: 's',
      art: art,
      x: x,
      y: y,
      breite: b,
      hoehe: h,
      reihenfolge: reihe,
      inhalt: inhalt,
      datei: datei,
      stil: stil,
      eltern: id == 'r' ? null : 'r',
    );
    final s = Szene()
      ..aktualisieren([
        el(
          'r',
          ElementArt.rahmen,
          0,
          0,
          595,
          842,
          inhalt: 'Plakat',
          reihe: 'a',
        ),
        el(
          't',
          ElementArt.text,
          48,
          48,
          500,
          60,
          inhalt: 'Lobby Hotel – Moodboard',
          stil: {'schriftGroesse': 36.0, 'gewicht': 700.0},
        ),
        el('f', ElementArt.bild, 48, 140, 400, 300, datei: 'foto'),
        el(
          'n',
          ElementArt.notiz,
          420,
          400,
          220,
          160,
          inhalt: 'Bouclé für die Sitzinseln',
          reihe: 'c',
        ),
        el(
          'k',
          ElementArt.form,
          48,
          600,
          200,
          120,
          inhalt: 'ellipse',
          reihe: 'd',
        ),
      ]);
    final rahmen = s.element('r')!;
    final (pdf, png) = (await t.runAsync(
      () async => (
        await export.pdf(s, [rahmen]),
        await export.bild(s, rahmen, dpiBild: 72, jpg: false),
      ),
    ))!;
    expect(String.fromCharCodes(pdf.take(5)), '%PDF-');
    // Durchsuchbar: der Text steht im PDF (unsichtbar).
    expect(pdf.length, greaterThan(10000));
    final bild = im.decodePng(png!)!;
    expect((bild.width, bild.height), (595, 842));
    final ordner = Platform.environment['ERRY_EXPORT'];
    if (ordner != null) {
      File('$ordner/export.pdf').writeAsBytesSync(pdf);
      File('$ordner/export.png').writeAsBytesSync(png);
    }
  });
}
