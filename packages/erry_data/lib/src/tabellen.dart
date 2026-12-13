import 'dart:convert';

import 'package:drift/drift.dart';
import 'package:erry_core/erry_core.dart';

/// Tabellen der lokalen Datenbank (KONZEPT.md, Abschnitt 5).
///
/// Bewusst ohne Fremdschlüssel-Zwänge: Beim Sync kann eine Aufgabe ankommen,
/// bevor ihr Projekt da ist. Zusammenhänge prüft die Zugriffsschicht.
/// Gelöscht wird nie: `geloeschtAm` markiert den Papierkorb.

@DataClassName('BereichZeile')
class Bereiche extends Table {
  TextColumn get id => text()();
  TextColumn get name => text()();
  TextColumn get reihenfolge => text()();
  DateTimeColumn get geloeschtAm => dateTime().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}

@DataClassName('ProjektZeile')
@TableIndex(name: 'projekte_bereich', columns: {#bereichId})
class Projekte extends Table {
  TextColumn get id => text()();
  TextColumn get bereichId => text()();
  TextColumn get name => text()();
  IntColumn get farbe => integer()();
  TextColumn get reihenfolge => text()();
  DateTimeColumn get zieldatum => dateTime().nullable()();
  DateTimeColumn get geloeschtAm => dateTime().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}

@DataClassName('SeiteZeile')
@TableIndex(name: 'seiten_projekt', columns: {#projektId})
class Seiten extends Table {
  TextColumn get id => text()();
  TextColumn get projektId => text()();
  TextColumn get art => textEnum<SeitenArt>()();
  TextColumn get titel => text()();
  TextColumn get reihenfolge => text()();
  DateTimeColumn get geloeschtAm => dateTime().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}

@DataClassName('AufgabeZeile')
@TableIndex(name: 'aufgaben_projekt', columns: {#projektId})
@TableIndex(name: 'aufgaben_faellig', columns: {#faelligAm})
@TableIndex(name: 'aufgaben_geplant', columns: {#geplantFuer})
class Aufgaben extends Table {
  TextColumn get id => text()();
  TextColumn get projektId => text()();
  TextColumn get elternId => text().nullable()();
  TextColumn get titel => text()();
  TextColumn get notiz => text().withDefault(const Constant(''))();
  DateTimeColumn get faelligAm => dateTime().nullable()();
  DateTimeColumn get geplantFuer => dateTime().nullable()();
  DateTimeColumn get erledigtAm => dateTime().nullable()();
  TextColumn get reihenfolge => text()();
  DateTimeColumn get geloeschtAm => dateTime().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}

@DataClassName('KalenderRegelZeile')
@TableIndex(name: 'regeln_projekt', columns: {#projektId})
class KalenderRegeln extends Table {
  TextColumn get id => text()();
  TextColumn get projektId => text()();
  TextColumn get kalender => text().nullable()();
  TextColumn get stichworte =>
      text().map(const ListeAlsJson()).withDefault(const Constant('[]'))();

  /// Ab Schema 3: Zuordnung eines einzelnen Termins von Hand.
  TextColumn get terminId => text().nullable()();
  DateTimeColumn get geloeschtAm => dateTime().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}

/// Gespiegelte Termine aus dem Apple Kalender (ab Schema 3). Mac und iPhone
/// schreiben sie, Windows liest sie (KONZEPT.md, 8).
@DataClassName('TerminZeile')
@TableIndex(name: 'termine_start', columns: {#start})
class Termine extends Table {
  TextColumn get id => text()();
  TextColumn get titel => text()();
  DateTimeColumn get start => dateTime()();
  DateTimeColumn get ende => dateTime()();
  BoolColumn get ganztaegig => boolean().withDefault(const Constant(false))();
  TextColumn get ort => text().withDefault(const Constant(''))();
  TextColumn get kalender => text().withDefault(const Constant(''))();
  TextColumn get farbe => text().withDefault(const Constant(''))();
  DateTimeColumn get geloeschtAm => dateTime().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}

/// Elemente auf Boards (ab Schema 5, PHASE-2.md). Stil als JSON; im Sync
/// steht jeder Stil-Wert einzeln (siehe `BoardElement.felder`).
@DataClassName('ElementZeile')
@TableIndex(name: 'elemente_seite', columns: {#seiteId})
class Elemente extends Table {
  TextColumn get id => text()();
  TextColumn get seiteId => text()();
  TextColumn get art => text()();
  RealColumn get x => real()();
  RealColumn get y => real()();
  RealColumn get breite => real()();
  RealColumn get hoehe => real()();
  RealColumn get drehung => real().withDefault(const Constant(0))();
  TextColumn get reihenfolge => text()();
  TextColumn get inhalt => text().withDefault(const Constant(''))();
  TextColumn get datei => text().nullable()();
  TextColumn get stil =>
      text().map(const KarteAlsJson()).withDefault(const Constant('{}'))();
  DateTimeColumn get geloeschtAm => dateTime().nullable()();

  /// Gruppe oder Rahmen, Ebene und benannter Stil (ab Schema 10, Phase 4).
  TextColumn get elternId => text().nullable()();
  TextColumn get ebeneId => text().nullable()();
  TextColumn get stilId => text().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}

/// Standards für neue Board-Elemente (ab Schema 6, PHASE-2.md, Schritt 7):
/// pro Elementart für die App ([projektId] leer) oder ein Projekt.
@DataClassName('StandardZeile')
class Standards extends Table {
  TextColumn get id => text()();
  TextColumn get art => text()();
  TextColumn get projektId => text().nullable()();
  TextColumn get stil =>
      text().map(const KarteAlsJson()).withDefault(const Constant('{}'))();

  @override
  Set<Column> get primaryKey => {id};
}

/// Benannte Stile (ab Schema 11, PHASE-4.md, Schritt 6).
@DataClassName('StilZeile')
class Stile extends Table {
  TextColumn get id => text()();
  TextColumn get name => text()();
  TextColumn get projektId => text().nullable()();
  TextColumn get stil =>
      text().map(const KarteAlsJson()).withDefault(const Constant('{}'))();
  DateTimeColumn get geloeschtAm => dateTime().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}

/// Eingang (ab Schema 8, PHASE-3.md, Schritt 3): gesammelte Dateien und
/// Links. Angaben als JSON; im Sync steht jede einzeln (`a.<name>`).
@DataClassName('EingangZeile')
class Eingaenge extends Table {
  TextColumn get id => text()();
  TextColumn get art => text()();
  TextColumn get inhalt => text()();
  TextColumn get datei => text().nullable()();
  TextColumn get notiz => text().withDefault(const Constant(''))();
  TextColumn get angaben =>
      text().map(const KarteAlsJson()).withDefault(const Constant('{}'))();
  DateTimeColumn get erstelltAm => dateTime()();
  DateTimeColumn get einsortiertAm => dateTime().nullable()();
  DateTimeColumn get geloeschtAm => dateTime().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}

/// Speichert eine Karte (Stil eines Elements) als JSON.
class KarteAlsJson extends TypeConverter<Map<String, Object?>, String> {
  const KarteAlsJson();

  @override
  Map<String, Object?> fromSql(String fromDb) =>
      (jsonDecode(fromDb) as Map).cast<String, Object?>();

  @override
  String toSql(Map<String, Object?> value) => jsonEncode(value);
}

/// Speichert eine Textliste als JSON.
class ListeAlsJson extends TypeConverter<List<String>, String> {
  const ListeAlsJson();

  @override
  List<String> fromSql(String fromDb) =>
      (jsonDecode(fromDb) as List).cast<String>();

  @override
  String toSql(List<String> value) => jsonEncode(value);
}

// ---------------------------------------------------------------------------
// Sync (ab Schema 2, KONZEPT.md Abschnitt 9)
// ---------------------------------------------------------------------------

/// Wahrheit für den Sync: jedes Feld jedes Eintrags mit Wert und Zeitstempel.
/// Die Tabellen oben sind daraus abgeleitet und dienen dem schnellen Lesen.
@DataClassName('FeldZeile')
@TableIndex(name: 'felder_eintrag', columns: {#tabelle, #eintrag})
class Felder extends Table {
  TextColumn get tabelle => text()();
  TextColumn get eintrag => text()();
  TextColumn get feld => text()();

  /// Wert als JSON.
  TextColumn get wert => text()();

  /// Hybrid Logical Clock als sortierbarer Text.
  TextColumn get hlc => text()();

  @override
  Set<Column> get primaryKey => {tabelle, eintrag, feld};
}

/// Änderungen, die noch nicht hochgeladen sind. Überleben Absturz und
/// offline geschlossene App.
@DataClassName('AusgangZeile')
class Ausgang extends Table {
  IntColumn get nr => integer().autoIncrement()();

  /// Die Änderung als JSON.
  TextColumn get aenderung => text()();
}

/// Kleine Merkzettel des Syncs: Gerätename, Uhrstand, gelesene Bündel.
@DataClassName('SyncWertZeile')
class SyncWerte extends Table {
  TextColumn get schluessel => text()();
  TextColumn get wert => text()();

  @override
  Set<Column> get primaryKey => {schluessel};
}

/// Alle Fassungen von Text-Dokumenten. Mehr als ein „Kopf“ heißt Konflikt:
/// Der neueste gewinnt, die anderen bleiben als Konfliktkopie erhalten.
@DataClassName('FassungZeile')
class Fassungen extends Table {
  TextColumn get tabelle => text()();
  TextColumn get eintrag => text()();
  TextColumn get hlc => text()();
  TextColumn get basis => text()();
  TextColumn get wert => text()();

  @override
  Set<Column> get primaryKey => {tabelle, eintrag, hlc};
}

/// Reiner Text der aktuellen Fassung jeder Text-Seite (ab Schema 4), für die
/// Volltextsuche. Abgeleitet aus den Fassungen, wird nicht synchronisiert.
@DataClassName('SeitenTextZeile')
class SeitenTexte extends Table {
  TextColumn get id => text()();

  /// Fassung, aus der der Text stammt (die neueste gewinnt).
  TextColumn get hlc => text()();
  TextColumn get klartext => text()();

  @override
  Set<Column> get primaryKey => {id};
}
