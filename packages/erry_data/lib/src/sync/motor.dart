import 'dart:convert';
import 'dart:math' as math;

import 'package:drift/drift.dart';
import 'package:erry_core/erry_core.dart';

import '../datenbank.dart';
import 'ablage.dart';
import 'aenderung.dart';
import 'hlc.dart';
import 'zeilen.dart';

/// Der Sync-Motor (KONZEPT.md, Abschnitt 9; PHASE-1.md, Schritt 2).
///
/// - Lokale Änderungen landen in einer Transaktion im Feldspeicher, in der
///   Lese-Tabelle und im Ausgang – nichts geht bei Absturz verloren.
/// - Hochladen schreibt den Ausgang als ein Bündel in die [Ablage].
/// - Abholen spielt fremde Bündel ein: pro Feld gewinnt die neueste
///   Änderung. Jedes Bündel wird in einer eigenen Transaktion eingespielt
///   und als gelesen vermerkt.
/// - Gesamtstände lassen neue Geräte schnell starten und erlauben,
///   alte Bündel aufzuräumen.
class SyncMotor {
  SyncMotor._(this.db, this.geraet, this.uhr, this._gelesen, this._eigene);

  final ErryDatenbank db;

  /// Fester Name dieses Geräts in der Ablage.
  final String geraet;
  final HlcUhr uhr;
  final Map<String, int> _gelesen;
  int _eigene;

  static const _schluesselGeraet = 'geraet';
  static const _schluesselUhr = 'uhr';
  static const _schluesselGelesen = 'gelesen';
  static const _schluesselEigene = 'eigene_buendel';

  /// Öffnet den Motor. Beim ersten Mal bekommt das Gerät einen festen Namen.
  static Future<SyncMotor> oeffnen(
    ErryDatenbank db, {
    String namensVorschlag = 'geraet',
    int Function()? wanduhr,
  }) async {
    Future<String?> lesen(String k) async => (await (db.select(
      db.syncWerte,
    )..where((t) => t.schluessel.equals(k))).getSingleOrNull())?.wert;

    var name = await lesen(_schluesselGeraet);
    if (name == null) {
      final zufall = math.Random.secure().nextInt(1 << 32).toRadixString(36);
      name = '$namensVorschlag-$zufall';
      await _merken(db, _schluesselGeraet, name);
    }
    final uhrText = await lesen(_schluesselUhr);
    final gelesenText = await lesen(_schluesselGelesen);
    return SyncMotor._(
      db,
      name,
      HlcUhr(
        name,
        wanduhr ?? () => DateTime.now().millisecondsSinceEpoch,
        uhrText == null ? Hlc.null_ : Hlc.parse(uhrText),
      ),
      gelesenText == null
          ? {}
          : (jsonDecode(gelesenText) as Map).cast<String, int>(),
      int.parse(await lesen(_schluesselEigene) ?? '0'),
    );
  }

  static Future<void> _merken(ErryDatenbank db, String k, String w) => db
      .into(db.syncWerte)
      .insertOnConflictUpdate(
        SyncWerteCompanion.insert(schluessel: k, wert: w),
      );

  Future<void> _uhrMerken() =>
      _merken(db, _schluesselUhr, uhr.letzte.toString());

  // -------------------------------------------------------------------------
  // Lokal ändern
  // -------------------------------------------------------------------------

  /// Setzt Felder eines Eintrags. Nur tatsächlich geänderte Felder werden
  /// protokolliert. Muss innerhalb einer Transaktion laufen.
  Future<void> setzen(
    String tabelle,
    String id,
    Map<String, Object?> felder,
  ) async {
    final alt = await _felder(tabelle, id);
    var geaendert = false;
    for (final e in felder.entries) {
      final wertJson = jsonEncode(e.value);
      if (alt.containsKey(e.key) && jsonEncode(alt[e.key]) == wertJson) {
        continue;
      }
      final a = Aenderung(
        tabelle: tabelle,
        id: id,
        feld: e.key,
        wert: e.value,
        hlc: uhr.jetzt(),
      );
      await _feldSchreiben(a);
      await db
          .into(db.ausgang)
          .insert(AusgangCompanion.insert(aenderung: jsonEncode(a.json)));
      geaendert = true;
    }
    if (geaendert) {
      await _uhrMerken();
      await zeileSchreiben(db, tabelle, id, {...alt, ...felder});
    }
  }

  Future<Map<String, Object?>> _felder(String tabelle, String id) async {
    final zeilen = await (db.select(
      db.felder,
    )..where((t) => t.tabelle.equals(tabelle) & t.eintrag.equals(id))).get();
    return {for (final z in zeilen) z.feld: jsonDecode(z.wert)};
  }

  Future<void> _feldSchreiben(Aenderung a) => db
      .into(db.felder)
      .insertOnConflictUpdate(
        FelderCompanion.insert(
          tabelle: a.tabelle,
          eintrag: a.id,
          feld: a.feld,
          wert: jsonEncode(a.wert),
          hlc: a.hlc.toString(),
        ),
      );

  /// Anzahl der noch nicht hochgeladenen Änderungen.
  Future<int> wartend() async {
    final anzahl = db.ausgang.nr.count();
    return (await (db.selectOnly(
      db.ausgang,
    )..addColumns([anzahl])).map((r) => r.read(anzahl)).getSingle())!;
  }

  // -------------------------------------------------------------------------
  // Text-Dokumente mit Konfliktkopien
  // -------------------------------------------------------------------------

  /// Speichert eine neue Fassung und gibt ihre Kennung (HLC) zurück.
  ///
  /// [basis] ist die Fassung, von der aus bearbeitet wurde. Ein Editor gibt
  /// hier die Fassung an, die er geladen bzw. zuletzt gespeichert hat. Kam
  /// inzwischen eine andere Fassung vom Sync an, entsteht so eine
  /// Konfliktkopie, statt sie still zu überschreiben. Ohne [basis] gilt die
  /// aktuelle Fassung.
  Future<String> dokumentSpeichern(
    String tabelle,
    String id,
    String text, {
    String? basis,
  }) => db.transaction(() async {
    final Hlc b;
    if (basis != null) {
      b = Hlc.parse(basis);
    } else {
      final koepfe = await _koepfe(tabelle, id);
      b = koepfe.isEmpty ? Hlc.null_ : Hlc.parse(koepfe.first.hlc);
    }
    final a = Aenderung(
      tabelle: tabelle,
      id: id,
      feld: 'dokument',
      wert: text,
      hlc: uhr.jetzt(),
      basis: b,
    );
    await _fassungSchreiben(a);
    await db
        .into(db.ausgang)
        .insert(AusgangCompanion.insert(aenderung: jsonEncode(a.json)));
    await _uhrMerken();
    return a.hlc.toString();
  });

  /// Aktuelle Fassungen („Köpfe“), die gewinnende zuerst. Mehr als eine
  /// heißt: Es gibt Konfliktkopien.
  Future<List<({String hlc, String wert})>> dokumentKoepfe(
    String tabelle,
    String id,
  ) async => [
    for (final f in await _koepfe(tabelle, id)) (hlc: f.hlc, wert: f.wert),
  ];

  /// Meldet sich, wenn sich die Fassungen eines Dokuments ändern
  /// (eigene oder vom Sync).
  Stream<void> dokumentBeobachten(String tabelle, String id) =>
      (db.select(db.fassungen)
            ..where((t) => t.tabelle.equals(tabelle) & t.eintrag.equals(id)))
          .watch()
          .map((_) {});

  /// Aktuelle (gewinnende) Fassung.
  Future<String?> dokument(String tabelle, String id) async {
    final k = await _koepfe(tabelle, id);
    return k.isEmpty ? null : k.first.wert;
  }

  /// Fassungen, die parallel entstanden sind und verloren haben.
  Future<List<String>> konfliktkopien(String tabelle, String id) async => [
    for (final f in (await _koepfe(tabelle, id)).skip(1)) f.wert,
  ];

  /// „Köpfe“: Fassungen, die keine andere weiterbearbeitet hat.
  Future<List<FassungZeile>> _koepfe(String tabelle, String id) async {
    final alle = await (db.select(
      db.fassungen,
    )..where((t) => t.tabelle.equals(tabelle) & t.eintrag.equals(id))).get();
    final basen = {for (final f in alle) f.basis};
    return alle.where((f) => !basen.contains(f.hlc)).toList()
      ..sort((a, b) => b.hlc.compareTo(a.hlc));
  }

  Future<void> _fassungSchreiben(Aenderung a) async {
    await db
        .into(db.fassungen)
        .insert(
          FassungenCompanion.insert(
            tabelle: a.tabelle,
            eintrag: a.id,
            hlc: a.hlc.toString(),
            basis: a.basis.toString(),
            wert: a.wert! as String,
          ),
          mode: InsertMode.insertOrIgnore,
        );
    if (a.tabelle == 'seite') await seitenTextMerken(db, a.id);
  }

  // -------------------------------------------------------------------------
  // Hochladen und Abholen
  // -------------------------------------------------------------------------

  /// Lädt den Ausgang als ein Bündel hoch. Wirft [AblageNichtErreichbar],
  /// wenn offline – dann bleibt alles im Ausgang.
  Future<void> hochladen(Ablage ablage) async {
    final zeilen = await (db.select(
      db.ausgang,
    )..orderBy([(t) => OrderingTerm(expression: t.nr)])).get();
    if (zeilen.isEmpty) return;
    // Falls nach dem letzten Hochladen abgestürzt: nicht überschreiben.
    final entfernt = (await ablage.buendelAnzahl())[geraet] ?? 0;
    final nummer = math.max(_eigene, entfernt);
    final inhalt = '[${zeilen.map((z) => z.aenderung).join(',')}]';
    await ablage.buendelSchreiben(geraet, nummer, inhalt);
    await db.transaction(() async {
      await (db.delete(
        db.ausgang,
      )..where((t) => t.nr.isSmallerOrEqualValue(zeilen.last.nr))).go();
      _eigene = nummer + 1;
      await _merken(db, _schluesselEigene, '$_eigene');
    });
  }

  /// Holt neue Bündel der anderen Geräte und spielt sie ein.
  /// Gibt die Zahl der eingespielten Änderungen zurück.
  Future<int> abholen(Ablage ablage) async {
    var neu = 0;
    final anzahl = await ablage.buendelAnzahl();
    for (final e in anzahl.entries) {
      if (e.key == geraet) continue;
      for (var n = _gelesen[e.key] ?? 0; n < e.value; n++) {
        String inhalt;
        try {
          inhalt = await ablage.buendelLesen(e.key, n);
        } on StateError {
          // Schon aufgeräumt: aus dem neuesten Gesamtstand nachziehen.
          await _ausBestemStand(ablage);
          if ((_gelesen[e.key] ?? 0) > n) {
            n = _gelesen[e.key]! - 1;
            continue;
          }
          rethrow;
        }
        final liste = (jsonDecode(inhalt) as List)
            .map((j) => Aenderung.ausJson((j as Map).cast<String, Object?>()))
            .toList();
        await db.transaction(() async {
          await _einspielen(liste);
          _gelesen[e.key] = n + 1;
          await _merken(db, _schluesselGelesen, jsonEncode(_gelesen));
        });
        neu += liste.length;
      }
    }
    return neu;
  }

  Future<void> _einspielen(List<Aenderung> liste) async {
    final betroffen = <(String, String)>{};
    final hlcs = <(String, String, String), String>{};
    for (final a in liste) {
      uhr.empfangen(a.hlc);
      if (a.istDokument) {
        await _fassungSchreiben(a);
        continue;
      }
      final k = (a.tabelle, a.id, a.feld);
      final bisher =
          hlcs[k] ??
          (await (db.select(db.felder)..where(
                    (t) =>
                        t.tabelle.equals(a.tabelle) &
                        t.eintrag.equals(a.id) &
                        t.feld.equals(a.feld),
                  ))
                  .getSingleOrNull())
              ?.hlc;
      // Pro Feld gewinnt die neueste Änderung; gleiche zweimal ist harmlos.
      if (bisher == null || a.hlc > Hlc.parse(bisher)) {
        await _feldSchreiben(a);
        hlcs[k] = a.hlc.toString();
        betroffen.add((a.tabelle, a.id));
      }
    }
    for (final (t, id) in betroffen) {
      await zeileSchreiben(db, t, id, await _felder(t, id));
    }
    await _uhrMerken();
  }

  /// Erst hochladen, dann abholen.
  Future<int> abgleichen(Ablage ablage) async {
    await hochladen(ablage);
    return abholen(ablage);
  }

  // -------------------------------------------------------------------------
  // Gesamtstände
  // -------------------------------------------------------------------------

  /// Beim Start: Ist dieses Gerät neu, aus dem besten Gesamtstand beginnen,
  /// dann den Rest abholen und den eigenen Stand melden.
  Future<void> starten(Ablage ablage) async {
    final leer = await (db.select(db.felder)..limit(1)).get();
    if (leer.isEmpty && _gelesen.isEmpty) {
      await _ausBestemStand(ablage);
    }
    await abgleichen(ablage);
    await standSchreiben(ablage);
  }

  Future<void> _ausBestemStand(Ablage ablage) async {
    final staende = (await ablage.staendeLesen()).values
        .map((s) => jsonDecode(s) as Map<String, dynamic>)
        .toList();
    if (staende.isEmpty) return;
    int abdeckung(Map<String, dynamic> s) =>
        (s['gelesen'] as Map).values.fold(0, (a, b) => a + (b as int));
    staende.sort((a, b) => abdeckung(b).compareTo(abdeckung(a)));
    final s = staende.first;
    final aenderungen = _ausStand(s);
    await db.transaction(() async {
      await _einspielen(aenderungen);
      for (final e in (s['gelesen'] as Map).entries) {
        if (e.key == geraet) continue;
        _gelesen[e.key as String] = math.max(
          _gelesen[e.key] ?? 0,
          e.value as int,
        );
      }
      await _merken(db, _schluesselGelesen, jsonEncode(_gelesen));
    });
  }

  static List<Aenderung> _ausStand(Map<String, dynamic> s) => [
    for (final f in (s['felder'] as List).cast<List<Object?>>())
      Aenderung(
        tabelle: f[0] as String,
        id: f[1] as String,
        feld: f[2] as String,
        wert: jsonDecode(f[3] as String),
        hlc: Hlc.parse(f[4] as String),
      ),
    for (final f in (s['fassungen'] as List).cast<List<Object?>>())
      Aenderung(
        tabelle: f[0] as String,
        id: f[1] as String,
        feld: 'dokument',
        wert: f[4] as String,
        hlc: Hlc.parse(f[2] as String),
        basis: Hlc.parse(f[3] as String),
      ),
  ];

  /// Alle Felder und Fassungen (für Sicherungen).
  Future<Map<String, Object?>> gesamtstand() async => {
    'felder': [
      for (final f in await db.select(db.felder).get())
        [f.tabelle, f.eintrag, f.feld, f.wert, f.hlc],
    ],
    'fassungen': [
      for (final f in await db.select(db.fassungen).get())
        [f.tabelle, f.eintrag, f.hlc, f.basis, f.wert],
    ],
  };

  /// Spielt einen Gesamtstand (z. B. aus einer Sicherung) ein. Wie beim
  /// Sync gewinnt pro Feld das Neuere: Fehlendes kommt zurück, neuere
  /// Änderungen bleiben. Alles wird erneut hochgeladen, damit es auch die
  /// anderen Geräte bekommen. Gibt die Zahl der Einträge zurück.
  Future<int> gesamtstandEinspielen(Map<String, dynamic> stand) =>
      db.transaction(() async {
        final liste = _ausStand(stand);
        await _einspielen(liste);
        for (final a in liste) {
          await db
              .into(db.ausgang)
              .insert(AusgangCompanion.insert(aenderung: jsonEncode(a.json)));
        }
        await _uhrMerken();
        return liste.length;
      });

  /// Schreibt den eigenen Gesamtstand. Er deckt alles ab, was dieses Gerät
  /// gelesen und selbst hochgeladen hat. Nur mit leerem Ausgang sinnvoll.
  Future<void> standSchreiben(Ablage ablage) async {
    if (await wartend() > 0) await hochladen(ablage);
    final felder = await db.select(db.felder).get();
    final fassungen = await db.select(db.fassungen).get();
    await ablage.standSchreiben(
      geraet,
      jsonEncode({
        'geraet': geraet,
        'gelesen': {..._gelesen, geraet: _eigene},
        'felder': [
          for (final f in felder) [f.tabelle, f.eintrag, f.feld, f.wert, f.hlc],
        ],
        'fassungen': [
          for (final f in fassungen)
            [f.tabelle, f.eintrag, f.hlc, f.basis, f.wert],
        ],
      }),
    );
  }

  /// Entfernt Bündel, die laut allen Gesamtständen schon jedes Gerät hat.
  /// Das jeweils neueste Bündel eines Geräts bleibt immer liegen.
  Future<int> aufraeumen(Ablage ablage) async {
    final staende = (await ablage.staendeLesen()).values
        .map((s) => (jsonDecode(s) as Map)['gelesen'] as Map)
        .toList();
    if (staende.isEmpty) return 0;
    var entfernt = 0;
    final anzahl = await ablage.buendelAnzahl();
    for (final e in anzahl.entries) {
      final abgedeckt = staende
          .map((g) => (g[e.key] as int?) ?? 0)
          .reduce(math.min);
      for (var n = 0; n < math.min(abgedeckt, e.value - 1); n++) {
        try {
          await ablage.buendelEntfernen(e.key, n);
          entfernt++;
        } on StateError {
          // schon weg
        }
      }
    }
    return entfernt;
  }
}

/// Hält den reinen Text der neuesten Fassung einer Text-Seite für die Suche
/// fest (Tabelle seiten_texte; die Trigger in suche.drift übernehmen ihn in
/// den Suchindex).
Future<void> seitenTextMerken(ErryDatenbank db, String seiteId) async {
  final neueste =
      await (db.select(db.fassungen)
            ..where(
              (f) => f.tabelle.equals('seite') & f.eintrag.equals(seiteId),
            )
            ..orderBy([(f) => OrderingTerm.desc(f.hlc)])
            ..limit(1))
          .getSingleOrNull();
  if (neueste == null) return;
  final alt = await (db.select(
    db.seitenTexte,
  )..where((t) => t.id.equals(seiteId))).getSingleOrNull();
  if (alt != null && alt.hlc == neueste.hlc) return;
  String text;
  try {
    text = TextDokument.lesen(neueste.wert).klartext;
  } on Object {
    text = ''; // unlesbare Fassung: nicht suchbar, aber nichts geht verloren
  }
  await db
      .into(db.seitenTexte)
      .insertOnConflictUpdate(
        SeitenTexteCompanion.insert(
          id: seiteId,
          hlc: neueste.hlc,
          klartext: text,
        ),
      );
}
