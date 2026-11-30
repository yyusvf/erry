import 'package:flutter_test/flutter_test.dart';
import 'package:kalender/logik.dart';
import 'package:sync/sync.dart';

Termin termin(String id, String titel, {String kalender = 'Uni'}) => Termin(
  id: id,
  titel: titel,
  start: DateTime(2026, 12, 1, 10),
  ende: DateTime(2026, 12, 1, 12),
  ganztaegig: false,
  ort: '',
  kalender: kalender,
  farbe: '#336699',
);

void main() {
  test('Regeln ordnen Termine Projekten zu, von Hand hat Vorrang', () {
    final termine = [
      termin('1', 'Korrektur Entwerfen'),
      termin('2', 'Gym Push', kalender: 'Privat'),
      termin('3', 'Zahnarzt', kalender: 'Privat'),
      termin('4', 'Werkstatt'),
    ];
    const regeln = [
      Regel('Entwerfen 3', stichworte: ['entwerfen']),
      Regel('Gym', kalender: 'Privat', stichworte: ['gym']),
    ];
    final z = zuordnen(termine, regeln, vonHand: {'4': 'Entwerfen 3'});
    expect(z, {'1': 'Entwerfen 3', '2': 'Gym', '4': 'Entwerfen 3'});
  });

  test(
    'Spiegeln: Windows sieht die Termine, Entfallenes im Papierkorb',
    () async {
      final ablage = SpeicherAblage();
      final mac = Geraet('mac', ablage);
      final win = Geraet('windows', ablage);
      spiegeln(mac, [termin('a', 'Korrektur'), termin('b', 'Werkstatt')], {});
      await mac.abgleichen();
      await win.abgleichen();
      expect(win.lesen('termin', 'b', 'titel'), 'Werkstatt');

      // Termin b fällt weg, a wird umbenannt.
      spiegeln(mac, [termin('a', 'Korrektur Lobby')], {'a', 'b'});
      await mac.abgleichen();
      await win.abgleichen();
      expect(win.lesen('termin', 'a', 'titel'), 'Korrektur Lobby');
      expect(win.lesen('termin', 'b', feldGeloescht), true);

      // Nochmal spiegeln ohne Änderung erzeugt keine neuen Änderungen.
      final vorher = ablage.schreibvorgaenge;
      spiegeln(mac, [termin('a', 'Korrektur Lobby')], {'a'});
      await mac.abgleichen();
      expect(ablage.schreibvorgaenge, vorher);
    },
  );
}
