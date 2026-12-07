import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:erry/board/bilder_holen.dart';
import 'package:erry/board/link_angaben.dart';
import 'package:erry_board/erry_board.dart';
import 'package:erry_core/erry_core.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

import 'rahmen_test.dart' show beenden, starten, warten;

/// Link-Karten (PHASE-3.md, Schritt 2).
void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;

  test('Link erkennen', () {
    expect(
      LinkAngaben.linkAus('  https://www.archdaily.com/123/haus  ').toString(),
      'https://www.archdaily.com/123/haus',
    );
    expect(LinkAngaben.linkAus('http://example.com'), isNotNull);
    expect(LinkAngaben.linkAus('Schau mal https://example.com'), isNull);
    expect(LinkAngaben.linkAus('ftp://example.com/a'), isNull);
    expect(LinkAngaben.linkAus('archdaily.com'), isNull);
    expect(LinkAngaben.linkAus('https://localhost'), isNull);
    expect(LinkAngaben.linkAus(''), isNull);
  });

  test('Open-Graph-Angaben lesen', () {
    const html = '''
<html><head>
<title>Ersatz &amp; Titel</title>
<meta property="og:title" content="Haus am See &#8211; Studio&#x27;s Entwurf">
<meta name='description' content='Kurz   und
  knapp'>
<meta content="/bilder/haus.jpg" property="og:image" />
</head><body></body></html>''';
    final a = LinkAngaben.ausHtml(html, Uri.parse('https://example.com/a/b'));
    expect(a.titel, 'Haus am See – Studio\'s Entwurf');
    expect(a.beschreibung, 'Kurz und knapp');
    expect(a.bild.toString(), 'https://example.com/bilder/haus.jpg');

    // Ohne Open Graph: der Seitentitel. Angaben im Body zählen auch.
    final b = LinkAngaben.ausHtml(
      '<head><title> Nur Titel </title></head><body>'
      '<meta name="og:image" property="og:image" content="https://x.de/i.png">'
      '</body>',
      Uri.parse('https://x.de'),
    );
    expect(b.titel, 'Nur Titel');
    expect(b.bild.toString(), 'https://x.de/i.png');
    expect(LinkAngaben.ausHtml('', Uri.parse('https://x.de')).titel, '');
  });

  test('Bildendung nach Inhalt', () {
    expect(bildEndung(Uint8List.fromList([0x89, 0x50, 0x4E, 0x47, 0])), 'png');
    expect(bildEndung(Uint8List.fromList([0x47, 0x49, 0x46, 0x38])), 'gif');
    expect(
      bildEndung(Uint8List.fromList('RIFF0000WEBPVP8 '.codeUnits)),
      'webp',
    );
    expect(bildEndung(Uint8List.fromList([0xFF, 0xD8, 0xFF])), 'jpg');
  });

  testWidgets('Link einfügen wird Link-Karte, Menü öffnet', (t) async {
    var ablage = 'https://www.archdaily.com/1010505/haus';
    t.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      SystemChannels.platform,
      (aufruf) async => switch (aufruf.method) {
        'Clipboard.getData' => {'text': ablage},
        'Clipboard.setData' => () {
          ablage = (aufruf.arguments as Map)['text'] as String;
        }(),
        _ => null,
      },
    );
    addTearDown(
      () => t.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        SystemChannels.platform,
        null,
      ),
    );
    final (daten, nav) = await starten(t);
    final b = (await t.runAsync(() => daten.neuerBereich('Uni')))!;
    final p = (await t.runAsync(() => daten.neuesProjekt(b.id, 'E')))!;
    final s = (await t.runAsync(
      () => daten.neueSeite(p.id, SeitenArt.board, 'Board'),
    ))!;
    nav.seiteOeffnen(p.id, s.id);
    for (var i = 0; i < 4; i++) {
      await warten(t);
    }
    Future<List<BoardElement>> elemente() async =>
        (await t.runAsync(() => daten.elemente(s.id).first))!;

    final ansicht = t.state<BoardAnsichtState>(find.byType(BoardAnsicht));
    await t.runAsync(ansicht.einfuegen);
    for (var i = 0; i < 3; i++) {
      await warten(t);
    }
    final liste = await elemente();
    expect(liste, hasLength(1));
    final link = liste.single;
    expect(link.art, ElementArt.link);
    expect(link.inhalt, 'https://www.archdaily.com/1010505/haus');
    expect(ElementStil.adresseVon(link), 'archdaily.com');
    expect(t.takeException(), isNull);

    // Errys eigene Kopie wird als Element eingefügt, nicht als neuer Link.
    ansicht.kopieren();
    await t.runAsync(ansicht.einfuegen);
    for (var i = 0; i < 3; i++) {
      await warten(t);
    }
    final zwei = await elemente();
    expect(zwei, hasLength(2));
    expect(zwei.every((e) => e.art == ElementArt.link), isTrue);

    // Rechtsklick: „Link öffnen“, Panel heißt „Link“.
    final punkt =
        t.getTopLeft(find.byType(BoardAnsicht)) +
        ansicht.widget.kamera.weltZuBild(link.rechteck.center);
    await t.tapAt(
      punkt,
      buttons: kSecondaryMouseButton,
      kind: PointerDeviceKind.mouse,
    );
    await warten(t);
    expect(
      find.byKey(const ValueKey('knopf:menue:Link öffnen')),
      findsOneWidget,
    );
    expect(find.text('Link'), findsWidgets);

    await beenden(t, daten);
  });
}
