import 'dart:async';
import 'dart:io' show Platform;
import 'dart:math' as math;

import 'package:erry_board/erry_board.dart';
import 'package:erry_core/erry_core.dart';
import 'package:erry_data/erry_data.dart';
import 'package:erry_drive/erry_drive.dart';
import 'package:erry_ui/erry_ui.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:lucide_icons_flutter/lucide_icons_300.dart';
import 'package:super_drag_and_drop/super_drag_and_drop.dart';

import '../umgebung.dart';
import '../drive/drive_dialog.dart';
import '../eingang/eingang_karte.dart' show endungVon;
import '../vorschau/vorschau.dart';
import 'bilder_holen.dart';
import 'datei_dienst.dart';
import 'ebenen_liste.dart';
import 'link_angaben.dart';
import 'link_laden.dart';
import 'einstellungen_panel.dart';
import 'export.dart';
import 'export_dialog.dart';
import 'stil_dialog.dart';
import 'pdf_quelle.dart';

/// Eine Board-Seite im Arbeitsmodus (PHASE-2.md): Elemente aus der
/// Datenbank, gezeichnet von der Board-Engine, mit Werkzeugpalette,
/// Anlegen, Textbearbeitung und Rückgängig.
class BoardSeite extends StatefulWidget {
  const BoardSeite({
    required this.daten,
    required this.projektId,
    required this.seiteId,
    super.key,
  });

  final ErryDaten daten;
  final String projektId;
  final String seiteId;

  @override
  State<BoardSeite> createState() => _BoardSeiteState();
}

class _BoardSeiteState extends State<BoardSeite> {
  late final _szene = Szene(seiteId: widget.seiteId);
  final _kamera = Kamera();
  final _ansicht = GlobalKey<BoardAnsichtState>();
  final _verlauf = Verlauf();
  final _auswahl = Auswahl();

  /// Dekodierte Bilder (KONZEPT.md, 6): auf dem iPhone ein kleineres
  /// Speicherbudget.
  late final _bilder = BildSpeicher(
    laden: _daten.dateiLesen,
    budget: (Platform.isIOS ? 96 : 256) * 1024 * 1024,
  );

  /// PDF-Seiten und -Kacheln (PHASE-2.md, Schritt 6).
  late final _pdfQuelle = PdfQuelle(_daten.dateiLesen);
  late final _pdfs = PdfSpeicher(
    rendern: _pdfQuelle.rendern,
    budget: (Platform.isIOS ? 64 : 192) * 1024 * 1024,
  );

  /// Datei-Karten (PHASE-3.md, Schritt 1): Vorschauen und Öffnen.
  late final _dateiDienst = DateiDienst(_daten);
  late final _vorschauen = BildSpeicher(
    laden: _dateiDienst.vorschau,
    budget: 32 * 1024 * 1024,
  );

  /// Export von Rahmen (PHASE-4.md, Schritt 4).
  late final _export = RahmenExport(
    bilder: _bilder,
    pdfs: _pdfs,
    vorschauen: _vorschauen,
    dateiLesen: _daten.dateiLesen,
  );

  List<BoardElement> get _alleRahmen => [
    for (final e in _szene.elemente)
      if (e.istRahmen && _szene.sichtbarIst(e.id)) e,
  ];

  // Ebenen (PHASE-4.md, Schritt 5) -------------------------------------------

  /// Gewählte Ebene; ohne Wahl die oberste.
  String? _aktiveEbene;
  String get _ebene {
    final ebenen = _szene.ebenen;
    if (ebenen.any((e) => e.id == _aktiveEbene)) return _aktiveEbene!;
    return ebenen.isEmpty ? Szene.grundebene(widget.seiteId) : ebenen.last.id;
  }

  /// Ebene für neue Elemente (die Grundebene heißt: keine).
  String? get _ebeneFuerNeue =>
      _ebene == Szene.grundebene(widget.seiteId) ? null : _ebene;

  Widget _ebenenListe() => EbenenListe(
    ebenen: _szene.ebenen,
    aktiv: _ebene,
    onWahl: (id) => setState(() => _aktiveEbene = id),
    onAendern: (id, name, felder) => unawaited(
      _ausfuehren(BoardBefehle.ebeneAendern(_szene, id, name, felder)),
    ),
    onNeu: () {
      final (op, id) = BoardBefehle.neueEbene(_szene, seiteId: widget.seiteId);
      setState(() => _aktiveEbene = id);
      unawaited(_ausfuehren(op));
    },
    onLoeschen: (id) {
      final op = BoardBefehle.ebeneLoeschen(_szene, id);
      if (op != null) unawaited(_ausfuehren(op));
    },
    onSortieren: (ids) =>
        unawaited(_ausfuehren(BoardBefehle.ebenenSortieren(_szene, ids))),
  );

  // Benannte Stile (PHASE-4.md, Schritt 6) ---------------------------------

  /// Stile für dieses Projekt und die ganze App (ohne Papierkorb).
  List<BenannterStil> get _verfuegbareStile => [
    for (final s in _stile)
      if (s.geloeschtAm == null &&
          (s.projektId == null || s.projektId == widget.projektId))
        s,
  ]..sort((a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()));

  String? get _auswahlStil {
    final a = _ausgewaehlt;
    if (a.isEmpty) return null;
    final id = a.first.stilId;
    return a.every((e) => e.stilId == id) ? id : null;
  }

  int get _abweichend =>
      {for (final e in _ausgewaehlt) ..._szene.abweichungen(e.id).keys}.length;

  Future<void> _stilSpeichern() async {
    final e = _ausgewaehlt.firstOrNull;
    if (e == null) return;
    final wahl = await stilNameFragen(context);
    if (wahl == null) return;
    final stil = BenannterStil(
      id: neueId(),
      name: wahl.name,
      projektId: wahl.projekt ? widget.projektId : null,
      stil: BoardBefehle.stilWerte(e),
    );
    await _daten.stilSetzen(stil);
    await _ausfuehren(BoardBefehle.stilZuweisen(_szene, _auswahl.ids, stil));
  }

  /// Werte des ersten ausgewählten Elements in den Stil übernehmen: Alle
  /// Elemente mit diesem Stil ändern sich mit.
  Future<void> _stilUebernehmen() async {
    final e = _ausgewaehlt.firstOrNull;
    final alt = _szene.stile[_auswahlStil];
    if (e == null || alt == null) return;
    final werte = BoardBefehle.stilWerte(e);
    await _daten.stilSetzen(
      BenannterStil(
        id: alt.id,
        name: alt.name,
        projektId: alt.projektId,
        stil: werte,
      ),
    );
    await _ausfuehren(
      BoardOperation.aendern(
        'In Stil übernehmen',
        [for (final id in _szene.teile(_auswahl.ids)) ?_szene.gespeichert(id)],
        (x) => {
          for (final k in werte.keys)
            if (x.stil.containsKey(k)) 's.$k': null,
        },
      ),
    );
  }

  Future<void> _stilLoeschen() async {
    final st = _szene.stile[_auswahlStil];
    if (st == null) return;
    final ok = await erryDialogZeigen<bool>(
      context,
      titel: 'Stil „${st.name}“ löschen?',
      inhalt: (ctx, schliessen) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            'Elemente mit diesem Stil behalten ihr Aussehen.',
            style: ErryText.oberflaeche.copyWith(
              color: ErryTheme.of(ctx).text1,
            ),
          ),
          Padding(
            padding: const EdgeInsets.only(top: ErrySpace.x6),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                ErryKnopf(label: 'Abbrechen', onTap: schliessen),
                const SizedBox(width: ErrySpace.x2),
                ErryKnopf(
                  label: 'Löschen',
                  aktiv: true,
                  onTap: () => schliessen(true),
                ),
              ],
            ),
          ),
        ],
      ),
    );
    if (ok ?? false) await _daten.stilLoeschen(st.id);
  }

  String? get _auswahlEbene {
    final a = _ausgewaehlt;
    if (a.isEmpty) return null;
    final erste = _szene.ebeneVon(a.first);
    return a.every((e) => _szene.ebeneVon(e) == erste) ? erste : null;
  }

  Future<void> _pdfExportieren(List<BoardElement> rahmen) async {
    if (rahmen.isEmpty) return;
    await exportSichern(
      context,
      name: rahmen.length == 1 ? rahmenName(rahmen.single) : 'Rahmen',
      endung: 'pdf',
      erzeugen: () => _export.pdf(_szene, rahmen),
    );
  }

  Future<void> _bildExportieren(BoardElement rahmen) async {
    final wahl = await bildExportFragen(context, rahmen);
    if (wahl == null || !mounted) return;
    await exportSichern(
      context,
      name: rahmenName(rahmen),
      endung: wahl.jpg ? 'jpg' : 'png',
      erzeugen: () =>
          _export.bild(_szene, rahmen, dpiBild: wahl.dpi, jpg: wahl.jpg),
    );
  }

  /// Link-Karten (PHASE-3.md, Schritt 2): Angaben der Seiten holen. In
  /// Tests ohne Netz.
  late final _linkLader = LinkLader(_daten);

  StreamSubscription<List<BoardElement>>? _abo;
  StreamSubscription<List<BenannterStil>>? _stilAbo;

  /// Alle benannten Stile (auch gelöschte, damit Elemente ihr Aussehen
  /// behalten).
  List<BenannterStil> _stile = const [];
  bool _geladen = false;
  Werkzeug _werkzeug = Werkzeug.auswahl;

  // Freihand (PHASE-4.md, Schritt 8) ----------------------------------------

  /// Standard-Stil für Striche (Farbe, Stärke, Deckkraft).
  Map<String, Object?> _stiftStil = const {};

  Future<void> _stiftLaden() async {
    final s = await _daten.standardStil(ElementArt.freihand, widget.projektId);
    if (mounted) setState(() => _stiftStil = s);
  }

  (Color, double, double) _stiftVorschau(ErryColors c) {
    final e = BoardElement(
      id: '',
      seiteId: widget.seiteId,
      art: ElementArt.freihand,
      x: 0,
      y: 0,
      breite: 1,
      hoehe: 1,
      reihenfolge: '',
      stil: _stiftStil,
    );
    return (
      ElementStil.rahmenFarbeVon(e, c),
      ElementStil.rahmenStaerkeVon(e),
      ElementStil.deckkraftVon(e),
    );
  }

  /// Gezeichneter Strich: vereinfacht, als Element in der aktiven Ebene.
  /// Der Stift bleibt in der Hand.
  Future<void> _gezeichnet(List<Offset> punkte) async {
    final (r, werte) = Freihand.aus(
      punkte,
      ErryBoard.stiftGlaettung / _kamera.zoom,
    );
    final e = BoardElement(
      id: neueId(),
      seiteId: widget.seiteId,
      art: ElementArt.freihand,
      x: r.left,
      y: r.top,
      breite: r.width,
      hoehe: r.height,
      reihenfolge: await _daten.elementReihenfolgeOben(widget.seiteId),
      stil: {..._stiftStil, ElementStil.punkte: werte},
      ebene: _ebeneFuerNeue,
    );
    await _ausfuehren(
      BoardOperation.anlegen(
        BoardBefehle.rahmenZuordnen(_szene, [e]),
        jetzt: DateTime.now(),
        name: 'Zeichnen',
      ),
    );
  }

  void _radiert(Set<String> ids) => unawaited(
    _ausfuehren(
      BoardOperation.loeschen([
        for (final id in ids) ?_szene.gespeichert(id),
      ], jetzt: DateTime.now()),
    ),
  );

  /// Element, dessen Text gerade bearbeitet wird.
  String? _bearbeitet;

  /// Neu angelegtes Element, das bearbeitet werden soll, sobald es aus der
  /// Datenbank zurückkommt.
  String? _bearbeitenSobaldDa;

  ErryDaten get _daten => widget.daten;

  /// Zuletzt gesehener Ausschnitt dieser Seite (nur auf diesem Gerät):
  /// Board-Punkt in der Mitte und Zoom.
  String get _ansichtSchluessel => 'ansicht.${widget.seiteId}';
  Timer? _ansichtMerken;

  /// Verknüpfte Drive-Dateien regelmäßig auf neue Stände prüfen
  /// (PHASE-3.md, Schritt 5).
  Timer? _driveTakt;
  bool _drivePrueft = false;
  List<BoardElement> _alle = const [];
  static const _driveAbstand = Duration(minutes: 3);
  bool _ansichtBereit = false;

  /// Zuletzt gemessene Größe (beim Schließen ist das Board schon weg).
  Size? _letzteGroesse;

  Size? get _boardGroesse {
    final box = _ansicht.currentContext?.findRenderObject() as RenderBox?;
    return box != null && box.hasSize ? box.size : null;
  }

  void _kameraBewegt() {
    _letzteGroesse = _boardGroesse ?? _letzteGroesse;
    _ansichtMerken?.cancel();
    _ansichtMerken = Timer(
      const Duration(milliseconds: 400),
      _ansichtSpeichern,
    );
  }

  void _ansichtSpeichern() {
    final g = _letzteGroesse;
    if (g == null || !_ansichtBereit) return;
    final m = _kamera.bildZuWelt(g.center(Offset.zero));
    unawaited(
      _daten.lokalSchreiben(
        _ansichtSchluessel,
        '${m.dx.toStringAsFixed(1)},${m.dy.toStringAsFixed(1)},'
        '${_kamera.zoom.toStringAsFixed(4)}',
      ),
    );
  }

  @override
  void initState() {
    super.initState();
    _stilAbo = _daten.stile().listen((liste) {
      if (!mounted) return;
      setState(() {
        _stile = liste;
        _szene.stile = {for (final s in liste) s.id: s};
      });
    });
    _abo = _daten.elemente(widget.seiteId).listen((liste) {
      if (!mounted) return;
      setState(() {
        _szene.aktualisieren(liste);
        // Gelöschtes (auch von anderen Geräten) aus der Auswahl nehmen.
        _auswahl.bereinigen((id) => _szene.element(id) != null);
        final neu = _bearbeitenSobaldDa;
        if (neu != null && _szene.element(neu) != null) {
          _bearbeitet = neu;
          _bearbeitenSobaldDa = null;
        }
      });
      _linksVervollstaendigen(liste);
      _alle = liste;
      if (!_geladen) {
        _geladen = true;
        unawaited(_driveAktualisieren());
        _driveTakt = Timer.periodic(
          _driveAbstand,
          (_) => unawaited(_driveAktualisieren()),
        );
        WidgetsBinding.instance.addPostFrameCallback(
          (_) => unawaited(_startAnsicht()),
        );
      }
    });
  }

  /// Holt Titel und Vorschaubild für Link-Karten, die noch keine haben
  /// (neu oder bisher offline). Nicht rückgängig zu machen: Es ist kein
  /// Schritt des Nutzers.
  void _linksVervollstaendigen(List<BoardElement> liste) {
    for (final e in liste) {
      if (e.art != ElementArt.link ||
          e.stil[ElementStil.linkStand] == 'fertig' ||
          !LinkLader.anfangen(e.id)) {
        continue;
      }
      unawaited(_linkHolen(e));
    }
  }

  /// Holt neue Stände verknüpfter Drive-Dateien (beim Öffnen und alle paar
  /// Minuten). Kein Schritt des Nutzers, darum nicht rückgängig zu machen.
  /// Ohne Anmeldung oder offline passiert nichts.
  Future<void> _driveAktualisieren() async {
    final browser = Umgebung.dienste_(context).driveBrowser;
    if (browser == null || _drivePrueft) return;
    _drivePrueft = true;
    try {
      for (final e in _alle.where(ElementStil.verknuepft)) {
        final id = e.stil[ElementStil.driveId]! as String;
        final stand = await browser.stand(id);
        if (stand == null || !mounted) continue;
        if (stand.version == e.stil[ElementStil.driveStand]) continue;
        final inhalt = await browser.inhalt(stand);
        final datei = await _daten.dateiAblegen(
          inhalt,
          endungVon(stand.dateiname),
        );
        final jetzt = _szene.element(e.id);
        if (jetzt == null || !mounted) continue;
        await _daten.boardAnwenden(
          BoardOperation.aendern(
            'Drive-Stand',
            [jetzt],
            (_) => {
              'datei': datei,
              'inhalt': stand.dateiname,
              's.${ElementStil.driveStand}': stand.version,
              's.${ElementStil.bytes}': inhalt.length,
              if (stand.link != null) 's.${ElementStil.driveLink}': stand.link,
            },
          ),
        );
      }
    } on DriveFehler {
      // Offline oder abgemeldet: beim nächsten Mal wieder.
    } finally {
      _drivePrueft = false;
    }
  }

  /// „Aus Google Drive“ (Palette): importieren oder verknüpfen.
  Future<void> _ausDrive() async {
    final browser = Umgebung.dienste_(context).driveBrowser;
    if (browser == null) return;
    final r = await driveBrowserZeigen(context, browser);
    if (r == null || !mounted) return;
    if (r.verknuepft) {
      await _dateienHinzufuegen(const [], verknuepft: r.dateien);
    } else {
      await _dateienHinzufuegen([
        for (final d in r.dateien) RohDatei(d.inhalt, d.eintrag.dateiname),
      ]);
    }
  }

  Future<void> _linkHolen(BoardElement e) async {
    final felder = await _linkLader.laden(e.inhalt, praefix: 's.');
    if (felder == null || !mounted) return;
    final jetzt = _szene.element(e.id);
    if (jetzt == null) return;
    await _daten.boardAnwenden(
      BoardOperation.aendern('Link-Vorschau', [jetzt], (_) => felder),
    );
  }

  /// Beim Öffnen: der zuletzt gesehene Ausschnitt; beim ersten Mal alles
  /// zeigen bzw. leeres Board mittig bei 100 %.
  Future<void> _startAnsicht() async {
    final gemerkt = await _daten.lokalLesen(_ansichtSchluessel);
    final groesse = _boardGroesse;
    if (!mounted || groesse == null) return;
    final teile = gemerkt?.split(',').map(double.tryParse).toList();
    if (teile != null && teile.length == 3 && !teile.contains(null)) {
      final zoom = Kamera.begrenzen(teile[2]!);
      final mitte = Offset(teile[0]!, teile[1]!);
      _kamera.setzen(groesse.center(Offset.zero) - mitte * zoom, zoom);
    } else if (_szene.gesamt case final g?) {
      final (pan, zoom) = Kamera.eingepasst(g, groesse);
      _kamera.setzen(pan, zoom);
    } else {
      _kamera.setzen(groesse.center(Offset.zero), 1);
    }
    _ansichtBereit = true;
    _kamera.addListener(_kameraBewegt);
  }

  @override
  void dispose() {
    _abo?.cancel();
    _stilAbo?.cancel();
    if (_ansichtMerken?.isActive ?? false) {
      _ansichtMerken!.cancel();
      _ansichtSpeichern();
    }
    _kamera.dispose();
    _auswahl.dispose();
    _bilder.dispose();
    _pdfs.dispose();
    _vorschauen.dispose();
    _linkLader.schliessen();
    _driveTakt?.cancel();
    _pdfQuelle.schliessen();
    super.dispose();
  }

  // -------------------------------------------------------------------------
  // Operationen
  // -------------------------------------------------------------------------

  Future<void> _ausfuehren(BoardOperation op) async {
    if (op.leer) return;
    await _daten.boardAnwenden(op);
    _verlauf.merken(op);
  }

  Future<void> _zurueck() async {
    final op = _verlauf.zurueck();
    if (op != null) await _daten.boardAnwenden(op);
  }

  Future<void> _vor() async {
    final op = _verlauf.vor();
    if (op != null) await _daten.boardAnwenden(op);
  }

  /// Legt ein Element mit dem aktuellen Werkzeug in [r] an (Board-
  /// Koordinaten); Text und Notiz gehen gleich ins Bearbeiten.
  Future<void> _anlegen(Rect r) async {
    final w = _werkzeug;
    final art = w.art;
    if (art == null) return;
    if (art == ElementArt.rahmen) {
      // Rahmen: unter allem anderen, nimmt auf, was schon darin liegt.
      final (op, id) = BoardBefehle.rahmenAnlegen(
        _szene,
        r,
        seiteId: widget.seiteId,
        stil: await _daten.standardStil(art, widget.projektId),
        ebene: _ebeneFuerNeue,
      );
      setState(() => _werkzeug = Werkzeug.auswahl);
      await _ausfuehren(op);
      _auswahl.setzen({id});
      return;
    }
    var e = BoardElement(
      id: neueId(),
      seiteId: widget.seiteId,
      art: art,
      x: r.left,
      y: r.top,
      breite: r.width,
      hoehe: r.height,
      reihenfolge: await _daten.elementReihenfolgeOben(widget.seiteId),
      inhalt: art == ElementArt.form ? w.formInhalt : '',
      stil: {
        ...await _daten.standardStil(art, widget.projektId),
        if (w == Werkzeug.pfeil) ElementStil.ende: 'pfeil',
      },
      ebene: _ebeneFuerNeue,
    );
    // Linien von Element zu Element hängen gleich als Verbinder daran
    // (PHASE-4.md, 7).
    if (w.zeichnetLinie) {
      final dock = {
        ...Verbinder.andocken(_szene, e, r.topLeft, anfang: true),
        ...Verbinder.andocken(_szene, e, r.bottomRight, anfang: false),
      };
      e = BoardElement.ausFeldern(e.id, {
        ...e.felder,
        for (final x in dock.entries)
          if (x.value != null) x.key: x.value,
      });
    }
    // Nach dem Anlegen zurück zur Auswahl (wie in Freeform).
    setState(() {
      _werkzeug = Werkzeug.auswahl;
      if (art == ElementArt.text || art == ElementArt.notiz) {
        _bearbeitenSobaldDa = e.id;
      }
    });
    await _ausfuehren(
      BoardOperation.anlegen(
        BoardBefehle.rahmenZuordnen(_szene, [e]),
        jetzt: DateTime.now(),
      ),
    );
    _auswahl.setzen({e.id});
  }

  /// Legt Bilder, PDF-Seiten, Dateien und Links aufs Board, nebeneinander
  /// mittig um [mitte] (Board-Koordinaten; ohne: Mitte der Ansicht). Ein
  /// Schritt zum Rückgängigmachen; kommt es aus dem Eingang, wird
  /// [eingang] im selben Schritt als einsortiert markiert. Gibt zurück, ob
  /// etwas hinzukam.
  Future<bool> _dateienHinzufuegen(
    List<RohDatei> roh, {
    List<Uri> links = const [],
    List<DriveDatei> verknuepft = const [],
    Offset? mitte,
    EingangEintrag? eingang,
  }) async {
    final standardBild = await _daten.standardStil(
      ElementArt.bild,
      widget.projektId,
    );
    final standardPdf = await _daten.standardStil(
      ElementArt.pdf,
      widget.projektId,
    );
    final standardDatei = await _daten.standardStil(
      ElementArt.datei,
      widget.projektId,
    );
    // Jedes Stück: Größe auf dem Board und wie das Element entsteht.
    final stuecke =
        <(Size, Future<BoardElement> Function(double x, double y, String r))>[];
    for (final r in roh) {
      if (PdfQuelle.istPdf(r.inhalt, r.name)) {
        final seiten = await PdfQuelle.seiten(r.inhalt);
        if (seiten == null || seiten.isEmpty || !mounted) continue;
        var anzahl = 1;
        if (seiten.length > 1) {
          final alle = await _seitenFragen(r.name, seiten.length);
          if (alle == null) continue;
          if (alle) anzahl = seiten.length;
        }
        final datei = await _daten.dateiAblegen(r.inhalt, 'pdf');
        final name = r.name.toLowerCase().endsWith('.pdf')
            ? r.name.substring(0, r.name.length - 4)
            : r.name;
        for (var i = 0; i < anzahl; i++) {
          final s = seiten[i];
          // Längere Seite höchstens pdfGroesse, kleine Seiten in Punkten.
          final f = math.min(
            1.0,
            ErryBoard.pdfGroesse / math.max(s.breite, s.hoehe),
          );
          final g = Size(s.breite * f, s.hoehe * f);
          stuecke.add((
            g,
            (x, y, reihenfolge) async => BoardElement(
              id: neueId(),
              seiteId: widget.seiteId,
              art: ElementArt.pdf,
              x: x,
              y: y,
              breite: g.width,
              hoehe: g.height,
              reihenfolge: reihenfolge,
              inhalt: anzahl > 1 ? '$name · Seite ${i + 1}' : name,
              datei: datei,
              stil: {...standardPdf, 'seite': i},
            ),
          ));
        }
        continue;
      }
      final b = await bildVorbereiten(r);
      if (b == null) {
        // Alles andere wird eine Datei-Karte (PHASE-3.md, Schritt 1).
        if (r.inhalt.isEmpty) continue;
        const g = ErryBoard.dateiGroesse;
        stuecke.add((
          g,
          (x, y, reihenfolge) async => BoardElement(
            id: neueId(),
            seiteId: widget.seiteId,
            art: ElementArt.datei,
            x: x,
            y: y,
            breite: g.width,
            hoehe: g.height,
            reihenfolge: reihenfolge,
            inhalt: r.name,
            datei: await _daten.dateiAblegen(r.inhalt, r.endung),
            stil: {...standardDatei, ElementStil.bytes: r.inhalt.length},
          ),
        ));
        continue;
      }
      // Längere Seite höchstens bildGroesse, kleine Bilder in Pixelgröße.
      final f = math.min(
        1.0,
        ErryBoard.bildGroesse / math.max(b.breite, b.hoehe),
      );
      final g = Size(b.breite * f, b.hoehe * f);
      stuecke.add((
        g,
        (x, y, reihenfolge) async {
          final datei = await _daten.dateiAblegen(b.inhalt, b.endung);
          final original = b.original;
          final originalDatei = original == null
              ? null
              : await _daten.dateiAblegen(original.inhalt, original.endung);
          return BoardElement(
            id: neueId(),
            seiteId: widget.seiteId,
            art: ElementArt.bild,
            x: x,
            y: y,
            breite: g.width,
            hoehe: g.height,
            reihenfolge: reihenfolge,
            inhalt: b.name,
            datei: datei,
            stil: {...standardBild, 'original': ?originalDatei},
          );
        },
      ));
    }
    // Verknüpfte Drive-Dateien: immer Datei-Karten mit Drive-Zeichen.
    for (final d in verknuepft) {
      const g = ErryBoard.dateiGroesse;
      final e = d.eintrag;
      stuecke.add((
        g,
        (x, y, reihenfolge) async => BoardElement(
          id: neueId(),
          seiteId: widget.seiteId,
          art: ElementArt.datei,
          x: x,
          y: y,
          breite: g.width,
          hoehe: g.height,
          reihenfolge: reihenfolge,
          inhalt: e.dateiname,
          datei: await _daten.dateiAblegen(d.inhalt, endungVon(e.dateiname)),
          stil: {
            ...standardDatei,
            ElementStil.bytes: d.inhalt.length,
            ElementStil.driveId: e.id,
            ElementStil.driveStand: ?e.version,
            ElementStil.drivePfad: ?d.pfad,
            ElementStil.driveLink: ?e.link,
          },
        ),
      ));
    }
    // Links werden Link-Karten; Titel und Bild kommen danach aus dem Netz.
    if (links.isNotEmpty) {
      final standardLink = await _daten.standardStil(
        ElementArt.link,
        widget.projektId,
      );
      for (final l in links) {
        const g = ErryBoard.linkGroesse;
        stuecke.add((
          g,
          (x, y, reihenfolge) async => BoardElement(
            id: neueId(),
            seiteId: widget.seiteId,
            art: ElementArt.link,
            x: x,
            y: y,
            breite: g.width,
            hoehe: g.height,
            reihenfolge: reihenfolge,
            inhalt: l.toString(),
            // Aus dem Eingang: schon geholte Angaben und Bild mitnehmen.
            datei: eingang?.datei,
            stil: {
              ...standardLink,
              for (final k in [
                ElementStil.titel,
                ElementStil.beschreibung,
                ElementStil.linkStand,
              ])
                k: ?eingang?.angaben[k],
            },
          ),
        ));
      }
    }
    if (stuecke.isEmpty || !mounted) return false;
    final box = context.findRenderObject() as RenderBox?;
    final ort =
        mitte ??
        _kamera.bildZuWelt(
          box != null && box.hasSize
              ? box.size.center(Offset.zero)
              : Offset.zero,
        );
    final gesamt =
        stuecke.fold<double>(0, (s, t) => s + t.$1.width) +
        ErryBoard.bildAbstand * (stuecke.length - 1);
    var x = ort.dx - gesamt / 2;
    var reihenfolge = await _daten.elementReihenfolgeOben(widget.seiteId);
    final neu = <BoardElement>[];
    for (final (g, bauen) in stuecke) {
      neu.add(await bauen(x, ort.dy - g.height / 2, reihenfolge));
      x += g.width + ErryBoard.bildAbstand;
      reihenfolge = zwischen(reihenfolge, null);
    }
    if (!mounted) return false;
    setState(() => _werkzeug = Werkzeug.auswahl);
    final nurBilder = neu.every((e) => e.art == ElementArt.bild);
    final nurPdf = neu.every((e) => e.art == ElementArt.pdf);
    final nurLinks = neu.every((e) => e.art == ElementArt.link);
    final jetzt = DateTime.now();
    final ebene = _ebeneFuerNeue;
    final anlegen = BoardOperation.anlegen(
      BoardBefehle.rahmenZuordnen(_szene, [
        for (final e in neu)
          BoardElement.ausFeldern(e.id, {...e.felder, 'ebene': ebene}),
      ]),
      jetzt: jetzt,
      name: nurBilder
          ? (neu.length == 1 ? 'Bild hinzufügen' : 'Bilder hinzufügen')
          : nurPdf
          ? 'PDF hinzufügen'
          : nurLinks
          ? (neu.length == 1 ? 'Link hinzufügen' : 'Links hinzufügen')
          : verknuepft.isNotEmpty
          ? 'Verknüpfen'
          : 'Dateien hinzufügen',
    );
    await _ausfuehren(
      eingang == null
          ? anlegen
          : BoardOperation('Einsortieren', [
              ...anlegen.aenderungen,
              ElementAenderung(
                eingang.id,
                tabelle: EingangEintrag.tabelle,
                vorher: const {'einsortiertAm': null},
                nachher: {'einsortiertAm': jetzt.toIso8601String()},
              ),
            ]),
    );
    _auswahl.setzen([for (final e in neu) e.id]);
    return true;
  }

  /// Fragt bei PDFs mit mehreren Seiten: nur die erste (false) oder alle
  /// nebeneinander (true)? Null: abgebrochen.
  Future<bool?> _seitenFragen(
    String name,
    int anzahl,
  ) => erryDialogZeigen<bool>(
    context,
    titel: 'PDF einfügen',
    inhalt: (ctx, schliessen) => Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          '„$name“ hat $anzahl Seiten.',
          style: ErryText.oberflaeche.copyWith(color: ErryTheme.of(ctx).text1),
        ),
        Padding(
          padding: const EdgeInsets.only(top: ErrySpace.x6),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              ErryKnopf(label: 'Abbrechen', onTap: schliessen),
              const SizedBox(width: ErrySpace.x2),
              ErryKnopf(label: 'Erste Seite', onTap: () => schliessen(false)),
              const SizedBox(width: ErrySpace.x2),
              ErryKnopf(
                label: 'Alle $anzahl Seiten',
                aktiv: true,
                onTap: () => schliessen(true),
              ),
            ],
          ),
        ),
      ],
    ),
  );

  Future<void> _bildAuswaehlen() async {
    final roh = await dateienAuswaehlen();
    if (roh.isNotEmpty) await _dateienHinzufuegen(roh);
  }

  /// ⌘V: Bilder aus der Zwischenablage haben Vorrang vor kopierten
  /// Board-Elementen (Erry schreibt beim Kopieren immer Text hinein).
  Future<bool> _systemEinfuegen() async {
    final roh = await dateienAusZwischenablage();
    if (roh.isNotEmpty) return _dateienHinzufuegen(roh);
    // Ein kopierter Link wird zur Link-Karte, außer es ist Errys eigene
    // Kopie (dann fügt das Board die Elemente selbst ein).
    final text = (await Clipboard.getData(Clipboard.kTextPlain))?.text;
    if (text == null || text == _ansicht.currentState?.zuletztKopiert) {
      return false;
    }
    final link = LinkAngaben.linkAus(text);
    if (link == null) return false;
    return _dateienHinzufuegen(const [], links: [link]);
  }

  Future<void> _abgelegt(PerformDropEvent e) async {
    final mitte = _kamera.bildZuWelt(e.position.local);
    final roh = <RohDatei>[];
    final links = <Uri>[];
    for (final item in e.session.items) {
      final leser = item.dataReader;
      if (leser == null) continue;
      switch (await ablageAus(leser)) {
        case final RohDatei d:
          roh.add(d);
        case final Uri u:
          links.add(u);
      }
    }
    if (roh.isNotEmpty || links.isNotEmpty) {
      await _dateienHinzufuegen(roh, links: links, mitte: mitte);
    }
  }

  /// Karten aus der Eingangs-Spalte aufs Board ziehen (PHASE-3.md,
  /// Schritt 3): Sie landen dort, wo losgelassen wird.
  Widget _ausDemEingang(Widget kind) => DragTarget<EingangEintrag>(
    onAcceptWithDetails: (d) {
      final box = context.findRenderObject() as RenderBox?;
      if (box == null) return;
      final welt = _kamera.bildZuWelt(box.globalToLocal(d.offset));
      unawaited(_einsortieren(d.data, welt));
    },
    builder: (context, _, _) => kind,
  );

  Future<void> _einsortieren(EingangEintrag e, Offset welt) async {
    // Danach gelten die Tasten des Boards (⌘Z holt es zurück).
    _ansicht.currentState?.fokussieren();
    if (e.art == EingangArt.link) {
      final link = LinkAngaben.linkAus(e.inhalt);
      if (link == null) return;
      await _dateienHinzufuegen(
        const [],
        links: [link],
        mitte: welt,
        eingang: e,
      );
      return;
    }
    final d = e.datei;
    final bytes = d == null ? null : await _daten.dateiLesen(d);
    if (bytes == null || !mounted) return;
    await _dateienHinzufuegen(
      [RohDatei(bytes, e.inhalt)],
      mitte: welt,
      eingang: e,
    );
  }

  /// Bilder aus Finder, Explorer oder Browser hineinziehen. In Widget-Tests
  /// fehlt der native Teil dafür, dort ohne.
  Widget _ablegbar(Widget kind) {
    if (Platform.environment.containsKey('FLUTTER_TEST')) return kind;
    return DropRegion(
      formats: dateiFormate,
      hitTestBehavior: HitTestBehavior.opaque,
      onDropOver: (e) =>
          e.session.allowedOperations.contains(DropOperation.copy)
          ? DropOperation.copy
          : DropOperation.none,
      onPerformDrop: _abgelegt,
      child: kind,
    );
  }

  void _tippen(Offset welt, BoardElement? treffer) {
    // Läuft gerade ein Textfeld, hat der Klick es schon beendet (das Board
    // holt sich beim Drücken den Fokus).
    if (_bearbeitet != null) return;
    final k = HardwareKeyboard.instance;
    if (treffer?.art == ElementArt.link &&
        (Platform.isMacOS ? k.isMetaPressed : k.isControlPressed)) {
      unawaited(_linkOeffnen(treffer!));
      return;
    }
    if (_werkzeug != Werkzeug.auswahl) {
      unawaited(_anlegen(_werkzeug.standard(welt)));
    }
  }

  /// Karten, die sich in einem anderen Programm öffnen lassen (⌘O,
  /// Kontextmenü; Datei-, Link- und PDF-Karten auch per Doppelklick).
  static bool _oeffenbar(BoardElement e) => const {
    ElementArt.datei,
    ElementArt.link,
    ElementArt.pdf,
    ElementArt.bild,
  }.contains(e.art);

  void _oeffnen(BoardElement e) =>
      unawaited(e.art == ElementArt.link ? _linkOeffnen(e) : _dateiOeffnen(e));

  /// Bild, PDF, Datei oder Link zum Ansehen in Erry (Feedback-Runde 1).
  Ansicht _ansehen(BoardElement e) =>
      Ansicht.element(e, oeffnen: () => _oeffnen(e));

  void _vorschau(BoardElement e) =>
      vorschauZeigen(context, Umgebung.daten(context), _ansehen(e));

  /// Leertaste kurz gedrückt (ohne das Board zu verschieben): Quick Look
  /// für die gewählte Karte. Gedrückt halten und ziehen verschiebt weiter.
  Offset? _leerStart;
  DateTime? _leerSeit;
  KeyEventResult _leertaste(FocusNode _, KeyEvent k) {
    if (k.logicalKey != LogicalKeyboardKey.space) return KeyEventResult.ignored;
    if (k is KeyDownEvent) {
      _leerStart = _kamera.pan;
      _leerSeit = DateTime.now();
    } else if (k is KeyUpEvent) {
      final start = _leerStart;
      final seit = _leerSeit;
      _leerStart = null;
      final a = _ausgewaehlt;
      if (start != null &&
          seit != null &&
          _bearbeitet == null &&
          (start - _kamera.pan).distance < 1 &&
          DateTime.now().difference(seit) < ErryMotion.leertasteTippen &&
          a.length == 1 &&
          _oeffenbar(a.single)) {
        unawaited(
          leertaste(context, Umgebung.daten(context), _ansehen(a.single)),
        );
      }
    }
    return KeyEventResult.ignored;
  }

  void _doppelTippen(Offset welt, BoardElement? treffer) {
    if (treffer != null && _oeffenbar(treffer)) {
      _vorschau(treffer);
    } else if (treffer != null &&
        ElementStil.hatText(treffer) &&
        !ElementStil.gesperrtVon(treffer)) {
      setState(() => _bearbeitet = treffer.id);
    } else if (treffer == null && _werkzeug == Werkzeug.auswahl) {
      // Doppelklick auf freie Fläche: neuer Text dort (wie in Freeform).
      setState(() => _werkzeug = Werkzeug.text);
      unawaited(_anlegen(Werkzeug.text.standard(welt)));
    }
  }

  Future<void> _linkOeffnen(BoardElement e) async {
    final link = LinkAngaben.linkAus(e.inhalt);
    if (link != null) await _dateiDienst.linkOeffnen(link);
  }

  Future<void> _dateiOeffnen(BoardElement e) async {
    final ok = await _dateiDienst.oeffnen(e);
    if (ok || !mounted) return;
    await erryDialogZeigen<void>(
      context,
      titel: 'Datei öffnen',
      inhalt: (ctx, schliessen) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            '„${e.inhalt}“ ließ sich nicht öffnen. Vielleicht ist sie auf '
            'diesem Gerät noch nicht geladen.',
            style: ErryText.oberflaeche.copyWith(
              color: ErryTheme.of(ctx).text1,
            ),
          ),
          Padding(
            padding: const EdgeInsets.only(top: ErrySpace.x6),
            child: Align(
              alignment: Alignment.centerRight,
              child: ErryKnopf(label: 'OK', aktiv: true, onTap: schliessen),
            ),
          ),
        ],
      ),
    );
  }

  void _aufgezogen(Offset start, Offset ende) {
    if (_werkzeug.zeichnetLinie) {
      // Linie: Rechteck von Start bis Ende; die Diagonale ist die Linie.
      final r = Rect.fromLTRB(start.dx, start.dy, ende.dx, ende.dy);
      unawaited(_anlegen(r));
      return;
    }
    final r = Rect.fromPoints(start, ende);
    final klein =
        math.max(r.width, r.height) * _kamera.zoom < ErryBoard.aufziehenMin;
    unawaited(_anlegen(klein ? _werkzeug.standard(start) : r));
  }

  void _textFertig(String text, double hoehe) {
    final id = _bearbeitet;
    setState(() => _bearbeitet = null);
    _ansicht.currentState?.fokussieren();
    final e = id == null ? null : _szene.gespeichert(id);
    if (e == null) return;
    // Die beim Tippen gezeigte Höhe stehen lassen, bis gespeichert ist.
    _szene.vorschauBisZumNaechstenStand();
    if (e.art == ElementArt.text && text.trim().isEmpty) {
      // Leerer Text verschwindet (in den Papierkorb, rückgängig möglich).
      unawaited(
        _ausfuehren(BoardOperation.loeschen([e], jetzt: DateTime.now())),
      );
      return;
    }
    unawaited(
      _ausfuehren(
        BoardOperation.aendern('Text', [e], (x) {
          return {
            if (x.inhalt != text) 'inhalt': text,
            if (x.art == ElementArt.text &&
                (x.hoehe - (hoehe + 2 * ElementStil.innenabstandVon(x))).abs() >
                    0.5)
              'hoehe': hoehe + 2 * ElementStil.innenabstandVon(x),
          };
        }),
      ),
    );
  }

  // -------------------------------------------------------------------------
  // Kontextmenü
  // -------------------------------------------------------------------------

  static bool get _mac =>
      defaultTargetPlatform == TargetPlatform.macOS ||
      defaultTargetPlatform == TargetPlatform.iOS;

  /// Kürzel zum Anzeigen: „⌘D“ auf dem Mac, „Strg+D“ auf Windows.
  static String kuerzel(String taste, {bool shift = false}) => _mac
      ? '${shift ? '⇧' : ''}⌘$taste'
      : 'Strg+${shift ? 'Umschalt+' : ''}$taste';

  void _kontextmenue(Offset global, BoardElement? treffer) {
    final a = _ansicht.currentState;
    if (a == null) return;
    final auswahl = _ausgewaehlt;
    if (auswahl.isEmpty) {
      erryMenueZeigen(context, global, [
        MenueEintrag(
          'Einfügen',
          () => unawaited(a.einfuegen()),
          icon: LucideIcons300.clipboardPaste,
          kuerzel: kuerzel('V'),
        ),
        MenueEintrag(
          'Alles auswählen',
          a.allesAuswaehlen,
          icon: LucideIcons300.boxSelect,
          kuerzel: kuerzel('A'),
        ),
        MenueEintrag(
          'Alles zeigen',
          a.allesZeigen,
          icon: LucideIcons300.scan,
          kuerzel: '⇧1',
          trennerDavor: true,
        ),
        if (_alleRahmen.isNotEmpty)
          MenueEintrag(
            _alleRahmen.length == 1
                ? 'Rahmen als PDF exportieren …'
                : 'Alle ${_alleRahmen.length} Rahmen als PDF …',
            () => unawaited(_pdfExportieren(_alleRahmen)),
            icon: LucideIcons300.fileDown,
            trennerDavor: true,
          ),
      ]);
      return;
    }
    final gesperrt = auswahl.every(ElementStil.gesperrtVon);
    final einzeln = auswahl.length == 1 ? auswahl.single : null;
    erryMenueZeigen(context, global, [
      if (einzeln != null && _oeffenbar(einzeln))
        MenueEintrag(
          'Vorschau',
          () => _vorschau(einzeln),
          icon: LucideIcons300.eye,
          kuerzel: 'Leertaste',
        ),
      if (einzeln != null && _oeffenbar(einzeln))
        MenueEintrag(
          einzeln.art == ElementArt.link
              ? 'Link öffnen'
              : ElementStil.verknuepft(einzeln)
              ? 'Im Drive öffnen'
              : 'Öffnen',
          () => _oeffnen(einzeln),
          icon: LucideIcons300.externalLink,
          kuerzel: kuerzel('O'),
        ),
      if (einzeln?.art == ElementArt.link)
        MenueEintrag(
          'Link kopieren',
          () => unawaited(
            Clipboard.setData(ClipboardData(text: einzeln!.inhalt.trim())),
          ),
          icon: LucideIcons300.link,
        ),
      if (einzeln != null && ElementStil.verknuepft(einzeln) && !gesperrt)
        MenueEintrag(
          'Verknüpfung lösen',
          () => _panelAendern('Verknüpfung lösen', {
            for (final k in const [
              ElementStil.driveId,
              ElementStil.driveStand,
              ElementStil.drivePfad,
              ElementStil.driveLink,
            ])
              's.$k': null,
          }),
          icon: LucideIcons300.unlink,
        ),
      if (einzeln != null && einzeln.istRahmen) ...[
        MenueEintrag(
          'Als PDF exportieren …',
          () => unawaited(_pdfExportieren([einzeln])),
          icon: LucideIcons300.fileDown,
        ),
        MenueEintrag(
          'Als Bild exportieren …',
          () => unawaited(_bildExportieren(einzeln)),
          icon: LucideIcons300.imageDown,
        ),
      ],
      if (einzeln != null && ElementStil.hatText(einzeln) && !gesperrt)
        MenueEintrag(
          'Text bearbeiten',
          () => setState(() => _bearbeitet = einzeln.id),
          icon: LucideIcons300.textCursorInput,
        ),
      MenueEintrag(
        'Kopieren',
        a.kopieren,
        icon: LucideIcons300.copy,
        kuerzel: kuerzel('C'),
      ),
      if (!gesperrt)
        MenueEintrag(
          'Ausschneiden',
          () => a.kopieren(ausschneiden: true),
          icon: LucideIcons300.scissors,
          kuerzel: kuerzel('X'),
        ),
      MenueEintrag(
        'Duplizieren',
        a.duplizieren,
        icon: LucideIcons300.copyPlus,
        kuerzel: kuerzel('D'),
      ),
      if (_auswahl.ids.length > 1 && !gesperrt)
        MenueEintrag(
          'Gruppieren',
          a.gruppieren,
          icon: LucideIcons300.group,
          kuerzel: kuerzel('G'),
          trennerDavor: true,
        ),
      if (_auswahl.ids.any((id) => _szene.element(id)?.istGruppe ?? false) &&
          !gesperrt)
        MenueEintrag(
          'Gruppierung aufheben',
          a.aufloesen,
          icon: LucideIcons300.ungroup,
          kuerzel: kuerzel('G', shift: true),
          trennerDavor: _auswahl.ids.length < 2,
        ),
      MenueEintrag(
        'Nach vorne',
        a.nachVorne,
        icon: LucideIcons300.bringToFront,
        kuerzel: kuerzel('F', shift: true),
        trennerDavor: true,
      ),
      MenueEintrag(
        'Nach hinten',
        a.nachHinten,
        icon: LucideIcons300.sendToBack,
        kuerzel: kuerzel('B', shift: true),
      ),
      MenueEintrag(
        gesperrt ? 'Entsperren' : 'Sperren',
        () => _panelAendern(gesperrt ? 'Entsperren' : 'Sperren', {
          's.${ElementStil.gesperrt}': gesperrt ? null : true,
        }),
        icon: gesperrt ? LucideIcons300.lockOpen : LucideIcons300.lock,
        trennerDavor: true,
      ),
      if (!gesperrt)
        MenueEintrag(
          'In den Papierkorb',
          a.loeschen,
          icon: LucideIcons300.trash2,
          kuerzel: _mac ? '⌫' : 'Entf',
          gefahr: true,
          trennerDavor: true,
        ),
    ]);
  }

  // -------------------------------------------------------------------------
  // Einstellungs-Panel
  // -------------------------------------------------------------------------

  /// Die ausgewählten Elemente; bei Gruppen ihr sichtbarer Inhalt.
  List<BoardElement> get _ausgewaehlt {
    final ids = _szene.teile(_auswahl.ids);
    return [
      for (final e in _szene.elemente)
        if (ids.contains(e.id)) e,
    ];
  }

  /// Auswahl mit den Gruppen selbst (zum Sperren).
  List<BoardElement> get _mitGruppen {
    final ids = _szene.teile(_auswahl.ids, mitGruppen: true);
    return [
      for (final e in _szene.elemente)
        if (ids.contains(e.id)) e,
    ];
  }

  /// „Gruppe“, wenn genau eine Gruppe ausgewählt ist; mehrere Dinge zählen
  /// Gruppen einmal.
  String? get _panelTitel {
    final ids = _auswahl.ids;
    if (ids.length > 1) return '${ids.length} Elemente';
    if (ids.length == 1 && (_szene.element(ids.single)?.istGruppe ?? false)) {
      return 'Gruppe';
    }
    return null;
  }

  /// Ausrichten oder Verteilen der Auswahl (PHASE-4.md, Schritt 1).
  void _anordnen(Anordnen wie) {
    final op = BoardBefehle.anordnen(_szene, _auswahl.ids, wie);
    if (op != null) unawaited(_ausfuehren(op));
  }

  /// Änderung aus dem Panel für alle ausgewählten Elemente. Gesperrtes
  /// lässt sich nur entsperren. Text-Elemente wachsen mit ihrem Text.
  void _panelAendern(String name, Map<String, Object?> neu) {
    const nurLage = {'x', 'y', 'drehung'};
    final sperren = neu.keys.every((k) => k == 's.${ElementStil.gesperrt}');
    // Gespeicherte Fassung ändern: Werte aus einem benannten Stil sollen
    // nicht als eigene Werte festgeschrieben werden (PHASE-4.md, 6).
    final op = BoardOperation.aendern(
      name,
      [
        for (final e in sperren ? _mitGruppen : _ausgewaehlt)
          _szene.gespeichert(e.id) ?? e,
      ],
      (gespeichert) {
        final e = _szene.element(gespeichert.id) ?? gespeichert;
        if (ElementStil.gesperrtVon(e) && !sperren) return const {};
        final f = e.felder;
        final n = <String, Object?>{
          for (final x in neu.entries)
            if (f[x.key] != x.value) x.key: x.value,
        };
        if (n.isEmpty) return n;
        if (e.art == ElementArt.text &&
            !n.containsKey('hoehe') &&
            !n.keys.every(nurLage.contains)) {
          final h = textHoehe(BoardElement.ausFeldern(e.id, {...f, ...n}));
          if ((h - e.hoehe).abs() > 0.5) n['hoehe'] = h;
        }
        return n;
      },
    );
    unawaited(_ausfuehren(op));
  }

  /// „Als Standard festlegen“: Stil des ersten ausgewählten Elements (ohne
  /// Inhalts-Werte wie die PDF-Seite).
  Future<String> _alsStandard({required bool projekt}) async {
    final e = _ausgewaehlt.firstOrNull;
    if (e == null) return '';
    await _daten.standardSetzen(
      BoardStandard(
        art: e.art,
        projektId: projekt ? widget.projektId : null,
        stil: {
          for (final x in e.stil.entries)
            if (!ElementStil.nurInhalt.contains(x.key)) x.key: x.value,
        },
      ),
    );
    return projekt
        ? 'Festgelegt für neue Elemente in diesem Projekt.'
        : 'Festgelegt für neue Elemente in allen Projekten.';
  }

  Widget _panel(BuildContext context) {
    final c = ErryTheme.of(context);
    final offen = Umgebung.nav(context).einstellungen;
    final reduziert = ErryAccess.reduceMotion(context);
    const breite = ErrySize.einstellungsPanel + 1; // mit Haarlinie
    return AnimatedContainer(
      duration: reduziert ? ErryMotion.reduziert : ErryMotion.seitenleiste,
      curve: ErryMotion.seitenleisteKurve,
      width: offen ? breite : 0,
      child: ClipRect(
        child: OverflowBox(
          alignment: Alignment.topLeft,
          minWidth: breite,
          maxWidth: breite,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const ErryHairline(vertical: true),
              Expanded(
                child: ColoredBox(
                  color: c.rahmen,
                  child: ListenableBuilder(
                    listenable: _auswahl,
                    builder: (context, _) => EinstellungsPanel(
                      auswahl: _ausgewaehlt,
                      onAendern: _panelAendern,
                      onAnordnen: _anordnen,
                      titel: _panelTitel,
                      teile: _auswahl.ids.length,
                      ohneAuswahl: _ebenenListe(),
                      stile: _verfuegbareStile,
                      stilId: _auswahlStil,
                      abweichend: _abweichend,
                      onStil: (st) => unawaited(
                        _ausfuehren(
                          BoardBefehle.stilZuweisen(_szene, _auswahl.ids, st),
                        ),
                      ),
                      onStilSpeichern: () => unawaited(_stilSpeichern()),
                      onStilZuruecksetzen: () => unawaited(
                        _ausfuehren(
                          BoardBefehle.aufStilZuruecksetzen(
                            _szene,
                            _auswahl.ids,
                          ),
                        ),
                      ),
                      onStilUebernehmen: () => unawaited(_stilUebernehmen()),
                      onStilLoeschen: () => unawaited(_stilLoeschen()),
                      ebenen: _szene.ebenen,
                      auswahlEbene: _auswahlEbene,
                      onInEbene: (id) => unawaited(
                        _ausfuehren(
                          BoardBefehle.inEbene(_szene, _auswahl.ids, id),
                        ),
                      ),
                      onStandard: _alsStandard,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final board = _board(context);
    // Kein Panel auf dem iPhone (KONZEPT.md, 6). Es liegt außerhalb der
    // Board-Kürzel, damit Tippen in seinen Feldern keine Werkzeuge wählt.
    if (Platform.isIOS) return board;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Expanded(child: board),
        _panel(context),
      ],
    );
  }

  /// Menü der Zoom-Anzeige in der Palette.
  void _zoomMenue(Offset global) {
    final a = _ansicht.currentState;
    if (a == null) return;
    erryMenueZeigen(context, global, [
      MenueEintrag(
        'Vergrößern',
        () => a.zoomStufe(groesser: true),
        icon: LucideIcons300.zoomIn,
        kuerzel: kuerzel('+'),
      ),
      MenueEintrag(
        'Verkleinern',
        () => a.zoomStufe(groesser: false),
        icon: LucideIcons300.zoomOut,
        kuerzel: kuerzel('−'),
      ),
      MenueEintrag(
        '100 %',
        a.zoom100,
        icon: LucideIcons300.percent,
        kuerzel: kuerzel('0'),
      ),
      MenueEintrag(
        'Alles zeigen',
        a.allesZeigen,
        icon: LucideIcons300.scan,
        kuerzel: '⇧1',
      ),
    ], nachOben: true);
  }

  Widget _board(BuildContext context) {
    final mac =
        defaultTargetPlatform == TargetPlatform.macOS ||
        defaultTargetPlatform == TargetPlatform.iOS;
    SingleActivator taste(LogicalKeyboardKey k, {bool shift = false}) =>
        SingleActivator(k, meta: mac, control: !mac, shift: shift);
    final bearbeitet = _bearbeitet == null
        ? null
        : _szene.element(_bearbeitet!);
    void werkzeug(Werkzeug w) {
      setState(() => _werkzeug = w);
      if (w == Werkzeug.stift) unawaited(_stiftLaden());
    }

    return Focus(
      onKeyEvent: _leertaste,
      child: CallbackShortcuts(
        // Solange ein Textfeld offen ist, gehören ⌘Z und Buchstaben ihm.
        bindings: {
          if (_bearbeitet == null) ...{
            taste(LogicalKeyboardKey.keyZ): _zurueck,
            taste(LogicalKeyboardKey.keyO): () {
              final a = _ausgewaehlt;
              if (a.length == 1 && _oeffenbar(a.single)) _oeffnen(a.single);
            },
            taste(LogicalKeyboardKey.keyZ, shift: true): _vor,
            const SingleActivator(LogicalKeyboardKey.keyV): () =>
                werkzeug(Werkzeug.auswahl),
            const SingleActivator(LogicalKeyboardKey.keyT): () =>
                werkzeug(Werkzeug.text),
            const SingleActivator(LogicalKeyboardKey.keyN): () =>
                werkzeug(Werkzeug.notiz),
            const SingleActivator(LogicalKeyboardKey.keyR): () =>
                werkzeug(Werkzeug.rechteck),
            const SingleActivator(LogicalKeyboardKey.keyO): () =>
                werkzeug(Werkzeug.ellipse),
            const SingleActivator(LogicalKeyboardKey.keyL): () =>
                werkzeug(Werkzeug.linie),
            const SingleActivator(LogicalKeyboardKey.keyP): () =>
                werkzeug(Werkzeug.pfeil),
            const SingleActivator(LogicalKeyboardKey.keyS): () =>
                werkzeug(Werkzeug.stift),
            const SingleActivator(LogicalKeyboardKey.keyE): () =>
                werkzeug(Werkzeug.radierer),
            const SingleActivator(LogicalKeyboardKey.keyF): () =>
                werkzeug(Werkzeug.rahmen),
            const SingleActivator(LogicalKeyboardKey.keyB): () =>
                unawaited(_bildAuswaehlen()),
          },
        },
        child: Stack(
          children: [
            Positioned.fill(
              child: _ausDemEingang(
                _ablegbar(
                  MouseRegion(
                    cursor: _werkzeug == Werkzeug.auswahl
                        ? MouseCursor.defer
                        : SystemMouseCursors.precise,
                    child: BoardAnsicht(
                      key: _ansicht,
                      szene: _szene,
                      kamera: _kamera,
                      werkzeug: _werkzeug,
                      onTippen: _tippen,
                      onDoppelTippen: _doppelTippen,
                      onAufgezogen: _aufgezogen,
                      onGezeichnet: (p) => unawaited(_gezeichnet(p)),
                      onRadiert: _radiert,
                      stift: _stiftVorschau(ErryTheme.of(context)),
                      ohneText: _bearbeitet,
                      auswahl: _auswahl,
                      seiteId: widget.seiteId,
                      onOperation: (op) => unawaited(_ausfuehren(op)),
                      onEscape: () => werkzeug(Werkzeug.auswahl),
                      bilder: _bilder,
                      pdfs: _pdfs,
                      vorschauen: _vorschauen,
                      onSystemEinfuegen: _systemEinfuegen,
                      onKontextmenue: _kontextmenue,
                      ueberlagerung: bearbeitet == null
                          ? null
                          : TextBearbeiter(
                              key: ValueKey('text:${bearbeitet.id}'),
                              element: bearbeitet,
                              kamera: _kamera,
                              onFertig: _textFertig,
                              onHoehe: (h) =>
                                  _ansicht.currentState?.hoeheVorschau(
                                    bearbeitet.id,
                                    h +
                                        2 *
                                            ElementStil.innenabstandVon(
                                              bearbeitet,
                                            ),
                                  ),
                            ),
                    ),
                  ),
                ),
              ),
            ),
            Positioned(
              left: 0,
              right: 0,
              bottom: ErrySpace.x4,
              child: Center(
                child: _Palette(
                  aktiv: _werkzeug,
                  onWahl: werkzeug,
                  onBild: () => unawaited(_bildAuswaehlen()),
                  onDrive: Umgebung.dienste_(context).angemeldet
                      ? () => unawaited(_ausDrive())
                      : null,
                  kamera: _kamera,
                  onZoom: _zoomMenue,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Werkzeugpalette aus Glas unten mittig (STIL.md, 9): Gruppen durch
/// Haarlinien getrennt, Hinweise mit Kürzel, rechts die Zoom-Anzeige.
class _Palette extends StatelessWidget {
  const _Palette({
    required this.aktiv,
    required this.onWahl,
    required this.onBild,
    required this.onDrive,
    required this.kamera,
    required this.onZoom,
  });

  final Werkzeug aktiv;
  final ValueChanged<Werkzeug> onWahl;
  final VoidCallback onBild;

  /// Null ohne Google-Anmeldung: Knopf ausgegraut.
  final VoidCallback? onDrive;
  final Kamera kamera;
  final ValueChanged<Offset> onZoom;

  static const _gruppen = [
    [(Werkzeug.auswahl, LucideIcons300.mousePointer2, 'Auswahl', 'V')],
    [
      (Werkzeug.text, LucideIcons300.type, 'Text', 'T'),
      (Werkzeug.notiz, LucideIcons300.stickyNote, 'Notiz', 'N'),
    ],
    [
      (Werkzeug.rechteck, LucideIcons300.square, 'Rechteck', 'R'),
      (Werkzeug.ellipse, LucideIcons300.circle, 'Ellipse', 'O'),
      (Werkzeug.linie, LucideIcons300.minus, 'Linie', 'L'),
      (Werkzeug.pfeil, LucideIcons300.moveUpRight, 'Pfeil', 'P'),
    ],
    [
      (Werkzeug.stift, LucideIcons300.pen, 'Stift', 'S'),
      (Werkzeug.radierer, LucideIcons300.eraser, 'Radierer', 'E'),
    ],
    [(Werkzeug.rahmen, LucideIcons300.frame, 'Rahmen', 'F')],
  ];

  Widget _knopf(
    IconData icon,
    String name,
    String taste,
    VoidCallback onTap, {
    bool aktiv = false,
  }) => ErryHinweis(
    text: name,
    kuerzel: taste,
    child: ErryKnopf(
      icon: icon,
      aktiv: aktiv,
      breite: ErrySize.werkzeugknopf.width,
      hoehe: ErrySize.werkzeugknopf.height,
      hinweis: '$name ($taste)',
      onTap: onTap,
    ),
  );

  @override
  Widget build(BuildContext context) => ErryGlass(
    child: Padding(
      padding: const EdgeInsets.all(ErrySpace.x1),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (final g in _gruppen) ...[
            for (final (w, icon, name, taste) in g)
              _knopf(icon, name, taste, () => onWahl(w), aktiv: w == aktiv),
            const _Trenner(),
          ],
          _knopf(LucideIcons300.image, 'Bild', 'B', onBild),
          ErryHinweis(
            text: onDrive == null
                ? 'Aus Google Drive (erst in den Einstellungen anmelden)'
                : 'Aus Google Drive',
            child: ErryKnopf(
              icon: LucideIcons300.cloud,
              breite: ErrySize.werkzeugknopf.width,
              hoehe: ErrySize.werkzeugknopf.height,
              hinweis: 'Aus Google Drive',
              onTap: onDrive,
            ),
          ),
          const _Trenner(),
          ListenableBuilder(
            listenable: kamera,
            builder: (context, _) => Builder(
              builder: (knopf) => ErryHinweis(
                text: 'Zoom',
                child: ErryKnopf(
                  label: '${(kamera.zoom * 100).round()} %',
                  breite: ErrySize.zoomAnzeige,
                  hoehe: ErrySize.werkzeugknopf.height,
                  hinweis: 'zoom',
                  onTap: () {
                    final box = knopf.findRenderObject()! as RenderBox;
                    onZoom(box.localToGlobal(Offset.zero));
                  },
                ),
              ),
            ),
          ),
        ],
      ),
    ),
  );
}

class _Trenner extends StatelessWidget {
  const _Trenner();

  @override
  Widget build(BuildContext context) => const Padding(
    padding: EdgeInsets.symmetric(horizontal: ErrySize.paletteTrennerLuft),
    child: SizedBox(
      height: ErrySize.paletteTrenner,
      child: ErryHairline(vertical: true),
    ),
  );
}
