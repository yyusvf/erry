import 'package:erry_core/erry_core.dart';
import 'package:flutter/painting.dart';

import 'bearbeiten.dart';
import 'element_stil.dart';
import 'szene.dart';

/// Ausrichten und Verteilen mehrerer Elemente (PHASE-4.md, Schritt 1).
enum Anordnen {
  links('Links ausrichten'),
  mitteWaagrecht('Mittig ausrichten'),
  rechts('Rechts ausrichten'),
  oben('Oben ausrichten'),
  mitteSenkrecht('Auf Mitte ausrichten'),
  unten('Unten ausrichten'),
  verteilenWaagrecht('Waagrecht verteilen'),
  verteilenSenkrecht('Senkrecht verteilen');

  const Anordnen(this.name);

  final String name;

  bool get verteilen =>
      this == verteilenWaagrecht || this == verteilenSenkrecht;
}

/// Befehle auf der Auswahl (PHASE-2.md, Schritt 4). Jeder liefert eine
/// Operation, die gespeichert und rückgängig gemacht werden kann.
abstract final class BoardBefehle {
  /// Die Elemente zu [ids] samt dem Inhalt ihrer Gruppen, von unten nach
  /// oben.
  static List<BoardElement> _sortiert(Szene s, Set<String> ids) {
    final alle = s.mitKindern(ids);
    return [
      for (final e in s.elemente)
        if (alle.contains(e.id)) ?s.gespeichert(e.id),
    ];
  }

  static BoardOperation loeschen(Szene s, Set<String> ids) =>
      BoardOperation.loeschen(_sortiert(s, ids), jetzt: DateTime.now());

  static BoardOperation verschieben(Szene s, Set<String> ids, Offset d) =>
      BoardOperation.aendern(
        'Verschieben',
        _sortiert(s, ids),
        (e) => {'x': e.x + d.dx, 'y': e.y + d.dy},
      );

  /// Kopien von [elemente] auf [seiteId], um [versatz] verschoben und
  /// ganz oben. Gibt die Operation und die neuen Kennungen zurück.
  static (BoardOperation, List<String>) kopien(
    Szene s,
    List<BoardElement> elemente, {
    required String seiteId,
    Offset versatz = const Offset(16, 16),
    String name = 'Duplizieren',
  }) {
    final schluessel = amEnde(s.obersterSchluessel, elemente.length);
    // Gruppen mitkopieren: „gehört zu“ zeigt auf die neue Gruppe. Liegt
    // die Gruppe nicht mit drin, bleibt die Kopie in ihr (wenn es sie auf
    // dieser Seite gibt).
    final ids = {for (final e in elemente) e.id: neueId()};
    String? eltern(BoardElement e) {
      final g = e.eltern;
      if (g == null) return null;
      if (ids[g] case final neu?) return neu;
      return s.element(g)?.seiteId == seiteId ? g : null;
    }

    final neu = rahmenZuordnen(s, [
      for (final (i, e) in elemente.indexed)
        BoardElement.ausFeldern(ids[e.id]!, {
          ...e.felder,
          'seiteId': seiteId,
          'x': e.x + versatz.dx,
          'y': e.y + versatz.dy,
          'reihenfolge': schluessel[i],
          'geloeschtAm': null,
          'eltern': eltern(e),
          // Verbinder hängen an den Kopien, sonst lösen sie sich.
          if (e.istLinie) ...{
            's.${ElementStil.von}': ids[e.stil[ElementStil.von]],
            's.${ElementStil.bis}': ids[e.stil[ElementStil.bis]],
          },
        }),
    ]);
    // Ausgewählt werden nur die äußersten Kopien (Gruppen als Ganzes).
    final neueIds = ids.values.toSet();
    return (
      BoardOperation.anlegen(neu, jetzt: DateTime.now(), name: name),
      [
        for (final e in neu)
          if (!neueIds.contains(e.eltern)) e.id,
      ],
    );
  }

  static (BoardOperation, List<String>) duplizieren(
    Szene s,
    Set<String> ids, {
    required String seiteId,
  }) => kopien(s, _sortiert(s, ids), seiteId: seiteId);

  /// Nach ganz vorne: neue Schlüssel über dem obersten.
  static BoardOperation nachVorne(Szene s, Set<String> ids) {
    final liste = _sortiert(s, ids);
    final k = amEnde(s.obersterSchluessel, liste.length);
    return BoardOperation.aendern('Nach vorne', liste, (e) {
      return {'reihenfolge': k[liste.indexOf(e)]};
    });
  }

  /// Nach ganz hinten: neue Schlüssel unter dem untersten.
  static BoardOperation nachHinten(Szene s, Set<String> ids) {
    final liste = _sortiert(s, ids);
    final unten = s.untersterSchluessel;
    final k = <String>[];
    String? vor;
    for (var i = 0; i < liste.length; i++) {
      vor = zwischen(vor, unten);
      k.add(vor);
    }
    return BoardOperation.aendern('Nach hinten', liste, (e) {
      return {'reihenfolge': k[liste.indexOf(e)]};
    });
  }

  /// Richtet die Auswahl an ihrem gemeinsamen Umriss aus oder verteilt sie
  /// mit gleichen Abständen (Verteilen ab drei Elementen). Gesperrtes
  /// bleibt liegen. Null, wenn sich nichts ändert.
  static BoardOperation? anordnen(Szene s, Set<String> ids, Anordnen wie) {
    // Gruppen zählen als ein Element und nehmen ihren Inhalt mit.
    final liste = [
      for (final e in s.elemente)
        if (ids.contains(e.id) && !ElementStil.gesperrtVon(e)) ?s.element(e.id),
    ];
    if (liste.length < (wie.verteilen ? 3 : 2)) return null;
    final u = umrissVon(liste)!;
    final versatz = <String, Offset>{};
    if (wie.verteilen) {
      final waagrecht = wie == Anordnen.verteilenWaagrecht;
      final sortiert = [...liste]
        ..sort(
          (a, b) => waagrecht
              ? a.umriss.left.compareTo(b.umriss.left)
              : a.umriss.top.compareTo(b.umriss.top),
        );
      final summe = sortiert.fold<double>(
        0,
        (n, e) => n + (waagrecht ? e.umriss.width : e.umriss.height),
      );
      final luecke =
          ((waagrecht ? u.width : u.height) - summe) / (sortiert.length - 1);
      var pos = waagrecht ? u.left : u.top;
      for (final e in sortiert) {
        final r = e.umriss;
        versatz[e.id] = waagrecht
            ? Offset(pos - r.left, 0)
            : Offset(0, pos - r.top);
        pos += (waagrecht ? r.width : r.height) + luecke;
      }
    } else {
      for (final e in liste) {
        final r = e.umriss;
        versatz[e.id] = switch (wie) {
          Anordnen.links => Offset(u.left - r.left, 0),
          Anordnen.mitteWaagrecht => Offset(u.center.dx - r.center.dx, 0),
          Anordnen.rechts => Offset(u.right - r.right, 0),
          Anordnen.oben => Offset(0, u.top - r.top),
          Anordnen.mitteSenkrecht => Offset(0, u.center.dy - r.center.dy),
          Anordnen.unten => Offset(0, u.bottom - r.bottom),
          _ => Offset.zero,
        };
      }
    }
    final betroffen = <BoardElement>[];
    for (final e in liste) {
      for (final id in s.mitKindern({e.id})) {
        versatz[id] = versatz[e.id]!;
        if (s.gespeichert(id) case final g? when !ElementStil.gesperrtVon(g)) {
          betroffen.add(g);
        }
      }
    }
    final op = BoardOperation.aendern(wie.name, betroffen, (e) {
      final d = versatz[e.id]!;
      if (d.distanceSquared < 1e-6) return {};
      return {'x': e.x + d.dx, 'y': e.y + d.dy};
    });
    return op.leer ? null : op;
  }

  /// Fasst die Auswahl zu einer Gruppe zusammen (⌘G, PHASE-4.md, 2): ein
  /// unsichtbares Element, auf das „gehört zu“ der Teile zeigt. Liefert die
  /// Operation und die Kennung der Gruppe, oder null unter zwei Teilen.
  static (BoardOperation, String)? gruppieren(Szene s, Set<String> ids) {
    final teile = [
      for (final e in s.elemente)
        if (ids.contains(e.id)) e,
    ];
    if (teile.length < 2) return null;
    final u = umrissVon(teile)!;
    // Liegen alle Teile in derselben Gruppe, liegt die neue Gruppe auch dort.
    final aussen = teile.first.eltern;
    final gemeinsam = teile.every((e) => e.eltern == aussen) ? aussen : null;
    final gruppe = BoardElement(
      id: neueId(),
      seiteId: teile.first.seiteId,
      art: ElementArt.gruppe,
      x: u.left,
      y: u.top,
      breite: u.width,
      hoehe: u.height,
      reihenfolge: teile.last.reihenfolge,
      eltern: gemeinsam,
    );
    final jetzt = DateTime.now();
    return (
      BoardOperation('Gruppieren', [
        ...BoardOperation.anlegen([gruppe], jetzt: jetzt).aenderungen,
        ...BoardOperation.aendern('Gruppieren', [
          for (final e in teile) ?s.gespeichert(e.id),
        ], (_) => {'eltern': gruppe.id}).aenderungen,
      ]),
      gruppe.id,
    );
  }

  /// Löst die ausgewählten Gruppen auf (⇧⌘G): Ihre Teile gehören wieder
  /// dorthin, wo die Gruppe lag, die Gruppe selbst kommt in den Papierkorb.
  /// Liefert die Operation und die nun ausgewählten Teile.
  static (BoardOperation, Set<String>)? aufloesen(Szene s, Set<String> ids) {
    final gruppen = [
      for (final id in ids)
        if (s.gespeichert(id) case final g? when g.istGruppe) g,
    ];
    if (gruppen.isEmpty) return null;
    final teile = <String>{};
    final aenderungen = <ElementAenderung>[];
    for (final g in gruppen) {
      final kinder = [for (final id in s.kinderVon(g.id)) ?s.gespeichert(id)];
      teile.addAll(kinder.map((e) => e.id));
      aenderungen
        ..addAll(
          BoardOperation.aendern(
            'Gruppierung aufheben',
            kinder,
            (_) => {'eltern': g.eltern},
          ).aenderungen,
        )
        ..addAll(
          BoardOperation.loeschen([g], jetzt: DateTime.now()).aenderungen,
        );
    }
    return (BoardOperation('Gruppierung aufheben', aenderungen), teile);
  }

  /// Neue Elemente, die frei liegen und mit ihrer Mitte in einem Rahmen
  /// landen, gehören zu ihm (PHASE-4.md, 3).
  static List<BoardElement> rahmenZuordnen(Szene s, List<BoardElement> neu) => [
    for (final e in neu)
      if (e.eltern == null && !e.istRahmen)
        switch (s.rahmenAm(e.umriss.center)) {
          final r? => BoardElement.ausFeldern(e.id, {
            ...e.felder,
            'eltern': r.id,
          }),
          null => e,
        }
      else
        e,
  ];

  /// Legt einen Rahmen in [r] an, unter allem anderen; was frei liegt und
  /// mit der Mitte darin liegt, gehört dann zu ihm.
  static (BoardOperation, String) rahmenAnlegen(
    Szene s,
    Rect r, {
    required String seiteId,
    Map<String, Object?> stil = const {},
    String? ebene,
  }) {
    final rahmen = BoardElement(
      id: neueId(),
      seiteId: seiteId,
      art: ElementArt.rahmen,
      x: r.left,
      y: r.top,
      breite: r.width,
      hoehe: r.height,
      reihenfolge: zwischen(null, s.untersterSchluessel),
      stil: stil,
      ebene: ebene,
    );
    final inhalt = [
      for (final e in s.elemente)
        if (e.eltern == null &&
            !e.istRahmen &&
            s.erreichbar(e.id) &&
            r.contains(e.umriss.center) &&
            s.rahmenAm(e.umriss.center) == null)
          ?s.gespeichert(e.id),
    ];
    final jetzt = DateTime.now();
    return (
      BoardOperation('Rahmen hinzufügen', [
        ...BoardOperation.anlegen([rahmen], jetzt: jetzt).aenderungen,
        ...BoardOperation.aendern(
          'Rahmen hinzufügen',
          inhalt,
          (_) => {'eltern': rahmen.id},
        ).aenderungen,
      ]),
      rahmen.id,
    );
  }

  // ---- Ebenen (PHASE-4.md, Schritt 5) ----

  /// Ändert die Ebene [id]. Die Grundebene entsteht dabei als Element,
  /// wenn es sie noch nicht gibt.
  static BoardOperation ebeneAendern(
    Szene s,
    String id,
    String name,
    Map<String, Object?> felder,
  ) {
    final da = s.gespeichert(id);
    if (da != null) {
      return BoardOperation.aendern(name, [da], (e) {
        final f = e.felder;
        return {
          for (final x in felder.entries)
            if (f[x.key] != x.value) x.key: x.value,
        };
      });
    }
    final virtuell = s.ebenen.firstWhere((e) => e.id == id);
    return BoardOperation(
      name,
      BoardOperation.anlegen([
        BoardElement.ausFeldern(id, {...virtuell.felder, ...felder}),
      ], jetzt: DateTime.now()).aenderungen,
    );
  }

  /// Neue Ebene ganz oben; liefert die Operation und die Kennung.
  static (BoardOperation, String) neueEbene(
    Szene s, {
    required String seiteId,
  }) {
    final oben = s.ebenen.lastOrNull?.reihenfolge;
    final nummer = s.ebenen.length + 1;
    final e = BoardElement(
      id: neueId(),
      seiteId: seiteId,
      art: ElementArt.ebene,
      x: 0,
      y: 0,
      breite: 0,
      hoehe: 0,
      reihenfolge: amEnde(oben == '' ? null : oben, 1).single,
      inhalt: 'Ebene $nummer',
    );
    return (
      BoardOperation.anlegen([e], jetzt: DateTime.now(), name: 'Neue Ebene'),
      e.id,
    );
  }

  /// Ebenen in die Reihenfolge [ids] (von unten nach oben) bringen.
  static BoardOperation ebenenSortieren(Szene s, List<String> ids) {
    final schluessel = amEnde(null, ids.length);
    final teile = <ElementAenderung>[];
    for (final (i, id) in ids.indexed) {
      teile.addAll(
        ebeneAendern(s, id, 'Ebenen ordnen', {
          'reihenfolge': schluessel[i],
        }).aenderungen,
      );
    }
    return BoardOperation('Ebenen ordnen', teile);
  }

  /// Löscht die Ebene [id]: Ihre Elemente rutschen in die Ebene darunter,
  /// die Ebene kommt in den Papierkorb. Die Grundebene bleibt. Null, wenn
  /// nichts zu tun ist.
  static BoardOperation? ebeneLoeschen(Szene s, String id) {
    final ebene = s.gespeichert(id);
    final liste = s.ebenen;
    final i = liste.indexWhere((e) => e.id == id);
    if (ebene == null || i < 0 || liste.length < 2) return null;
    final grund = Szene.grundebene(ebene.seiteId);
    if (id == grund) return null;
    final ziel = i > 0 ? liste[i - 1].id : liste[1].id;
    final inhalt = [
      for (final e in s.elemente)
        if (s.ebeneVon(e) == id) ?s.gespeichert(e.id),
    ];
    return BoardOperation('Ebene löschen', [
      ...BoardOperation.aendern(
        'Ebene löschen',
        inhalt,
        (_) => {'ebene': ziel == grund ? null : ziel},
      ).aenderungen,
      ...BoardOperation.loeschen([ebene], jetzt: DateTime.now()).aenderungen,
    ]);
  }

  /// Legt die Auswahl (samt Inhalt von Gruppen und Rahmen) in die Ebene
  /// [ebene].
  static BoardOperation inEbene(Szene s, Set<String> ids, String ebene) {
    final grund = s.ebenen.firstOrNull == null
        ? null
        : Szene.grundebene(s.ebenen.first.seiteId);
    final wert = ebene == grund ? null : ebene;
    return BoardOperation.aendern(
      'In Ebene legen',
      _sortiert(s, ids),
      (e) => e.ebene == wert ? const {} : {'ebene': wert},
    );
  }

  // ---- Benannte Stile (PHASE-4.md, Schritt 6) ----

  /// Werte eines Elements, die ein Stil aufnehmen kann (ohne Inhalt und
  /// Sperre).
  static Map<String, Object?> stilWerte(BoardElement e) => {
    for (final x in e.stil.entries)
      if (!ElementStil.nurInhalt.contains(x.key) &&
          x.key != ElementStil.gesperrt)
        x.key: x.value,
  };

  /// Weist [stil] zu (null: kein Stil). Eigene Werte, die der Stil hat,
  /// fallen weg, damit sie ihm folgen; ohne Stil bleiben die bisher
  /// gezeigten Werte als eigene stehen.
  static BoardOperation stilZuweisen(
    Szene s,
    Set<String> ids,
    BenannterStil? stil,
  ) {
    final teile = [
      for (final id in s.teile(ids))
        if (s.gespeichert(id) case final e? when !e.istRahmen) e,
    ];
    return BoardOperation.aendern(
      stil == null ? 'Stil entfernen' : 'Stil „${stil.name}“',
      teile,
      (e) {
        if (stil == null) {
          final alt = s.stile[e.stilId];
          return {
            if (e.stilId != null) 'stilId': null,
            if (alt != null)
              for (final x in alt.stil.entries)
                if (!e.stil.containsKey(x.key)) 's.${x.key}': x.value,
          };
        }
        return {
          if (e.stilId != stil.id) 'stilId': stil.id,
          for (final k in stil.stil.keys)
            if (e.stil.containsKey(k)) 's.$k': null,
        };
      },
    );
  }

  /// Abweichende Werte verwerfen: Die Elemente folgen wieder ganz ihrem
  /// Stil.
  static BoardOperation aufStilZuruecksetzen(Szene s, Set<String> ids) =>
      BoardOperation.aendern(
        'Auf Stil zurücksetzen',
        [for (final id in s.teile(ids)) ?s.gespeichert(id)],
        (e) {
          final st = s.stile[e.stilId];
          if (st == null) return const {};
          return {
            for (final k in st.stil.keys)
              if (e.stil.containsKey(k)) 's.$k': null,
          };
        },
      );
}
