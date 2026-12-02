import 'package:erry_core/erry_core.dart';
import 'package:flutter/painting.dart';

import 'szene.dart';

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
}
