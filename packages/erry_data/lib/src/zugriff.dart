import 'package:drift/drift.dart';
import 'package:erry_core/erry_core.dart';

import 'datenbank.dart';

/// Zugriffsschicht: der einzige Weg, wie die App Daten liest und schreibt.
///
/// Die Oberfläche spricht nie direkt mit der Datenbank. So kann in Schritt 2
/// jede Änderung an genau einer Stelle für den Sync protokolliert werden.
class ErryDaten {
  ErryDaten(this.db, {DateTime Function()? uhr}) : _uhr = uhr ?? DateTime.now;

  final ErryDatenbank db;
  final DateTime Function() _uhr;

  // ---------------------------------------------------------------------
  // Lesen (als Streams, damit die Oberfläche bei Änderungen mitläuft)
  // ---------------------------------------------------------------------

  Stream<List<Bereich>> bereiche() =>
      (db.select(db.bereiche)
            ..where((t) => t.geloeschtAm.isNull())
            ..orderBy([(t) => OrderingTerm(expression: t.reihenfolge)]))
          .watch()
          .map((z) => z.map(_bereich).toList());

  Stream<List<Projekt>> projekte({String? bereichId}) {
    final q = db.select(db.projekte)
      ..where((t) => t.geloeschtAm.isNull())
      ..orderBy([(t) => OrderingTerm(expression: t.reihenfolge)]);
    if (bereichId != null) q.where((t) => t.bereichId.equals(bereichId));
    return q.watch().map((z) => z.map(_projekt).toList());
  }

  Stream<List<Seite>> seiten(String projektId) =>
      (db.select(db.seiten)
            ..where(
              (t) => t.projektId.equals(projektId) & t.geloeschtAm.isNull(),
            )
            ..orderBy([(t) => OrderingTerm(expression: t.reihenfolge)]))
          .watch()
          .map((z) => z.map(_seite).toList());

  /// Alle Aufgaben eines Projekts (ohne Papierkorb), für einen [AufgabenBaum].
  Stream<List<Aufgabe>> aufgaben(String projektId) =>
      (db.select(db.aufgaben)
            ..where(
              (t) => t.projektId.equals(projektId) & t.geloeschtAm.isNull(),
            )
            ..orderBy([(t) => OrderingTerm(expression: t.reihenfolge)]))
          .watch()
          .map((z) => z.map(_aufgabe).toList());

  Stream<List<KalenderRegel>> kalenderRegeln() =>
      (db.select(db.kalenderRegeln)..where((t) => t.geloeschtAm.isNull()))
          .watch()
          .map((z) => z.map(_regel).toList());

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

  Future<void> speichernBereich(Bereich b) => db
      .into(db.bereiche)
      .insertOnConflictUpdate(
        BereicheCompanion.insert(
          id: b.id,
          name: b.name,
          reihenfolge: b.reihenfolge,
          geloeschtAm: Value(b.geloeschtAm),
        ),
      );

  Future<void> speichernProjekt(Projekt p) => db
      .into(db.projekte)
      .insertOnConflictUpdate(
        ProjekteCompanion.insert(
          id: p.id,
          bereichId: p.bereichId,
          name: p.name,
          farbe: p.farbe,
          reihenfolge: p.reihenfolge,
          zieldatum: Value(p.zieldatum),
          geloeschtAm: Value(p.geloeschtAm),
        ),
      );

  Future<void> speichernSeite(Seite s) => db
      .into(db.seiten)
      .insertOnConflictUpdate(
        SeitenCompanion.insert(
          id: s.id,
          projektId: s.projektId,
          art: s.art,
          titel: s.titel,
          reihenfolge: s.reihenfolge,
          geloeschtAm: Value(s.geloeschtAm),
        ),
      );

  Future<void> speichernAufgabe(Aufgabe a) => db
      .into(db.aufgaben)
      .insertOnConflictUpdate(
        AufgabenCompanion.insert(
          id: a.id,
          projektId: a.projektId,
          elternId: Value(a.elternId),
          titel: a.titel,
          notiz: Value(a.notiz),
          faelligAm: Value(a.faelligAm),
          geplantFuer: Value(a.geplantFuer),
          erledigtAm: Value(a.erledigtAm),
          reihenfolge: a.reihenfolge,
          geloeschtAm: Value(a.geloeschtAm),
        ),
      );

  Future<void> speichernRegel(KalenderRegel r) => db
      .into(db.kalenderRegeln)
      .insertOnConflictUpdate(
        KalenderRegelnCompanion.insert(
          id: r.id,
          projektId: r.projektId,
          kalender: Value(r.kalender),
          stichworte: Value(r.stichworte),
          geloeschtAm: Value(r.geloeschtAm),
        ),
      );

  // ---------------------------------------------------------------------
  // Papierkorb (KONZEPT.md, 9): nie endgültig löschen
  // ---------------------------------------------------------------------

  /// Legt ein Projekt samt Seiten und Aufgaben in den Papierkorb.
  Future<void> projektInPapierkorb(String id) => db.transaction(() async {
    final jetzt = _uhr();
    await (db.update(db.projekte)..where((t) => t.id.equals(id))).write(
      ProjekteCompanion(geloeschtAm: Value(jetzt)),
    );
    await (db.update(db.seiten)
          ..where((t) => t.projektId.equals(id) & t.geloeschtAm.isNull()))
        .write(SeitenCompanion(geloeschtAm: Value(jetzt)));
    await (db.update(db.aufgaben)
          ..where((t) => t.projektId.equals(id) & t.geloeschtAm.isNull()))
        .write(AufgabenCompanion(geloeschtAm: Value(jetzt)));
  });

  /// Holt ein Projekt zurück – mit genau den Teilen, die mit ihm gelöscht
  /// wurden (gleicher Zeitpunkt), nicht mit früher einzeln Gelöschtem.
  Future<void> projektWiederherstellen(String id) => db.transaction(() async {
    final p = await (db.select(
      db.projekte,
    )..where((t) => t.id.equals(id))).getSingle();
    final wann = p.geloeschtAm;
    if (wann == null) return;
    await (db.update(db.projekte)..where((t) => t.id.equals(id))).write(
      const ProjekteCompanion(geloeschtAm: Value(null)),
    );
    await (db.update(db.seiten)
          ..where((t) => t.projektId.equals(id) & t.geloeschtAm.equals(wann)))
        .write(const SeitenCompanion(geloeschtAm: Value(null)));
    await (db.update(db.aufgaben)
          ..where((t) => t.projektId.equals(id) & t.geloeschtAm.equals(wann)))
        .write(const AufgabenCompanion(geloeschtAm: Value(null)));
  });

  /// Legt eine Aufgabe mit allen Unteraufgaben in den Papierkorb.
  Future<void> aufgabeInPapierkorb(String id) => db.transaction(() async {
    final jetzt = _uhr();
    final ids = await _unterbaum(id);
    await (db.update(db.aufgaben)
          ..where((t) => t.id.isIn(ids) & t.geloeschtAm.isNull()))
        .write(AufgabenCompanion(geloeschtAm: Value(jetzt)));
  });

  Future<void> aufgabeWiederherstellen(String id) => db.transaction(() async {
    final a = await (db.select(
      db.aufgaben,
    )..where((t) => t.id.equals(id))).getSingle();
    final wann = a.geloeschtAm;
    if (wann == null) return;
    final ids = await _unterbaum(id);
    await (db.update(db.aufgaben)
          ..where((t) => t.id.isIn(ids) & t.geloeschtAm.equals(wann)))
        .write(const AufgabenCompanion(geloeschtAm: Value(null)));
  });

  Future<List<String>> _unterbaum(String id) async {
    final alle = <String>[id];
    var offen = [id];
    while (offen.isNotEmpty) {
      final kinder = await (db.select(
        db.aufgaben,
      )..where((t) => t.elternId.isIn(offen))).map((z) => z.id).get();
      alle.addAll(kinder);
      offen = kinder;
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
    final liste = <Papierkorbfaehig>[
      ...projekte,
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
    geloeschtAm: z.geloeschtAm,
  );
}
