import 'dart:convert';
import 'dart:io';

import 'package:drift/drift.dart';
import 'package:erry_core/erry_core.dart';

import 'datenbank.dart';
import 'dateien.dart';
import 'sync/hlc.dart';
import 'sync/kodierung.dart';
import 'sync/motor.dart';

/// Inhalt einer Text-Seite samt Fassung, von der aus bearbeitet wird.
class TextStand {
  const TextStand({
    required this.dokument,
    required this.fassung,
    this.konflikte = const [],
  });

  final TextDokument dokument;

  /// Kennung der Fassung; beim nächsten Speichern als Basis mitgeben.
  final String fassung;

  /// Parallel auf einem anderen Gerät entstandene Fassungen, die verloren
  /// haben. Sie bleiben erhalten (Grundregel: nichts still überschreiben).
  final List<TextDokument> konflikte;
}

/// Was ein Suchtreffer ist.
/// [eingang]: offener Eintrag im Eingang (PHASE-3.md, Schritt 6), ohne
/// Projekt.
enum TrefferArt { projekt, seite, aufgabe, eingang }

/// Ein Treffer der Volltextsuche.
class Treffer {
  const Treffer({
    required this.art,
    required this.id,
    required this.projektId,
    required this.titel,
    required this.ausschnitt,
  });

  final TrefferArt art;
  final String id;
  final String projektId;
  final String titel;

  /// Textstelle mit dem Fundwort zwischen [markeAn] und [markeAus];
  /// leer, wenn nur der Titel passt.
  final String ausschnitt;

  static const markeAn = '\u0001';
  static const markeAus = '\u0002';
}

/// Zugriffsschicht: der einzige Weg, wie die App Daten liest und schreibt.
///
/// Die Oberfläche spricht nie direkt mit der Datenbank. So kann in Schritt 2
/// jede Änderung an genau einer Stelle für den Sync protokolliert werden.
class ErryDaten {
  ErryDaten._(this.db, this.sync, this._uhr, this.dateien);

  /// Öffnet die Zugriffsschicht samt Sync-Motor. [dateiOrdner]: wo Bilder
  /// und andere Dateien auf diesem Gerät liegen (ohne: nur im Speicher
  /// eines Temp-Ordners, für Tests).
  static Future<ErryDaten> oeffnen(
    ErryDatenbank db, {
    DateTime Function()? uhr,
    String namensVorschlag = 'geraet',
    Directory? dateiOrdner,
  }) async {
    final u = uhr ?? DateTime.now;
    final motor = await SyncMotor.oeffnen(
      db,
      namensVorschlag: namensVorschlag,
      wanduhr: () => u().millisecondsSinceEpoch,
    );
    return ErryDaten._(
      db,
      motor,
      u,
      Dateien(
        dateiOrdner ?? Directory.systemTemp.createTempSync('erry_dateien'),
      ),
    );
  }

  /// Dateien nach Inhalt (Bilder, später PDFs), lokal und im Drive.
  final Dateien dateien;

  /// Legt eine Datei ab und gibt ihren Namen (Prüfsumme + Endung) zurück.
  Future<String> dateiAblegen(Uint8List inhalt, String endung) =>
      dateien.ablegen(inhalt, endung);

  /// Datei auf diesem Gerät (z. B. für Quick Look oder zum Öffnen in
  /// einem anderen Programm); nur lesen.
  Future<File?> dateiLokal(String name) => dateien.lokal(name);

  /// Inhalt einer Datei; fehlt sie hier, wird sie aus dem Drive geholt.
  Future<Uint8List?> dateiLesen(String name) => dateien.lesen(name);

  /// Dateien, auf die Elemente außerhalb des Papierkorbs, offene
  /// Einträge im Eingang und Text-Seiten (Bilder, Datei- und Link-Karten)
  /// zeigen.
  Future<Set<String>> benutzteDateien() async {
    final texte =
        (db.select(db.seiten)..where(
              (s) => s.art.equalsValue(SeitenArt.text) & s.geloeschtAm.isNull(),
            ))
            .map((s) => s.id);
    final q = db.selectOnly(db.elemente, distinct: true)
      ..addColumns([db.elemente.datei])
      ..where(db.elemente.datei.isNotNull() & db.elemente.geloeschtAm.isNull());
    final e = db.selectOnly(db.eingaenge, distinct: true)
      ..addColumns([db.eingaenge.datei])
      ..where(
        db.eingaenge.datei.isNotNull() &
            db.eingaenge.geloeschtAm.isNull() &
            db.eingaenge.einsortiertAm.isNull(),
      );
    return {
      for (final z in await q.get())
        if (z.read(db.elemente.datei) case final String d) d,
      for (final z in await e.get())
        if (z.read(db.eingaenge.datei) case final String d) d,
      for (final id in await texte.get())
        ...?(await textLesen(id))?.dokument.dateien,
    };
  }

  final ErryDatenbank db;

  /// Sync-Motor: jede Änderung hier wird automatisch protokolliert.
  final SyncMotor sync;
  final DateTime Function() _uhr;

  // ---------------------------------------------------------------------
  // Nur auf diesem Gerät (nicht synchronisiert): letzter Ort, Fenster usw.
  // ---------------------------------------------------------------------

  Future<String?> lokalLesen(String schluessel) async =>
      (await (db.select(db.syncWerte)
                ..where((t) => t.schluessel.equals('lokal.$schluessel')))
              .getSingleOrNull())
          ?.wert;

  Future<void> lokalSchreiben(String schluessel, String? wert) async {
    if (wert == null) {
      await (db.delete(
        db.syncWerte,
      )..where((t) => t.schluessel.equals('lokal.$schluessel'))).go();
      return;
    }
    await db
        .into(db.syncWerte)
        .insertOnConflictUpdate(
          SyncWerteCompanion.insert(
            schluessel: 'lokal.$schluessel',
            wert: wert,
          ),
        );
  }

  // ---------------------------------------------------------------------
  // Lesen (als Streams, damit die Oberfläche bei Änderungen mitläuft)
  // ---------------------------------------------------------------------

  Stream<List<Bereich>> bereiche() =>
      (db.select(db.bereiche)
            ..where((t) => t.geloeschtAm.isNull())
            ..orderBy([
              (t) => OrderingTerm(expression: t.reihenfolge),
              (t) => OrderingTerm(expression: t.id),
            ]))
          .watch()
          .map((z) => z.map(_bereich).toList());

  Stream<List<Projekt>> projekte({String? bereichId}) {
    final q = db.select(db.projekte)
      ..where((t) => t.geloeschtAm.isNull())
      ..orderBy([
        (t) => OrderingTerm(expression: t.reihenfolge),
        (t) => OrderingTerm(expression: t.id),
      ]);
    if (bereichId != null) q.where((t) => t.bereichId.equals(bereichId));
    return q.watch().map((z) => z.map(_projekt).toList());
  }

  Stream<List<Seite>> seiten(String projektId) =>
      (db.select(db.seiten)
            ..where(
              (t) => t.projektId.equals(projektId) & t.geloeschtAm.isNull(),
            )
            ..orderBy([
              (t) => OrderingTerm(expression: t.reihenfolge),
              (t) => OrderingTerm(expression: t.id),
            ]))
          .watch()
          .map((z) => z.map(_seite).toList());

  /// Alle Aufgaben eines Projekts (ohne Papierkorb), für einen [AufgabenBaum].
  Stream<List<Aufgabe>> aufgaben(String projektId) =>
      (db.select(db.aufgaben)
            ..where(
              (t) => t.projektId.equals(projektId) & t.geloeschtAm.isNull(),
            )
            ..orderBy([
              (t) => OrderingTerm(expression: t.reihenfolge),
              (t) => OrderingTerm(expression: t.id),
            ]))
          .watch()
          .map((z) => z.map(_aufgabe).toList());

  /// Elemente eines Boards (ohne Papierkorb), von unten nach oben.
  Stream<List<BoardElement>> elemente(String seiteId) =>
      (db.select(db.elemente)
            ..where((t) => t.seiteId.equals(seiteId) & t.geloeschtAm.isNull())
            ..orderBy([
              (t) => OrderingTerm(expression: t.reihenfolge),
              (t) => OrderingTerm(expression: t.id),
            ]))
          .watch()
          .map((z) => z.map(_element).toList());

  /// Reihenfolge-Schlüssel ganz oben auf einem Board (für neue Elemente).
  Future<String> elementReihenfolgeOben(String seiteId) => reihenfolgeAmEnde(
    db.elemente,
    (t) => t.seiteId.equals(seiteId),
    (t) => t.reihenfolge,
  );

  /// Wendet eine Board-Operation an (PHASE-2.md, Schritt 1): jedes geänderte
  /// Feld geht einzeln in den Sync. Alles in einer Transaktion, damit eine
  /// verschobene Auswahl nie halb gespeichert ist.
  Future<void> boardAnwenden(BoardOperation op) => db.transaction(() async {
    for (final a in op.aenderungen) {
      await sync.setzen(a.tabelle, a.id, a.nachher);
    }
  });

  /// Alle Standards für neue Board-Elemente (KONZEPT.md, 6).
  Stream<List<BoardStandard>> standards() => db
      .select(db.standards)
      .watch()
      .map(
        (z) => [
          for (final x in z)
            BoardStandard(
              art: ElementArt.values.asNameMap()[x.art] ?? ElementArt.text,
              projektId: x.projektId,
              stil: x.stil,
            ),
        ],
      );

  /// Stil für ein neues Element der Art [art] im Projekt [projektId]: der
  /// App-Standard, darüber der des Projekts.
  Future<Map<String, Object?>> standardStil(
    ElementArt art,
    String? projektId,
  ) async {
    Future<Map<String, Object?>> von(String id) async =>
        (await (db.select(
          db.standards,
        )..where((t) => t.id.equals(id))).getSingleOrNull())?.stil ??
        const {};
    return {
      ...await von(BoardStandard.idFuer(art, null)),
      if (projektId != null) ...await von(BoardStandard.idFuer(art, projektId)),
    };
  }

  /// Legt den Standard [neu] fest und ersetzt den bisherigen ganz: Werte,
  /// die [neu] nicht mehr hat, werden geleert (einzeln im Sync).
  Future<void> standardSetzen(BoardStandard neu) => db.transaction(() async {
    final alt = await (db.select(
      db.standards,
    )..where((t) => t.id.equals(neu.id))).getSingleOrNull();
    await sync.setzen(Kodierung.standard, neu.id, {
      ...neu.felder,
      for (final k in alt?.stil.keys ?? const <String>[])
        if (!neu.stil.containsKey(k)) 's.$k': null,
    });
  });

  /// Alle benannten Stile, auch gelöschte: Elemente, die einen gelöschten
  /// Stil nutzen, behalten so ihr Aussehen (PHASE-4.md, Schritt 6).
  Stream<List<BenannterStil>> stile() => db
      .select(db.stile)
      .watch()
      .map(
        (z) => [
          for (final x in z)
            BenannterStil(
              id: x.id,
              name: x.name,
              projektId: x.projektId,
              stil: x.stil,
              geloeschtAm: x.geloeschtAm,
            ),
        ],
      );

  /// Speichert [neu] und ersetzt die Werte des Stils ganz (wie bei den
  /// Standards).
  Future<void> stilSetzen(BenannterStil neu) => db.transaction(() async {
    final alt = await (db.select(
      db.stile,
    )..where((t) => t.id.equals(neu.id))).getSingleOrNull();
    await sync.setzen(Kodierung.stil, neu.id, {
      ...neu.felder,
      for (final k in alt?.stil.keys ?? const <String>[])
        if (!neu.stil.containsKey(k)) 's.$k': null,
    });
  });

  /// Stil in den Papierkorb (Elemente behalten ihr Aussehen).
  Future<void> stilLoeschen(String id) => sync.setzen(Kodierung.stil, id, {
    'geloeschtAm': DateTime.now().toIso8601String(),
  });

  /// Alle Aufgaben aller Projekte (ohne Papierkorb), für „Heute“.
  Stream<List<Aufgabe>> alleAufgaben() =>
      (db.select(db.aufgaben)
            ..where((t) => t.geloeschtAm.isNull())
            ..orderBy([
              (t) => OrderingTerm(expression: t.reihenfolge),
              (t) => OrderingTerm(expression: t.id),
            ]))
          .watch()
          .map((z) => z.map(_aufgabe).toList());

  Stream<List<KalenderRegel>> kalenderRegeln() =>
      (db.select(db.kalenderRegeln)..where((t) => t.geloeschtAm.isNull()))
          .watch()
          .map((z) => z.map(_regel).toList());

  /// Termine, die (teilweise) zwischen [von] und [bis] liegen, nach Beginn.
  Stream<List<Termin>> termine({
    required DateTime von,
    required DateTime bis,
  }) =>
      (db.select(db.termine)
            ..where(
              (t) =>
                  t.geloeschtAm.isNull() &
                  t.start.isSmallerThanValue(bis) &
                  t.ende.isBiggerThanValue(von),
            )
            ..orderBy([(t) => OrderingTerm(expression: t.start)]))
          .watch()
          .map((z) => z.map(_termin).toList());

  /// Schlüssel für ein neues Element am Ende einer Liste.
  Future<String> reihenfolgeAmEnde<T extends Table, D>(
    TableInfo<T, D> tabelle,
    Expression<bool> Function(T) filter,
    GeneratedColumn<String> Function(T) spalte,
  ) async {
    final maxAusdruck = spalte(tabelle.asDslTable).max();
    final q = db.selectOnly(tabelle)
      ..addColumns([maxAusdruck])
      ..where(filter(tabelle.asDslTable));
    final letzter = await q.map((r) => r.read(maxAusdruck)).getSingleOrNull();
    return zwischen(letzter, null);
  }

  // ---------------------------------------------------------------------
  // Schreiben
  // ---------------------------------------------------------------------

  Future<Bereich> neuerBereich(String name) async {
    final b = Bereich(
      id: neueId(),
      name: name,
      reihenfolge: await reihenfolgeAmEnde(
        db.bereiche,
        (t) => t.geloeschtAm.isNull(),
        (t) => t.reihenfolge,
      ),
    );
    await speichernBereich(b);
    return b;
  }

  Future<Projekt> neuesProjekt(
    String bereichId,
    String name, {
    int farbe = 0,
  }) async {
    final p = Projekt(
      id: neueId(),
      bereichId: bereichId,
      name: name,
      farbe: farbe,
      reihenfolge: await reihenfolgeAmEnde(
        db.projekte,
        (t) => t.bereichId.equals(bereichId),
        (t) => t.reihenfolge,
      ),
    );
    await speichernProjekt(p);
    return p;
  }

  Future<Seite> neueSeite(String projektId, SeitenArt art, String titel) async {
    final s = Seite(
      id: neueId(),
      projektId: projektId,
      art: art,
      titel: titel,
      reihenfolge: await reihenfolgeAmEnde(
        db.seiten,
        (t) => t.projektId.equals(projektId),
        (t) => t.reihenfolge,
      ),
    );
    await speichernSeite(s);
    return s;
  }

  Future<Aufgabe> neueAufgabe(
    String projektId,
    String titel, {
    String? elternId,
  }) async {
    final a = Aufgabe(
      id: neueId(),
      projektId: projektId,
      elternId: elternId,
      titel: titel,
      reihenfolge: await reihenfolgeAmEnde(
        db.aufgaben,
        (t) =>
            t.projektId.equals(projektId) &
            (elternId == null
                ? t.elternId.isNull()
                : t.elternId.equals(elternId)),
        (t) => t.reihenfolge,
      ),
    );
    await speichernAufgabe(a);
    return a;
  }

  Future<void> speichernBereich(Bereich b) => db.transaction(
    () => sync.setzen(Kodierung.bereich, b.id, Kodierung.vonBereich(b)),
  );

  Future<void> speichernProjekt(Projekt p) => db.transaction(
    () => sync.setzen(Kodierung.projekt, p.id, Kodierung.vonProjekt(p)),
  );

  Future<void> speichernSeite(Seite s) => db.transaction(
    () => sync.setzen(Kodierung.seite, s.id, Kodierung.vonSeite(s)),
  );

  Future<void> speichernAufgabe(Aufgabe a) => db.transaction(
    () => sync.setzen(Kodierung.aufgabe, a.id, Kodierung.vonAufgabe(a)),
  );

  Future<void> speichernRegel(KalenderRegel r) => db.transaction(
    () => sync.setzen(Kodierung.regel, r.id, Kodierung.vonRegel(r)),
  );

  // ---------------------------------------------------------------------
  // Eingang (KONZEPT.md, 4; PHASE-3.md, Schritt 3)
  // ---------------------------------------------------------------------

  /// Offene Einträge im Eingang, das Neueste zuerst.
  Stream<List<EingangEintrag>> eingang() =>
      (db.select(db.eingaenge)
            ..where((t) => t.geloeschtAm.isNull() & t.einsortiertAm.isNull())
            ..orderBy([
              (t) => OrderingTerm.desc(t.erstelltAm),
              (t) => OrderingTerm(expression: t.id),
            ]))
          .watch()
          .map((z) => z.map(_eingang).toList());

  /// Legt etwas in den Eingang.
  Future<EingangEintrag> eingangHinzufuegen({
    required EingangArt art,
    required String inhalt,
    String? datei,
    Map<String, Object?> angaben = const {},
  }) async {
    final e = EingangEintrag(
      id: neueId(),
      art: art,
      inhalt: inhalt,
      datei: datei,
      angaben: angaben,
      erstelltAm: _uhr(),
    );
    await sync.setzen(Kodierung.eingang, e.id, e.felder);
    return e;
  }

  /// Ändert einzelne Felder eines Eintrags (`notiz`, `a.titel`, `datei` …).
  Future<void> eingangAendern(String id, Map<String, Object?> felder) =>
      sync.setzen(Kodierung.eingang, id, felder);

  Future<void> eingangInPapierkorb(String id) =>
      eingangAendern(id, {'geloeschtAm': _uhr().toIso8601String()});

  Future<void> eingangWiederherstellen(String id) =>
      eingangAendern(id, {'geloeschtAm': null});

  // ---------------------------------------------------------------------
  // Papierkorb (KONZEPT.md, 9): nie endgültig löschen
  // ---------------------------------------------------------------------

  /// Volltextsuche über Projekte, Seiten (Titel und Text) und Aufgaben
  /// (PHASE-1.md, Schritt 8). Jedes Wort muss vorkommen, auch als Anfang
  /// („möbel“ findet „Möbelentwurf“), ohne Rücksicht auf Akzente und
  /// Groß-/Kleinschreibung.
  Future<List<Treffer>> suchen(String eingabe, {int anzahl = 30}) async {
    final woerter = eingabe
        .split(RegExp(r'[\s\p{P}]+', unicode: true))
        .where((w) => w.isNotEmpty)
        .map((w) => '"${w.replaceAll('"', '""')}"*');
    if (woerter.isEmpty) return const [];
    final zeilen = await db.suchtreffer(woerter.join(' '), anzahl).get();
    return [
      for (final z in zeilen)
        if (TrefferArt.values.asNameMap()[z.art] case final art?)
          Treffer(
            art: art,
            id: z.eintrag,
            projektId: z.projekt,
            titel: z.titel,
            ausschnitt: z.ausschnitt ?? '',
          ),
    ];
  }

  /// Sicherung als JSON (PHASE-1.md, Schritt 10): oben ein lesbarer Teil
  /// (Projekte, Aufgaben, Text-Seiten als Markdown), damit nichts an Erry
  /// hängt, darunter der Gesamtstand zum Wiederherstellen.
  Future<String> sicherung() async {
    final lesbar = <Map<String, Object?>>[];
    for (final b in await bereiche().first) {
      final projekte = <Map<String, Object?>>[];
      for (final p in await _projekteIn(b.id)) {
        final baum = AufgabenBaum(await aufgaben(p.id).first);
        String liste(String? eltern, int tiefe) => [
          for (final a in baum.kinder(eltern)) ...[
            '${'  ' * tiefe}- [${a.erledigt ? 'x' : ' '}] ${a.titel}'
                '${a.faelligAm == null ? '' : ' (fällig ${_tag(a.faelligAm!)})'}',
            if (baum.kinder(a.id).isNotEmpty) liste(a.id, tiefe + 1),
          ],
        ].join('\n');
        projekte.add({
          'name': p.name,
          if (p.zieldatum != null) 'abgabe': _tag(p.zieldatum!),
          'aufgaben': liste(null, 0),
          'seiten': [
            for (final s in await seiten(p.id).first)
              {
                'titel': s.titel,
                'art': s.art.name,
                if (s.art == SeitenArt.text)
                  'text': (await textLesen(s.id))?.dokument.markdown ?? '',
              },
          ],
        });
      }
      lesbar.add({'bereich': b.name, 'projekte': projekte});
    }
    return const JsonEncoder.withIndent('  ').convert({
      'erry': 'Sicherung',
      'version': 1,
      'erstellt': _uhr().toIso8601String(),
      'schema': db.schemaVersion,
      'lesbar': lesbar,
      'stand': await sync.gesamtstand(),
    });
  }

  /// Spielt eine Sicherung ein: Fehlendes kommt zurück, neuere Änderungen
  /// bleiben (pro Feld gewinnt das Neuere). Gibt die Zahl der Einträge
  /// zurück.
  Future<int> sicherungEinspielen(String json) async {
    final j = jsonDecode(json) as Map<String, dynamic>;
    if (j['erry'] != 'Sicherung') {
      throw const FormatException('Keine Erry-Sicherung');
    }
    return sync.gesamtstandEinspielen(j['stand'] as Map<String, dynamic>);
  }

  Future<List<Projekt>> _projekteIn(String bereichId) =>
      projekte(bereichId: bereichId).first;

  static String _tag(DateTime d) =>
      '${d.year}-${d.month.toString().padLeft(2, '0')}-'
      '${d.day.toString().padLeft(2, '0')}';

  /// Neue Kalender-Regel für ein Projekt.
  Future<KalenderRegel> neueRegel(
    String projektId, {
    String? kalender,
    List<String> stichworte = const [],
  }) async {
    final r = KalenderRegel(
      id: neueId(),
      projektId: projektId,
      kalender: kalender,
      stichworte: stichworte,
    );
    await speichernRegel(r);
    return r;
  }

  /// Ordnet einen Termin von Hand einem Projekt zu (`null` = Zuordnung von
  /// Hand lösen; dann gelten wieder die Regeln).
  Future<void> terminZuordnen(String terminId, String? projektId) =>
      db.transaction(() async {
        final alt =
            await (db.select(db.kalenderRegeln)..where(
                  (t) => t.terminId.equals(terminId) & t.geloeschtAm.isNull(),
                ))
                .get();
        for (final z in alt) {
          final r = _regel(z);
          await speichernRegel(r.kopie(geloeschtAm: _uhr()));
        }
        if (projektId != null) {
          await speichernRegel(
            KalenderRegel(
              id: neueId(),
              projektId: projektId,
              terminId: terminId,
            ),
          );
        }
      });

  /// Spiegelt die Termine aus dem Apple Kalender für den Zeitraum [von] bis
  /// [bis] in den Sync (KONZEPT.md, 8). Geschrieben wird nur Geändertes;
  /// was im Zeitraum nicht mehr im Kalender steht, wird als entfallen
  /// markiert.
  Future<int> termineSpiegeln(
    List<Termin> aktuell, {
    required DateTime von,
    required DateTime bis,
  }) => db.transaction(() async {
    final bisher = {
      for (final z
          in await (db.select(db.termine)..where(
                (t) =>
                    t.start.isSmallerThanValue(bis) &
                    t.ende.isBiggerThanValue(von),
              ))
              .get())
        z.id: _termin(z),
    };
    var geschrieben = 0;
    final ids = <String>{};
    for (final t in aktuell) {
      ids.add(t.id);
      final b = bisher[t.id];
      if (b != null && b.gleich(t)) continue;
      await sync.setzen(Kodierung.termin, t.id, Kodierung.vonTermin(t));
      geschrieben++;
    }
    for (final b in bisher.values) {
      if (ids.contains(b.id) || b.geloeschtAm != null) continue;
      await sync.setzen(Kodierung.termin, b.id, {
        'geloeschtAm': _uhr().toIso8601String(),
      });
      geschrieben++;
    }
    return geschrieben;
  });

  /// Aktueller Inhalt einer Text-Seite; `null`, solange noch nie
  /// gespeichert wurde.
  Future<TextStand?> textLesen(String seiteId) async {
    final k = await sync.dokumentKoepfe(Kodierung.seite, seiteId);
    if (k.isEmpty) return null;
    return TextStand(
      dokument: TextDokument.lesen(k.first.wert),
      fassung: k.first.hlc,
      konflikte: [for (final f in k.skip(1)) TextDokument.lesen(f.wert)],
    );
  }

  /// Speichert den Inhalt einer Text-Seite. [basis] ist die Fassung, von der
  /// aus bearbeitet wurde (siehe [TextStand.fassung]). Gibt die neue
  /// Fassung zurück.
  Future<String> textSpeichern(
    String seiteId,
    TextDokument dokument, {
    required String? basis,
  }) => sync.dokumentSpeichern(
    Kodierung.seite,
    seiteId,
    dokument.kodieren(),
    basis: basis ?? Hlc.null_.toString(),
  );

  /// Meldet sich, wenn sich der Inhalt einer Text-Seite ändert.
  Stream<void> textBeobachten(String seiteId) =>
      sync.dokumentBeobachten(Kodierung.seite, seiteId);

  /// Legt ein Projekt samt Seiten und Aufgaben in den Papierkorb.
  Future<void> projektInPapierkorb(String id) => db.transaction(() async {
    final jetzt = _uhr();
    final p = await _projektZeile(id);
    await _setzenP(p.kopie(geloeschtAm: jetzt));
    for (final s in await _seitenZeilen(id, nurAktive: true)) {
      await sync.setzen(
        Kodierung.seite,
        s.id,
        Kodierung.vonSeite(s.kopie(geloeschtAm: jetzt)),
      );
    }
    for (final a in await _aufgabenZeilen(id, nurAktive: true)) {
      await sync.setzen(
        Kodierung.aufgabe,
        a.id,
        Kodierung.vonAufgabe(a.kopie(geloeschtAm: jetzt)),
      );
    }
  });

  /// Holt ein Projekt zurück – mit genau den Teilen, die mit ihm gelöscht
  /// wurden (gleicher Zeitpunkt), nicht mit früher einzeln Gelöschtem.
  Future<void> projektWiederherstellen(String id) => db.transaction(() async {
    final p = await _projektZeile(id);
    final wann = p.geloeschtAm;
    if (wann == null) return;
    await sync.setzen(Kodierung.projekt, id, {'geloeschtAm': null});
    for (final s in await _seitenZeilen(id, nurAktive: false)) {
      if (s.geloeschtAm == wann) {
        await sync.setzen(Kodierung.seite, s.id, {'geloeschtAm': null});
      }
    }
    for (final a in await _aufgabenZeilen(id, nurAktive: false)) {
      if (a.geloeschtAm == wann) {
        await sync.setzen(Kodierung.aufgabe, a.id, {'geloeschtAm': null});
      }
    }
  });

  /// Legt eine Aufgabe mit allen Unteraufgaben in den Papierkorb.
  Future<void> aufgabeInPapierkorb(String id) => db.transaction(() async {
    final jetzt = _uhr().toIso8601String();
    for (final a in await _unterbaum(id)) {
      if (a.geloeschtAm == null) {
        await sync.setzen(Kodierung.aufgabe, a.id, {'geloeschtAm': jetzt});
      }
    }
  });

  Future<void> aufgabeWiederherstellen(String id) => db.transaction(() async {
    final baum = await _unterbaum(id);
    final wann = baum.first.geloeschtAm;
    if (wann == null) return;
    for (final a in baum) {
      if (a.geloeschtAm == wann) {
        await sync.setzen(Kodierung.aufgabe, a.id, {'geloeschtAm': null});
      }
    }
  });

  /// Legt eine einzelne Seite in den Papierkorb (ihr Inhalt bleibt erhalten).
  Future<void> seiteInPapierkorb(String id) => db.transaction(
    () => sync.setzen(Kodierung.seite, id, {
      'geloeschtAm': _uhr().toIso8601String(),
    }),
  );

  Future<void> seiteWiederherstellen(String id) => db.transaction(
    () => sync.setzen(Kodierung.seite, id, {'geloeschtAm': null}),
  );

  Future<void> _setzenP(Projekt p) =>
      sync.setzen(Kodierung.projekt, p.id, Kodierung.vonProjekt(p));

  Future<Projekt> _projektZeile(String id) async => _projekt(
    await (db.select(db.projekte)..where((t) => t.id.equals(id))).getSingle(),
  );

  Future<List<Seite>> _seitenZeilen(
    String projektId, {
    required bool nurAktive,
  }) async {
    final q = db.select(db.seiten)..where((t) => t.projektId.equals(projektId));
    if (nurAktive) q.where((t) => t.geloeschtAm.isNull());
    return (await q.get()).map(_seite).toList();
  }

  Future<List<Aufgabe>> _aufgabenZeilen(
    String projektId, {
    required bool nurAktive,
  }) async {
    final q = db.select(db.aufgaben)
      ..where((t) => t.projektId.equals(projektId));
    if (nurAktive) q.where((t) => t.geloeschtAm.isNull());
    return (await q.get()).map(_aufgabe).toList();
  }

  /// Aufgabe samt allen Unteraufgaben, die Aufgabe selbst zuerst.
  Future<List<Aufgabe>> _unterbaum(String id) async {
    final start = _aufgabe(
      await (db.select(db.aufgaben)..where((t) => t.id.equals(id))).getSingle(),
    );
    final alle = <Aufgabe>[start];
    var offen = [id];
    while (offen.isNotEmpty) {
      final kinder = await (db.select(
        db.aufgaben,
      )..where((t) => t.elternId.isIn(offen))).map(_aufgabe).get();
      alle.addAll(kinder);
      offen = [for (final k in kinder) k.id];
    }
    return alle;
  }

  /// Was im Papierkorb noch zu sehen ist (30 Tage), neueste zuerst.
  Future<List<Papierkorbfaehig>> papierkorb() async {
    final grenze = _uhr().subtract(papierkorbDauer);
    final projekte =
        await (db.select(db.projekte)
              ..where((t) => t.geloeschtAm.isBiggerThanValue(grenze)))
            .map(_projekt)
            .get();
    final geloeschteProjekte = {for (final p in projekte) p.id};
    // Aufgaben nur einzeln zeigen, wenn nicht ihr ganzes Projekt gelöscht ist.
    final aufgaben =
        await (db.select(db.aufgaben)
              ..where((t) => t.geloeschtAm.isBiggerThanValue(grenze)))
            .map(_aufgabe)
            .get();
    final seiten = await (db.select(
      db.seiten,
    )..where((t) => t.geloeschtAm.isBiggerThanValue(grenze))).map(_seite).get();
    final eingang =
        await (db.select(db.eingaenge)
              ..where((t) => t.geloeschtAm.isBiggerThanValue(grenze)))
            .map(_eingang)
            .get();
    final liste = <Papierkorbfaehig>[
      ...projekte,
      ...eingang,
      ...seiten.where((s) => !geloeschteProjekte.contains(s.projektId)),
      ...aufgaben.where((a) => !geloeschteProjekte.contains(a.projektId)),
    ]..sort((a, b) => b.geloeschtAm!.compareTo(a.geloeschtAm!));
    return liste;
  }

  // ---------------------------------------------------------------------
  // Umwandlung Zeile → Modell
  // ---------------------------------------------------------------------

  Bereich _bereich(BereichZeile z) => Bereich(
    id: z.id,
    name: z.name,
    reihenfolge: z.reihenfolge,
    geloeschtAm: z.geloeschtAm,
  );

  Projekt _projekt(ProjektZeile z) => Projekt(
    id: z.id,
    bereichId: z.bereichId,
    name: z.name,
    farbe: z.farbe,
    reihenfolge: z.reihenfolge,
    zieldatum: z.zieldatum,
    geloeschtAm: z.geloeschtAm,
  );

  Seite _seite(SeiteZeile z) => Seite(
    id: z.id,
    projektId: z.projektId,
    art: z.art,
    titel: z.titel,
    reihenfolge: z.reihenfolge,
    geloeschtAm: z.geloeschtAm,
  );

  Aufgabe _aufgabe(AufgabeZeile z) => Aufgabe(
    id: z.id,
    projektId: z.projektId,
    elternId: z.elternId,
    titel: z.titel,
    notiz: z.notiz,
    faelligAm: z.faelligAm,
    geplantFuer: z.geplantFuer,
    erledigtAm: z.erledigtAm,
    reihenfolge: z.reihenfolge,
    geloeschtAm: z.geloeschtAm,
  );

  KalenderRegel _regel(KalenderRegelZeile z) => KalenderRegel(
    id: z.id,
    projektId: z.projektId,
    kalender: z.kalender,
    stichworte: z.stichworte,
    terminId: z.terminId,
    geloeschtAm: z.geloeschtAm,
  );

  BoardElement _element(ElementZeile z) => BoardElement(
    id: z.id,
    seiteId: z.seiteId,
    art: ElementArt.values.asNameMap()[z.art] ?? ElementArt.text,
    x: z.x,
    y: z.y,
    breite: z.breite,
    hoehe: z.hoehe,
    drehung: z.drehung,
    reihenfolge: z.reihenfolge,
    inhalt: z.inhalt,
    datei: z.datei,
    stil: z.stil,
    geloeschtAm: z.geloeschtAm,
    eltern: z.elternId,
    ebene: z.ebeneId,
    stilId: z.stilId,
  );

  EingangEintrag _eingang(EingangZeile z) => EingangEintrag(
    id: z.id,
    art: EingangArt.values.asNameMap()[z.art] ?? EingangArt.datei,
    inhalt: z.inhalt,
    datei: z.datei,
    notiz: z.notiz,
    angaben: z.angaben,
    erstelltAm: z.erstelltAm,
    einsortiertAm: z.einsortiertAm,
    geloeschtAm: z.geloeschtAm,
  );

  Termin _termin(TerminZeile z) => Termin(
    id: z.id,
    titel: z.titel,
    start: z.start,
    ende: z.ende,
    ganztaegig: z.ganztaegig,
    ort: z.ort,
    kalender: z.kalender,
    farbe: z.farbe,
    geloeschtAm: z.geloeschtAm,
  );
}
