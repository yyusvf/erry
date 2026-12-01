import 'package:erry_core/erry_core.dart';
import 'package:erry_data/erry_data.dart';

import 'datum.dart';

/// Beispieldaten für den Beispiel-Modus und die Bilder in den Tests.
/// Alle Daten liegen relativ zu [jetzt], damit „Heute“ immer etwas zeigt.
/// Landen nie in der echten Datenbank (eigene Datei, kein Sync).
Future<void> beispielDatenAnlegen(ErryDaten daten, DateTime jetzt) async {
  final heute = tag(jetzt);
  DateTime um(int tage, int h, [int m = 0]) =>
      heute.add(Duration(days: tage, hours: h, minutes: m));
  DateTime inTagen(int t) => heute.add(Duration(days: t));

  final uni = await daten.neuerBereich('Uni');
  final apps = await daten.neuerBereich('Apps');
  final leben = await daten.neuerBereich('Leben');

  // --- Entwerfen 3 ---------------------------------------------------------
  final e3 = await daten.neuesProjekt(uni.id, 'Entwerfen 3', farbe: 0);
  await daten.speichernProjekt(e3.kopie(zieldatum: inTagen(18)));
  await daten.neueSeite(e3.id, SeitenArt.board, 'Moodboard');
  await daten.neueSeite(e3.id, SeitenArt.board, 'Grundriss');
  final recherche = await daten.neueSeite(e3.id, SeitenArt.text, 'Recherche');
  await daten.neueRegel(e3.id, stichworte: ['Entwerfen', 'Korrektur']);

  Future<Aufgabe> aufgabe(
    String projekt,
    String titel, {
    String? eltern,
    int? faellig,
    int? geplant,
    bool erledigt = false,
  }) async {
    var a = await daten.neueAufgabe(projekt, titel, elternId: eltern);
    a = a.kopie(
      faelligAm: faellig == null ? null : inTagen(faellig),
      geplantFuer: geplant == null ? null : inTagen(geplant),
      erledigtAm: erledigt ? jetzt.subtract(const Duration(days: 1)) : null,
    );
    await daten.speichernAufgabe(a);
    return a;
  }

  final grundriss = await aufgabe(e3.id, 'Grundriss 1:50', faellig: -1);
  await aufgabe(
    e3.id,
    'Wände und Öffnungen',
    eltern: grundriss.id,
    erledigt: true,
  );
  await aufgabe(e3.id, 'Möblierung', eltern: grundriss.id);
  await aufgabe(e3.id, 'Bemaßung', eltern: grundriss.id);
  await aufgabe(e3.id, 'Collage Material', geplant: 0);
  await aufgabe(e3.id, 'Lichtkonzept skizzieren', faellig: 5);
  await aufgabe(e3.id, 'Referenzen sammeln', erledigt: true);
  await aufgabe(e3.id, 'Modell 1:100 bauen', faellig: 12);

  await daten.textSpeichern(
    recherche.id,
    const TextDokument([
      TextBlock(id: 'r1', art: BlockArt.ueberschrift1, text: 'Lobby Hotel'),
      TextBlock(
        id: 'r2',
        art: BlockArt.absatz,
        text:
            'Ankommen soll sich anfühlen wie in einem Wohnzimmer: warmes '
            'Licht, weiche Materialien, keine Theke als Barriere.',
        marken: [Marke(MarkenArt.fett, 28, 51)],
      ),
      TextBlock(id: 'r3', art: BlockArt.ueberschrift2, text: 'Materialien'),
      TextBlock(id: 'r4', art: BlockArt.punkt, text: 'Eiche geölt'),
      TextBlock(id: 'r5', art: BlockArt.punkt, text: 'Terrazzo, hell'),
      TextBlock(id: 'r6', art: BlockArt.punkt, text: 'Bouclé für Sitzinseln'),
      TextBlock(
        id: 'r7',
        art: BlockArt.zitat,
        text: 'Weniger Möbel, dafür bessere.',
      ),
      TextBlock(id: 'r8', art: BlockArt.ueberschrift2, text: 'Offen'),
      TextBlock(
        id: 'r9',
        art: BlockArt.checkbox,
        text: 'Leuchten-Hersteller anfragen',
      ),
      TextBlock(
        id: 'r10',
        art: BlockArt.checkbox,
        text: 'Muster Terrazzo bestellen',
        erledigt: true,
      ),
      TextBlock(id: 'r11', art: BlockArt.absatz),
    ]),
    basis: null,
  );

  // --- Baukonstruktion -----------------------------------------------------
  final bk = await daten.neuesProjekt(uni.id, 'Baukonstruktion', farbe: 2);
  final vorlesung = await daten.neueSeite(bk.id, SeitenArt.text, 'Vorlesung 3');
  await daten.neueRegel(bk.id, stichworte: ['Baukon']);
  final detail = await aufgabe(bk.id, 'Detail 1:5 nachzeichnen', faellig: 2);
  await aufgabe(bk.id, 'Skript Kapitel 4 lesen', geplant: 1);
  await daten.textSpeichern(
    vorlesung.id,
    TextDokument([
      const TextBlock(
        id: 'v1',
        art: BlockArt.ueberschrift1,
        text: 'Wandaufbauten im Bestand',
      ),
      const TextBlock(
        id: 'v2',
        art: BlockArt.absatz,
        text:
            'Innendämmung ist im Bestand oft die einzige Möglichkeit, wenn '
            'die Fassade erhalten bleiben soll. Entscheidend ist der '
            'Tauwasserschutz.',
        marken: [Marke(MarkenArt.fett, 118, 133)],
      ),
      const TextBlock(id: 'v3', art: BlockArt.ueberschrift2, text: 'Systeme'),
      const TextBlock(
        id: 'v4',
        art: BlockArt.punkt,
        text: 'Kapillaraktive Platten (Kalziumsilikat)',
      ),
      const TextBlock(
        id: 'v5',
        art: BlockArt.punkt,
        text: 'Mit Dampfbremse, raumseitig',
      ),
      const TextBlock(
        id: 'v6',
        art: BlockArt.punkt,
        text: 'Fugen dicht anschließen',
        einzug: 1,
      ),
      const TextBlock(
        id: 'v7',
        art: BlockArt.ueberschrift2,
        text: 'Bis nächste Woche',
      ),
      TextBlock(
        id: 'v8',
        art: BlockArt.checkbox,
        text: 'Detail 1:5 nachzeichnen',
        aufgabeId: detail.id,
      ),
      const TextBlock(id: 'v9', art: BlockArt.absatz),
    ]),
    basis: null,
  );

  // --- Erry (App-Projekt) --------------------------------------------------
  final erry = await daten.neuesProjekt(apps.id, 'Erry', farbe: 5);
  await daten.neueSeite(erry.id, SeitenArt.text, 'Ideen');
  await aufgabe(erry.id, 'Board-Prototyp testen', faellig: 3);
  await aufgabe(erry.id, 'Icon entwerfen');

  // --- Gym -----------------------------------------------------------------
  final gym = await daten.neuesProjekt(leben.id, 'Gym', farbe: 4);
  await daten.neueSeite(gym.id, SeitenArt.text, 'Trainingsplan');
  await daten.neueRegel(gym.id, kalender: 'Privat', stichworte: ['Gym']);
  await aufgabe(gym.id, 'Trainingsplan anpassen', geplant: 0);

  // --- Termine (wie aus dem Apple Kalender gespiegelt) ---------------------
  Termin termin(
    String id,
    String titel,
    DateTime start,
    Duration dauer, {
    String ort = '',
    String kalender = 'Uni',
    bool ganztaegig = false,
  }) => Termin(
    id: 'beispiel-$id',
    titel: titel,
    start: start,
    ende: start.add(dauer),
    ort: ort,
    kalender: kalender,
    ganztaegig: ganztaegig,
  );
  const h = Duration(hours: 1);
  await daten.termineSpiegeln(
    [
      termin('1', 'Baukon Vorlesung', um(0, 8, 15), h * 1.5, ort: 'Hörsaal 2'),
      termin('2', 'Korrektur Entwerfen', um(0, 14), h * 2, ort: 'Atelier'),
      termin('3', 'Gym', um(0, 19), h * 1.5, kalender: 'Privat'),
      termin('4', 'Entwerfen Plenum', um(1, 10), h * 2),
      termin('5', 'Baukon Übung', um(2, 12), h * 1.5, ort: 'Raum 104'),
      termin(
        '6',
        'Geburtstag Lea',
        um(3, 0),
        h * 24,
        kalender: 'Privat',
        ganztaegig: true,
      ),
      termin('7', 'Gym', um(4, 18), h * 1.5, kalender: 'Privat'),
      termin('8', 'Korrektur Entwerfen', um(7, 14), h * 2, ort: 'Atelier'),
      termin('9', 'Zwischenpräsentation Entwerfen', um(10, 9), h * 4),
    ],
    von: heute,
    bis: heute.add(const Duration(days: 56)),
  );
}
