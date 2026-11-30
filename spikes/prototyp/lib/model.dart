import 'dart:ui' as ui;

import 'package:erry_ui/erry_ui.dart';
import 'package:flutter/widgets.dart';

/// Phase-0-Prototyp: bewusst einfaches Datenmodell nur im Speicher.

enum SeitenArt { board, text }

enum ElementArt { bild, pdf, text, notiz }

class BoardElement {
  BoardElement({
    required this.id,
    required this.art,
    required this.rect,
    this.bild,
    this.farben,
    this.text,
    this.untertitel,
  });

  final String id;
  final ElementArt art;
  Rect rect;
  ui.Image? bild;

  /// Platzhalter-„Foto“ als Verlauf, solange kein echtes Bild da ist.
  final List<Color>? farben;
  String? text;
  String? untertitel;

  BoardElement kopie(String neueId) => BoardElement(
    id: neueId,
    art: art,
    rect: rect.shift(const Offset(24, 24)),
    bild: bild?.clone(),
    farben: farben,
    text: text,
    untertitel: untertitel,
  );
}

class Seite {
  Seite({required this.titel, required this.art, this.text = ''});

  String titel;
  final SeitenArt art;
  String text;

  /// Nur für Board-Seiten.
  final List<BoardElement> elemente = [];
  Offset pan = const Offset(80, 60);
  double zoom = 1;
}

class Aufgabe {
  Aufgabe(this.titel, this.datum, {this.ueberfaellig = false});

  final String titel;
  final String datum;
  final bool ueberfaellig;
  bool erledigt = false;
}

class Projekt {
  Projekt({
    required this.name,
    required this.bereich,
    required this.farbe,
    required this.seiten,
    this.abgabe,
    List<Aufgabe>? aufgaben,
  }) : aufgaben = aufgaben ?? [];

  String name;
  final String bereich;
  final ProjektFarbe farbe;
  final List<Seite> seiten;
  final List<Aufgabe> aufgaben;
  final String? abgabe;

  /// Letzter Ort: `null` = Übersicht, sonst Index der Seite (KONZEPT.md, 4).
  int? letzterOrt;

  int get offen => aufgaben.where((a) => !a.erledigt).length;
  int get erledigt => aufgaben.where((a) => a.erledigt).length;
}

/// Zustand der ganzen App.
class AppZustand extends ChangeNotifier {
  AppZustand() {
    projekte = _beispiel();
    aktiv = projekte.first;
  }

  late final List<Projekt> projekte;
  late Projekt aktiv;
  bool seitenleiste = true;
  bool einstellungen = false;
  bool aufgabenPanel = false;
  bool dialogNeu = false;
  int _naechsteId = 100;

  String neueId() => 'e${_naechsteId++}';

  Seite? get seite =>
      aktiv.letzterOrt == null ? null : aktiv.seiten[aktiv.letzterOrt!];

  void oeffne(Projekt p) {
    aktiv = p;
    aufgabenPanel = false;
    notifyListeners();
  }

  void zeigeSeite(int index) {
    if (index < 0 || index >= aktiv.seiten.length) return;
    aktiv.letzterOrt = index;
    notifyListeners();
  }

  void zurUebersicht() {
    aktiv.letzterOrt = null;
    aufgabenPanel = false;
    notifyListeners();
  }

  void umschalten(String was) {
    switch (was) {
      case 'seitenleiste':
        seitenleiste = !seitenleiste;
      case 'einstellungen':
        einstellungen = !einstellungen;
      case 'aufgaben':
        aufgabenPanel = !aufgabenPanel;
      case 'dialog':
        dialogNeu = !dialogNeu;
    }
    notifyListeners();
  }

  void neuesProjekt(String name, String bereich, SeitenArt art) {
    final p = Projekt(
      name: name.trim().isEmpty ? 'Neues Projekt' : name.trim(),
      bereich: bereich,
      farbe: ProjektFarbe.values[projekte.length % ProjektFarbe.values.length],
      seiten: [
        Seite(titel: art == SeitenArt.board ? 'Board' : 'Notizen', art: art),
      ],
    );
    projekte.add(p);
    aktiv = p;
    dialogNeu = false;
    notifyListeners();
  }

  void neueSeite(SeitenArt art) {
    aktiv.seiten.add(
      Seite(
        titel: art == SeitenArt.board
            ? 'Board ${aktiv.seiten.length + 1}'
            : 'Text ${aktiv.seiten.length + 1}',
        art: art,
      ),
    );
    aktiv.letzterOrt = aktiv.seiten.length - 1;
    notifyListeners();
  }

  void aufgabeUmschalten(Aufgabe a) {
    a.erledigt = !a.erledigt;
    notifyListeners();
  }

  void geaendert() => notifyListeners();

  List<Projekt> _beispiel() {
    final moodboard = Seite(titel: 'Moodboard', art: SeitenArt.board);
    moodboard.elemente.addAll([
      BoardElement(
        id: 'a',
        art: ElementArt.bild,
        rect: const Rect.fromLTWH(0, 0, 320, 220),
        farben: const [Color(0xFFCB7550), Color(0xFF9A4E33)],
        untertitel: 'Terrakotta',
      ),
      BoardElement(
        id: 'b',
        art: ElementArt.bild,
        rect: const Rect.fromLTWH(340, 0, 170, 300),
        farben: const [Color(0xFFD3B08A), Color(0xFFBC966E)],
        untertitel: 'Eiche',
      ),
      BoardElement(
        id: 'c',
        art: ElementArt.bild,
        rect: const Rect.fromLTWH(530, 0, 280, 190),
        farben: const [Color(0xFFEDE6DA), Color(0xFF8C6E52)],
        untertitel: 'Raum',
      ),
      BoardElement(
        id: 'd',
        art: ElementArt.bild,
        rect: const Rect.fromLTWH(530, 210, 190, 140),
        farben: const [Color(0xFFB9C6AB), Color(0xFF93A585)],
        untertitel: 'Salbei',
      ),
      BoardElement(
        id: 'e',
        art: ElementArt.bild,
        rect: const Rect.fromLTWH(740, 210, 70, 140),
        farben: const [Color(0xFFE6C984), Color(0xFF8C6A2F)],
        untertitel: 'Messing',
      ),
      BoardElement(
        id: 'f',
        art: ElementArt.text,
        rect: const Rect.fromLTWH(0, 240, 320, 60),
        text: 'Lichtkonzept\nwarm, indirekt, Messing-Akzente',
      ),
      BoardElement(
        id: 'g',
        art: ElementArt.notiz,
        rect: const Rect.fromLTWH(30, 320, 180, 110),
        text: 'Prof: Eingang zu eng, nochmal prüfen',
      ),
    ]);
    return [
      Projekt(
        name: 'Entwerfen 3',
        bereich: 'Uni',
        farbe: ProjektFarbe.ton,
        abgabe: '18. Jan',
        seiten: [
          moodboard,
          Seite(titel: 'Grundriss', art: SeitenArt.board),
          Seite(
            titel: 'Recherche',
            art: SeitenArt.text,
            text:
                'Raumprogramm Hotel-Lobby\n\n'
                'Lobby ca. 120 m², Bar 40 m², Rezeption mit zwei Plätzen.\n'
                'Tageslicht nur von Süden – Lichtkonzept muss das ausgleichen.',
          ),
        ],
        aufgaben: [
          Aufgabe('Grundriss M 1:50', 'Fr'),
          Aufgabe('Materialcollage', 'Mo'),
          Aufgabe('Lichtplanung', 'gestern', ueberfaellig: true),
          Aufgabe('Bestandsaufnahme', 'erledigt')..erledigt = true,
        ],
      ),
      Projekt(
        name: 'Baukonstruktion',
        bereich: 'Uni',
        farbe: ProjektFarbe.petrol,
        seiten: [Seite(titel: 'Mitschrift', art: SeitenArt.text)],
      ),
      Projekt(
        name: 'Erry',
        bereich: 'Apps',
        farbe: ProjektFarbe.graphit,
        seiten: [Seite(titel: 'Ideen', art: SeitenArt.board)],
      ),
      Projekt(
        name: 'Gym',
        bereich: 'Leben',
        farbe: ProjektFarbe.salbei,
        seiten: [
          Seite(
            titel: 'Trainingsplan',
            art: SeitenArt.text,
            text: 'Montag: Push\nMittwoch: Pull\nFreitag: Beine',
          ),
        ],
      ),
    ]..first.letzterOrt = 0;
  }
}

/// Zugriff auf den App-Zustand im Widget-Baum.
class Zustand extends InheritedNotifier<AppZustand> {
  const Zustand({required AppZustand zustand, required super.child, super.key})
    : super(notifier: zustand);

  static AppZustand of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<Zustand>()!.notifier!;
}
