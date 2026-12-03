import 'dart:io';
import 'dart:typed_data';

import 'package:erry_data/erry_data.dart';
import 'package:test/test.dart';

void main() {
  late Directory a;
  late Directory b;
  setUp(() {
    a = Directory.systemTemp.createTempSync('erry_a');
    b = Directory.systemTemp.createTempSync('erry_b');
  });
  tearDown(() {
    a.deleteSync(recursive: true);
    b.deleteSync(recursive: true);
  });

  final bild = Uint8List.fromList(List.generate(5000, (i) => i % 251));

  test('Gleicher Inhalt, gleicher Name; nur einmal gespeichert', () async {
    final d = Dateien(a);
    final n1 = await d.ablegen(bild, 'JPG');
    final n2 = await d.ablegen(Uint8List.fromList(bild), '.jpg');
    expect(n1, n2);
    expect(n1, endsWith('.jpg'));
    expect(Dateien.gueltig(n1), isTrue);
    expect(d.lokaleNamen(), [n1]);
    expect(await d.lesen(n1), bild);
  });

  test('Hochladen und auf dem zweiten Gerät bei Bedarf holen', () async {
    final fern = SpeicherDateiFern();
    final mac = Dateien(a)..fern = fern;
    final iphone = Dateien(b)..fern = fern;
    final name = await mac.ablegen(bild, 'png');
    expect(await mac.hochladen(), 1);
    expect(await mac.hochladen(), 0, reason: 'nicht doppelt');
    expect(iphone.vorhanden(name), isFalse);
    expect(await iphone.lesen(name), bild);
    expect(iphone.vorhanden(name), isTrue);
    expect(fern.gelesen, 1);
    await iphone.lesen(name);
    expect(fern.gelesen, 1, reason: 'danach lokal');
  });

  test('Verfälschter Inhalt im Drive wird nicht übernommen', () async {
    final fern = SpeicherDateiFern();
    final mac = Dateien(a)..fern = fern;
    final name = await mac.ablegen(bild, 'png');
    await mac.hochladen();
    fern.dateien[name] = Uint8List.fromList([1, 2, 3]);
    final pc = Dateien(b)..fern = fern;
    expect(await pc.lesen(name), isNull);
    expect(pc.vorhanden(name), isFalse);
  });

  test('Ohne Drive: fehlende Datei ist einfach null', () async {
    final d = Dateien(a);
    expect(await d.lesen('${'0' * 64}.png'), isNull);
    expect(await d.lesen('../../etc/passwd'), isNull);
  });
}
