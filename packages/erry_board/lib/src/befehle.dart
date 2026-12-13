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
  static List<BoardElement> _sortiert(Szene s, Set<String> ids) => [
    for (final e in s.elemente)
      if (ids.contains(e.id)) ?s.gespeichert(e.id),
  ];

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
    final neu = [
      for (final (i, e) in elemente.indexed)
        BoardElement.ausFeldern(neueId(), {
          ...e.felder,
          'seiteId': seiteId,
          'x': e.x + versatz.dx,
          'y': e.y + versatz.dy,
          'reihenfolge': schluessel[i],
          'geloeschtAm': null,
        }),
    ];
    return (
      BoardOperation.anlegen(neu, jetzt: DateTime.now(), name: name),
      [for (final e in neu) e.id],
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
    final liste = [
      for (final e in _sortiert(s, ids))
        if (!ElementStil.gesperrtVon(e)) e,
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
    final op = BoardOperation.aendern(wie.name, liste, (e) {
      final d = versatz[e.id]!;
      if (d.distanceSquared < 1e-6) return {};
      return {'x': e.x + d.dx, 'y': e.y + d.dy};
    });
    return op.leer ? null : op;
  }
}
