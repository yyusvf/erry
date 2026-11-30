import 'package:erry_ui/erry_ui.dart';
import 'package:flutter/painting.dart';
import 'package:flutter_test/flutter_test.dart';

/// Kontrastverhältnis nach WCAG.
double kontrast(Color a, Color b) {
  final la = a.computeLuminance();
  final lb = b.computeLuminance();
  final hell = la > lb ? la : lb;
  final dunkel = la > lb ? lb : la;
  return (hell + 0.05) / (dunkel + 0.05);
}

void main() {
  // docs/STIL.md, Abschnitt 13: text-1 und text-2 erreichen auf rahmen,
  // flaeche und karte mindestens 4,5 : 1 – in beiden Modi.
  for (final (name, c) in [
    ('hell', ErryColors.light),
    ('dunkel', ErryColors.dark),
  ]) {
    group('Kontrast $name', () {
      for (final (fName, flaeche) in [
        ('rahmen', c.rahmen),
        ('flaeche', c.flaeche),
        ('karte', c.karte),
      ]) {
        test('text-1 auf $fName', () {
          expect(kontrast(c.text1, flaeche), greaterThanOrEqualTo(4.5));
        });
        test('text-2 auf $fName', () {
          expect(kontrast(c.text2, flaeche), greaterThanOrEqualTo(4.5));
        });
      }
    });
  }

  test('Glas-Deckkraft wie in STIL.md (hell)', () {
    const c = ErryColors.light;
    expect(c.glas.a, closeTo(0.66, 0.005));
    expect(c.glasStark.a, closeTo(0.80, 0.005));
    expect(c.glasDeckend.a, closeTo(0.94, 0.005));
  });

  test('Radien aufsteigend und wie in STIL.md', () {
    expect(
      [ErryRadius.s, ErryRadius.m, ErryRadius.l, ErryRadius.xl],
      [8, 10, 14, 20],
    );
  });

  test('genau 8 Projekt-Punkte', () {
    expect(ProjektFarbe.values, hasLength(8));
  });
}
