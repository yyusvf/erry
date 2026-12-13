import 'package:drift/drift.dart';
import 'package:erry_core/erry_core.dart';

import '../datenbank.dart';
import 'kodierung.dart';

/// Schreibt einen Eintrag aus seinen Feldern in die Lese-Tabelle.
/// Unvollständige Einträge (Felder noch unterwegs) bleiben unsichtbar.
Future<void> zeileSchreiben(
  ErryDatenbank db,
  String tabelle,
  String id,
  Map<String, Object?> f,
) async {
  if (!Kodierung.vollstaendig(tabelle, f)) return;
  switch (tabelle) {
    case Kodierung.bereich:
      final b = Kodierung.zuBereich(id, f);
      await db
          .into(db.bereiche)
          .insertOnConflictUpdate(
            BereicheCompanion.insert(
              id: b.id,
              name: b.name,
              reihenfolge: b.reihenfolge,
              geloeschtAm: Value(b.geloeschtAm),
            ),
          );
    case Kodierung.projekt:
      final p = Kodierung.zuProjekt(id, f);
      await db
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
    case Kodierung.seite:
      final s = Kodierung.zuSeite(id, f);
      await db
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
    case Kodierung.aufgabe:
      final a = Kodierung.zuAufgabe(id, f);
      await db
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
    case Kodierung.regel:
      final r = Kodierung.zuRegel(id, f);
      await db
          .into(db.kalenderRegeln)
          .insertOnConflictUpdate(
            KalenderRegelnCompanion.insert(
              id: r.id,
              projektId: r.projektId,
              kalender: Value(r.kalender),
              stichworte: Value(r.stichworte),
              terminId: Value(r.terminId),
              geloeschtAm: Value(r.geloeschtAm),
            ),
          );
    case Kodierung.element:
      final e = BoardElement.ausFeldern(id, f);
      await db
          .into(db.elemente)
          .insertOnConflictUpdate(
            ElementeCompanion.insert(
              id: e.id,
              seiteId: e.seiteId,
              art: e.art.name,
              x: e.x,
              y: e.y,
              breite: e.breite,
              hoehe: e.hoehe,
              drehung: Value(e.drehung),
              reihenfolge: e.reihenfolge,
              inhalt: Value(e.inhalt),
              datei: Value(e.datei),
              stil: Value(e.stil),
              geloeschtAm: Value(e.geloeschtAm),
              elternId: Value(e.eltern),
              ebeneId: Value(e.ebene),
              stilId: Value(e.stilId),
            ),
          );
    case Kodierung.eingang:
      final e = EingangEintrag.ausFeldern(id, f);
      await db
          .into(db.eingaenge)
          .insertOnConflictUpdate(
            EingaengeCompanion.insert(
              id: e.id,
              art: e.art.name,
              inhalt: e.inhalt,
              datei: Value(e.datei),
              notiz: Value(e.notiz),
              angaben: Value(e.angaben),
              erstelltAm: e.erstelltAm,
              einsortiertAm: Value(e.einsortiertAm),
              geloeschtAm: Value(e.geloeschtAm),
            ),
          );
    case Kodierung.stil:
      final st = BenannterStil.ausFeldern(id, f);
      await db
          .into(db.stile)
          .insertOnConflictUpdate(
            StileCompanion.insert(
              id: id,
              name: st.name,
              projektId: Value(st.projektId),
              stil: Value(st.stil),
              geloeschtAm: Value(st.geloeschtAm),
            ),
          );
    case Kodierung.standard:
      final st = BoardStandard.ausFeldern(f);
      await db
          .into(db.standards)
          .insertOnConflictUpdate(
            StandardsCompanion.insert(
              id: id,
              art: st.art.name,
              projektId: Value(st.projektId),
              stil: Value(st.stil),
            ),
          );
    case Kodierung.termin:
      final t = Kodierung.zuTermin(id, f);
      await db
          .into(db.termine)
          .insertOnConflictUpdate(
            TermineCompanion.insert(
              id: t.id,
              titel: t.titel,
              start: t.start,
              ende: t.ende,
              ganztaegig: Value(t.ganztaegig),
              ort: Value(t.ort),
              kalender: Value(t.kalender),
              farbe: Value(t.farbe),
              geloeschtAm: Value(t.geloeschtAm),
            ),
          );
  }
}

/// Felder eines bestehenden Eintrags aus der Lese-Tabelle (für die Migration
/// von Schema 1, als es den Feldspeicher noch nicht gab).
Future<List<(String, String, Map<String, Object?>)>> alleZeilenAlsFelder(
  ErryDatenbank db,
) async => [
  for (final z in await db.select(db.bereiche).get())
    (
      Kodierung.bereich,
      z.id,
      Kodierung.vonBereich(
        Bereich(
          id: z.id,
          name: z.name,
          reihenfolge: z.reihenfolge,
          geloeschtAm: z.geloeschtAm,
        ),
      ),
    ),
  for (final z in await db.select(db.projekte).get())
    (
      Kodierung.projekt,
      z.id,
      Kodierung.vonProjekt(
        Projekt(
          id: z.id,
          bereichId: z.bereichId,
          name: z.name,
          farbe: z.farbe,
          reihenfolge: z.reihenfolge,
          zieldatum: z.zieldatum,
          geloeschtAm: z.geloeschtAm,
        ),
      ),
    ),
  for (final z in await db.select(db.seiten).get())
    (
      Kodierung.seite,
      z.id,
      Kodierung.vonSeite(
        Seite(
          id: z.id,
          projektId: z.projektId,
          art: z.art,
          titel: z.titel,
          reihenfolge: z.reihenfolge,
          geloeschtAm: z.geloeschtAm,
        ),
      ),
    ),
  for (final z in await db.select(db.aufgaben).get())
    (
      Kodierung.aufgabe,
      z.id,
      Kodierung.vonAufgabe(
        Aufgabe(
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
        ),
      ),
    ),
  for (final z in await db.select(db.kalenderRegeln).get())
    (
      Kodierung.regel,
      z.id,
      Kodierung.vonRegel(
        KalenderRegel(
          id: z.id,
          projektId: z.projektId,
          kalender: z.kalender,
          stichworte: z.stichworte,
          terminId: z.terminId,
          geloeschtAm: z.geloeschtAm,
        ),
      ),
    ),
];
