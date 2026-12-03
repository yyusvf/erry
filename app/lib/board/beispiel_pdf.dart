import 'dart:convert';
import 'dart:typed_data';

/// Ein kleiner Grundriss als PDF für den Beispiel-Modus (zwei Seiten, A4
/// quer): zeigt, wie PDFs auf dem Board aussehen und beim Hineinzoomen
/// scharf bleiben. Von Hand geschrieben, damit keine Datei mitkommen muss.
Uint8List grundrissPdf() {
  const b = 842;
  const h = 595;
  final seiten = [_erdgeschoss(), _schnitt()];
  final objekte = <String>[
    '<< /Type /Catalog /Pages 2 0 R >>',
    '<< /Type /Pages /Kids [${[for (var i = 0; i < seiten.length; i++) '${4 + i * 2} 0 R'].join(' ')}] /Count ${seiten.length} >>',
    '<< /Type /Font /Subtype /Type1 /BaseFont /Helvetica >>',
  ];
  for (var i = 0; i < seiten.length; i++) {
    final inhalt = seiten[i];
    objekte
      ..add(
        '<< /Type /Page /Parent 2 0 R /MediaBox [0 0 $b $h] '
        '/Resources << /Font << /F1 3 0 R >> >> /Contents ${5 + i * 2} 0 R >>',
      )
      ..add(
        '<< /Length ${latin1.encode(inhalt).length} >>\nstream\n$inhalt\nendstream',
      );
  }
  final aus = StringBuffer('%PDF-1.4\n');
  final stellen = <int>[];
  for (var i = 0; i < objekte.length; i++) {
    stellen.add(latin1.encode(aus.toString()).length);
    aus.write('${i + 1} 0 obj\n${objekte[i]}\nendobj\n');
  }
  final xref = latin1.encode(aus.toString()).length;
  aus.write('xref\n0 ${objekte.length + 1}\n0000000000 65535 f \n');
  for (final s in stellen) {
    aus.write('${s.toString().padLeft(10, '0')} 00000 n \n');
  }
  aus.write(
    'trailer\n<< /Size ${objekte.length + 1} /Root 1 0 R >>\n'
    'startxref\n$xref\n%%EOF\n',
  );
  return Uint8List.fromList(latin1.encode(aus.toString()));
}

String _text(double x, double y, double groesse, String t) =>
    'BT /F1 $groesse Tf $x $y Td ($t) Tj ET';

String _erdgeschoss() {
  final s = StringBuffer()
    // Außenwände (dick), Innenwände (dünn).
    ..writeln('0.15 0.15 0.17 RG 6 w')
    ..writeln('80 90 m 760 90 l 760 500 l 80 500 l h S')
    ..writeln('2 w')
    ..writeln('330 90 m 330 260 l S 330 330 m 330 500 l S')
    ..writeln('560 500 m 560 300 l 760 300 l S')
    // Eingang und Türbögen.
    ..writeln('0.5 w 380 90 m 380 140 l S')
    ..writeln('380 140 m 405 140 430 120 430 90 c S')
    ..writeln('560 300 m 560 340 l S 560 340 m 590 340 600 320 600 300 c S')
    // Möbel: Sitzinseln, Tische, Theke.
    ..writeln('0.45 0.45 0.5 RG 1 w')
    ..writeln('140 330 120 70 re S 150 340 100 50 re S')
    ..writeln('140 150 120 70 re S')
    ..writeln('420 360 m 520 360 l 520 440 l 420 440 l h S')
    ..writeln('620 360 50 50 re S 690 360 50 50 re S')
    ..writeln('460 180 m 480 200 l 520 200 l 540 180 l S');
  // Feines Raster für Maße.
  s.writeln('0.8 0.8 0.84 RG 0.25 w');
  for (var x = 80; x <= 760; x += 20) {
    s.writeln('$x 60 m $x 70 l S');
  }
  s
    ..writeln('0.15 0.15 0.17 rg')
    ..writeln(_text(80, 540, 20, 'Lobby Hotel - Grundriss EG'))
    ..writeln(_text(80, 520, 9, 'M 1:100  -  Entwurf, Stand Dezember'))
    ..writeln(_text(160, 260, 10, 'Lounge'))
    ..writeln(_text(440, 230, 10, 'Ankommen'))
    ..writeln(_text(620, 440, 10, 'Bar'))
    ..writeln(_text(390, 70, 8, 'Eingang'))
    ..writeln(_text(600, 40, 4, 'Kleingedrucktes: zum Lesen hineinzoomen'));
  return s.toString();
}

String _schnitt() {
  final s = StringBuffer()
    ..writeln('0.15 0.15 0.17 RG 6 w')
    ..writeln('80 120 m 760 120 l S 80 420 m 760 420 l S')
    ..writeln('2 w 80 120 m 80 420 l S 760 120 m 760 420 l S')
    ..writeln('0.45 0.45 0.5 RG 1 w')
    ..writeln('200 120 m 200 300 l 340 300 l S')
    ..writeln(
      '500 400 m 700 400 l S 520 400 m 520 380 l S 680 400 m 680 380 l S',
    )
    ..writeln('0.15 0.15 0.17 rg')
    ..writeln(_text(80, 540, 20, 'Lobby Hotel - Schnitt A-A'))
    ..writeln(_text(80, 520, 9, 'M 1:100  -  Raumhoehe 3,40 m'))
    ..writeln(_text(540, 360, 10, 'Lichtvoute, 2700 K'));
  return s.toString();
}
