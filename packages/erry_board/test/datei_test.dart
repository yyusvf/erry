import 'package:erry_board/erry_board.dart';
import 'package:erry_core/erry_core.dart';
import 'package:flutter_test/flutter_test.dart';

/// Datei-Karten (PHASE-3.md, Schritt 1): Formatkürzel und Größe.
void main() {
  BoardElement datei(String inhalt, {String? name, int? bytes}) => BoardElement(
    id: 'd',
    seiteId: 's',
    art: ElementArt.datei,
    x: 0,
    y: 0,
    breite: 240,
    hoehe: 200,
    reihenfolge: 'a',
    inhalt: inhalt,
    datei: name,
    stil: {'bytes': ?bytes},
  );

  test('Formatkürzel aus der Endung', () {
    expect(ElementStil.formatVon(datei('Plan.dwg', name: 'x.dwg')), 'DWG');
    expect(ElementStil.formatVon(datei('Modell.skp')), 'SKP');
    expect(ElementStil.formatVon(datei('ohne Endung')), 'DATEI');
  });

  test('Größe lesbar, mit Komma', () {
    expect(ElementStil.groesseVon(datei('a', bytes: 512)), '512 B');
    expect(ElementStil.groesseVon(datei('a', bytes: 840 * 1024)), '840 KB');
    expect(
      ElementStil.groesseVon(datei('a', bytes: (2.4 * 1024 * 1024).round())),
      '2,4 MB',
    );
    expect(ElementStil.groesseVon(datei('a')), '');
  });
}
