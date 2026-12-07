import 'dart:async';
import 'dart:io' show Platform;

import 'package:erry_core/erry_core.dart';
import 'package:erry_data/erry_data.dart';
import 'package:erry_drive/erry_drive.dart';
import 'package:erry_ui/erry_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:lucide_icons_flutter/lucide_icons_300.dart';
import 'package:super_clipboard/super_clipboard.dart';
import 'package:super_drag_and_drop/super_drag_and_drop.dart';
import 'package:super_editor/super_editor.dart';

import '../board/bilder_holen.dart';
import '../board/datei_dienst.dart';
import '../board/link_angaben.dart';
import '../board/link_laden.dart';
import '../board/pdf_quelle.dart';
import '../drive/drive_dialog.dart';
import '../umgebung.dart';
import '../vorschau/vorschau.dart';
import 'editor.dart';
import 'medien.dart';
import 'text_stil.dart';
import 'umwandeln.dart';

/// Wie lange nach dem letzten Tastendruck gespeichert wird.
const _speicherPause = Duration(milliseconds: 800);

/// Eine Text-Seite im Arbeitsmodus (KONZEPT.md, 7): schreiben wie in Apple
/// Notizen, gespeichert in Errys eigenem Format.
class TextSeite extends StatefulWidget {
  const TextSeite({
    required this.daten,
    required this.projektId,
    required this.seiteId,
    super.key,
  });

  final ErryDaten daten;
  final String projektId;
  final String seiteId;

  @override
  State<TextSeite> createState() => _TextSeiteState();
}

class _TextSeiteState extends State<TextSeite> {
  ErryDaten get _daten => widget.daten;
  Editor? _editor;
  final _fokus = FocusNode();

  /// Fassung, von der aus bearbeitet wird (null = noch nie gespeichert).
  String? _basis;

  /// Zuletzt gespeicherter bzw. geladener Inhalt.
  String? _gespeichert;
  Timer? _timer;
  bool _speichertGerade = false;
  List<TextDokument> _konflikte = const [];
  StreamSubscription<void>? _beobachter;
  StreamSubscription<List<Aufgabe>>? _aufgabenAbo;
  Map<String, Aufgabe> _aufgaben = {};
  CheckboxBaustein? _checkboxen;
  late final _medien = MedienBaustein(
    daten: _daten,
    oeffnen: _vorschau,
    anteilSetzen: _anteilSetzen,
  );
  final _layoutKey = GlobalKey();
  late final _linkLader = LinkLader(_daten);

  /// Blöcke, die aus dem Eingang kamen (Block → Eintrag), und welche
  /// Einträge gerade als einsortiert gelten: Verschwindet der Block (⌘Z),
  /// kommt der Eintrag zurück in den Eingang.
  final _ausEingang = <String, String>{};
  final _einsortiert = <String>{};

  @override
  void initState() {
    super.initState();
    _laden();
    _beobachter = _daten.textBeobachten(widget.seiteId).listen((_) {
      _vonAussen();
    });
    _aufgabenAbo = _daten.aufgaben(widget.projektId).listen(_aufgabenNeu);
  }

  @override
  void dispose() {
    _timer?.cancel();
    if (_editor != null) unawaited(_speichern());
    _beobachter?.cancel();
    _aufgabenAbo?.cancel();
    _linkLader.schliessen();
    _fokus.dispose();
    super.dispose();
  }

  Future<void> _laden() async {
    final stand = await _daten.textLesen(widget.seiteId);
    if (!mounted) return;
    _anzeigen(
      stand?.dokument ?? TextDokument.leer(neueId()),
      basis: stand?.fassung,
      konflikte: stand?.konflikte ?? const [],
    );
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _fokus.requestFocus();
      final letzter = _editor!.document.last;
      _editor!.execute([
        ChangeSelectionRequest(
          DocumentSelection.collapsed(
            position: DocumentPosition(
              nodeId: letzter.id,
              nodePosition: letzter.endPosition,
            ),
          ),
          SelectionChangeType.placeCaret,
          SelectionReason.userInteraction,
        ),
      ]);
    });
  }

  void _anzeigen(
    TextDokument d, {
    required String? basis,
    required List<TextDokument> konflikte,
  }) {
    final dok = zuEditor(d);
    final editor = textEditor(dok);
    dok.addListener((_) => _geaendert());
    setState(() {
      _editor = editor;
      _checkboxen = CheckboxBaustein(
        editor,
        erledigtVonAufgabe: (id) => _aufgaben[id]?.erledigt,
        aufgabeUmschalten: _aufgabeUmschalten,
      );
      _basis = basis;
      _gespeichert = d.kodieren();
      _konflikte = konflikte;
    });
    _linksLaden();
  }

  void _geaendert() {
    _eingangAbgleichen();
    _timer?.cancel();
    _timer = Timer(_speicherPause, _speichern);
    // Für den Hinweis bei leerer Seite.
    if (mounted) setState(() {});
  }

  bool get _ungespeichert {
    final e = _editor;
    return e != null && ausEditor(e.document).kodieren() != _gespeichert;
  }

  Future<void> _speichern() async {
    final e = _editor;
    if (e == null || _speichertGerade) return;
    final d = ausEditor(e.document);
    final kodiert = d.kodieren();
    if (kodiert == _gespeichert) return;
    _speichertGerade = true;
    try {
      _basis = await _daten.textSpeichern(widget.seiteId, d, basis: _basis);
      _gespeichert = kodiert;
    } finally {
      _speichertGerade = false;
    }
  }

  /// Der Inhalt hat sich in der Datenbank geändert (eigenes Speichern oder
  /// Sync). Neues vom anderen Gerät wird übernommen, solange hier nichts
  /// Ungespeichertes wartet; sonst entsteht beim nächsten Speichern eine
  /// Konfliktkopie (nichts geht verloren).
  Future<void> _vonAussen() async {
    final stand = await _daten.textLesen(widget.seiteId);
    if (!mounted || stand == null || _editor == null) return;
    if (stand.fassung == _basis) {
      if (stand.konflikte.length != _konflikte.length) {
        setState(() => _konflikte = stand.konflikte);
      }
      return;
    }
    if (_ungespeichert || _speichertGerade) return;
    _anzeigen(stand.dokument, basis: stand.fassung, konflikte: stand.konflikte);
  }

  void _aufgabenNeu(List<Aufgabe> liste) {
    _aufgaben = {for (final a in liste) a.id: a};
    // Häkchen in verbundenen Zeilen an die Aufgaben angleichen.
    final e = _editor;
    if (e == null) return;
    final aenderungen = <EditRequest>[
      for (final n in e.document)
        if (n is TaskNode && n.metadata[aufgabeSchluessel] is String)
          if (_aufgaben[n.metadata[aufgabeSchluessel]] case final a?)
            if (a.erledigt != n.isComplete)
              ChangeTaskCompletionRequest(nodeId: n.id, isComplete: a.erledigt),
    ];
    if (aenderungen.isNotEmpty) e.execute(aenderungen);
  }

  void _aufgabeUmschalten(String id, bool erledigt) {
    final a = _aufgaben[id];
    if (a == null || a.erledigt == erledigt) return;
    _daten.speichernAufgabe(
      erledigt
          ? a.kopie(erledigtAm: DateTime.now())
          : a.kopie(erledigtEntfernen: true),
    );
  }

  // -------------------------------------------------------------------------
  // Zeile umwandeln (Kontextmenü und Tastenkürzel)
  // -------------------------------------------------------------------------

  TextNode? get _aktuelleZeile {
    final e = _editor;
    final sel = e?.composer.selection;
    if (e == null || sel == null) return null;
    final n = e.document.getNodeById(sel.extent.nodeId);
    return n is TextNode ? n : null;
  }

  void _umwandeln(BlockArt art) {
    final n = _aktuelleZeile;
    if (n == null) return;
    final b = TextBlock(
      id: n.id,
      art: art,
      text: n.text.toPlainText(),
      einzug: switch (n) {
        ListItemNode(:final indent) || TaskNode(:final indent) => indent,
        _ => 0,
      },
      aufgabeId: art == BlockArt.checkbox
          ? n.metadata[aufgabeSchluessel] as String?
          : null,
    );
    final neu = zuEditor(TextDokument([b])).first as TextNode;
    _editor!.execute([
      ReplaceNodeRequest(
        existingNodeId: n.id,
        newNode: neu.copyTextNodeWith(text: n.text),
      ),
    ]);
  }

  /// „Zeile zur Aufgabe machen“ (KONZEPT.md, 7): legt eine Aufgabe im
  /// Projekt an und macht die Zeile zur verbundenen Checkbox.
  Future<void> _zurAufgabe() async {
    final n = _aktuelleZeile;
    if (n == null) return;
    if (n.metadata[aufgabeSchluessel] != null) return;
    final titel = n.text.toPlainText().trim();
    if (titel.isEmpty) return;
    final a = await _daten.neueAufgabe(widget.projektId, titel);
    final e = _editor;
    if (e == null || e.document.getNodeById(n.id) == null) return;
    final aktuell = e.document.getNodeById(n.id)! as TextNode;
    e.execute([
      ReplaceNodeRequest(
        existingNodeId: n.id,
        newNode: TaskNode(
          id: n.id,
          text: aktuell.text,
          isComplete: false,
          indent: aktuell is ListItemNode ? aktuell.indent : 0,
          metadata: {aufgabeSchluessel: a.id},
        ),
      ),
    ]);
  }

  ExecutionInstruction _kuerzelZurAufgabe({
    required SuperEditorContext editContext,
    required KeyEvent keyEvent,
  }) {
    if (keyEvent is! KeyDownEvent) {
      return ExecutionInstruction.continueExecution;
    }
    final k = HardwareKeyboard.instance;
    if (keyEvent.logicalKey == LogicalKeyboardKey.keyA &&
        k.isShiftPressed &&
        (k.isMetaPressed || k.isControlPressed)) {
      _zurAufgabe();
      return ExecutionInstruction.haltExecution;
    }
    return ExecutionInstruction.continueExecution;
  }

  void _menue(Offset pos) {
    final getroffen = _positionBei(pos);
    final medium = getroffen == null
        ? null
        : _editor?.document.getNodeById(getroffen.nodeId);
    if (medium is MedienKnoten) {
      _medienMenue(pos, medium);
      return;
    }
    final n = _aktuelleZeile;
    erryMenueZeigen(context, pos, [
      if (n != null && n.metadata[aufgabeSchluessel] == null)
        MenueEintrag(
          'Zur Aufgabe machen',
          _zurAufgabe,
          icon: LucideIcons300.listChecks,
        ),
      MenueEintrag(
        'Überschrift',
        () => _umwandeln(BlockArt.ueberschrift1),
        icon: LucideIcons300.heading1,
      ),
      MenueEintrag(
        'Zwischenüberschrift',
        () => _umwandeln(BlockArt.ueberschrift2),
        icon: LucideIcons300.heading2,
      ),
      MenueEintrag(
        'Text',
        () => _umwandeln(BlockArt.absatz),
        icon: LucideIcons300.pilcrow,
      ),
      MenueEintrag(
        'Liste',
        () => _umwandeln(BlockArt.punkt),
        icon: LucideIcons300.list,
      ),
      MenueEintrag(
        'Nummerierte Liste',
        () => _umwandeln(BlockArt.nummer),
        icon: LucideIcons300.listOrdered,
      ),
      MenueEintrag(
        'Checkbox',
        () => _umwandeln(BlockArt.checkbox),
        icon: LucideIcons300.squareCheck,
      ),
      MenueEintrag(
        'Zitat',
        () => _umwandeln(BlockArt.zitat),
        icon: LucideIcons300.quote,
      ),
      MenueEintrag(
        'Bild oder Datei einfügen …',
        () => unawaited(_dateienWaehlen()),
        icon: LucideIcons300.paperclip,
        trennerDavor: true,
      ),
      if (_driveBrowser != null)
        MenueEintrag(
          'Aus Google Drive …',
          () => unawaited(_ausDrive()),
          icon: LucideIcons300.cloud,
        ),
    ]);
  }

  // -------------------------------------------------------------------------
  // Bilder, Links und Dateien (PHASE-3.md, Schritt 4)
  // -------------------------------------------------------------------------

  Future<void> _oeffnen(TextBlock b) async {
    final dienst = DateiDienst(_daten);
    if (b.art == BlockArt.link) {
      final l = LinkAngaben.linkAus(b.text);
      if (l != null) await dienst.linkOeffnen(l);
      return;
    }
    final d = b.datei;
    if (d != null) await dienst.dateiOeffnen(d, b.text);
  }

  /// Griffe am Bild losgelassen: neue Breite als ein ⌘Z-Schritt.
  void _anteilSetzen(String nodeId, double anteil) {
    final n = _editor?.document.getNodeById(nodeId);
    if (n is! MedienKnoten) return;
    final angaben = {...n.block.angaben};
    if (anteil >= 1) {
      angaben.remove(TextBlock.anteilSchluessel);
    } else {
      angaben[TextBlock.anteilSchluessel] = anteil;
    }
    _editor?.execute([
      ReplaceNodeRequest(
        existingNodeId: n.id,
        newNode: MedienKnoten(
          n.block.kopie(angaben: angaben),
          metadata: n.metadata,
        ),
      ),
    ]);
  }

  /// Bild, Link oder Datei groß in Erry zeigen (Doppelklick).
  void _vorschau(TextBlock b) => vorschauZeigen(
    context,
    _daten,
    Ansicht.block(b, oeffnen: () => unawaited(_oeffnen(b))),
  );

  /// Leertaste bei ausgewähltem Bild, Link oder Datei: Quick Look statt
  /// den Block durch ein Leerzeichen zu ersetzen.
  ExecutionInstruction _leertaste({
    required SuperEditorContext editContext,
    required KeyEvent keyEvent,
  }) {
    if (keyEvent is! KeyDownEvent ||
        keyEvent.logicalKey != LogicalKeyboardKey.space) {
      return ExecutionInstruction.continueExecution;
    }
    final sel = editContext.composer.selection;
    if (sel == null || sel.base.nodeId != sel.extent.nodeId) {
      return ExecutionInstruction.continueExecution;
    }
    final n = editContext.document.getNodeById(sel.base.nodeId);
    if (n is! MedienKnoten || sel.isCollapsed) {
      return ExecutionInstruction.continueExecution;
    }
    final b = n.block;
    unawaited(
      leertaste(
        context,
        _daten,
        Ansicht.block(b, oeffnen: () => unawaited(_oeffnen(b))),
      ),
    );
    return ExecutionInstruction.haltExecution;
  }

  void _medienMenue(Offset pos, MedienKnoten n) {
    final b = n.block;
    void ersetzen(TextBlock neu) => _editor?.execute([
      ReplaceNodeRequest(
        existingNodeId: n.id,
        newNode: MedienKnoten(neu, metadata: n.metadata),
      ),
    ]);
    erryMenueZeigen(context, pos, [
      MenueEintrag(
        'Vorschau',
        () => _vorschau(b),
        icon: LucideIcons300.eye,
        kuerzel: 'Leertaste',
      ),
      MenueEintrag(
        b.art == BlockArt.link ? 'Link öffnen' : 'Öffnen',
        () => unawaited(_oeffnen(b)),
        icon: LucideIcons300.externalLink,
      ),
      if (b.art == BlockArt.bild && b.anteil < 1)
        MenueEintrag(
          'Volle Breite',
          () => ersetzen(
            b.kopie(
              angaben: {...b.angaben}..remove(TextBlock.anteilSchluessel),
            ),
          ),
          icon: LucideIcons300.maximize2,
        ),
      MenueEintrag(
        'Entfernen',
        () => _editor?.execute([DeleteNodeRequest(nodeId: n.id)]),
        icon: LucideIcons300.trash2,
        gefahr: true,
        trennerDavor: true,
      ),
    ]);
  }

  /// Stelle im Dokument unter einem Punkt auf dem Bildschirm.
  DocumentPosition? _positionBei(Offset global) {
    final l = _layoutKey.currentState;
    if (l is! DocumentLayout) return null;
    final layout = l as DocumentLayout;
    return layout.getDocumentPositionNearestToOffset(
      layout.getDocumentOffsetFromAncestorOffset(global),
    );
  }

  /// Macht aus Dateien und Links Blöcke: Bilder als Bild, alles andere
  /// (auch PDFs) als Datei-Karte, Links als Link-Karte. Aus dem Eingang
  /// kommen schon geholte Link-Angaben mit.
  Future<List<TextBlock>> _bloecke(
    List<RohDatei> roh, {
    List<Uri> links = const [],
    EingangEintrag? eingang,
  }) async {
    final aus = <TextBlock>[];
    for (final r in roh) {
      if (r.inhalt.isEmpty) continue;
      final pdf = PdfQuelle.istPdf(r.inhalt, r.name);
      final b = pdf ? null : await bildVorbereiten(r);
      if (b == null) {
        aus.add(
          TextBlock(
            id: neueId(),
            art: BlockArt.datei,
            text: r.name,
            datei: await _daten.dateiAblegen(r.inhalt, pdf ? 'pdf' : r.endung),
            angaben: {TextBlock.bytesSchluessel: r.inhalt.length},
          ),
        );
        continue;
      }
      final original = b.original;
      aus.add(
        TextBlock(
          id: neueId(),
          art: BlockArt.bild,
          text: b.name,
          datei: await _daten.dateiAblegen(b.inhalt, b.endung),
          angaben: {
            TextBlock.breiteSchluessel: b.breite,
            TextBlock.hoeheSchluessel: b.hoehe,
            'original': ?original == null
                ? null
                : await _daten.dateiAblegen(original.inhalt, original.endung),
          },
        ),
      );
    }
    for (final l in links) {
      aus.add(
        TextBlock(
          id: neueId(),
          art: BlockArt.link,
          text: l.toString(),
          datei: eingang?.datei,
          angaben: {
            for (final k in const [
              TextBlock.titelSchluessel,
              TextBlock.beschreibungSchluessel,
              TextBlock.standSchluessel,
            ])
              k: ?eingang?.angaben[k],
          },
        ),
      );
    }
    return aus;
  }

  /// Setzt Blöcke an der Schreibstelle ein (bzw. bei [an]), als ein Schritt
  /// für ⌘Z. Danach steht der Cursor dahinter, zum Weiterschreiben.
  void _einsetzen(List<TextBlock> bloecke, {DocumentPosition? an}) {
    final e = _editor;
    if (e == null || bloecke.isEmpty) return;
    final knoten = [for (final b in bloecke) knotenAus(b)];
    final sel = an == null
        ? e.composer.selection
        : DocumentSelection.collapsed(position: an);
    final n = sel == null ? null : e.document.getNodeById(sel.extent.nodeId);
    final anfragen = <EditRequest>[
      if (an != null)
        ChangeSelectionRequest(
          DocumentSelection.collapsed(position: an),
          SelectionChangeType.placeCaret,
          SelectionReason.userInteraction,
        ),
    ];
    ParagraphNode? danach;
    if (n is ParagraphNode && sel!.isCollapsed) {
      // Leerer Absatz: davor; Ende: dahinter; Mitte: Absatz wird geteilt.
      anfragen.add(InsertNodeAtCaretRequest(node: knoten.first));
    } else {
      final vor = n ?? e.document.last;
      anfragen.add(
        InsertNodeAfterNodeRequest(
          existingNodeId: vor.id,
          newNode: knoten.first,
        ),
      );
      if (e.document.getNodeIndexById(vor.id) == e.document.nodeCount - 1) {
        danach = ParagraphNode(id: neueId(), text: AttributedText());
      }
    }
    for (var i = 1; i < knoten.length; i++) {
      anfragen.add(
        InsertNodeAfterNodeRequest(
          existingNodeId: knoten[i - 1].id,
          newNode: knoten[i],
        ),
      );
    }
    if (danach != null) {
      anfragen
        ..add(
          InsertNodeAfterNodeRequest(
            existingNodeId: knoten.last.id,
            newNode: danach,
          ),
        )
        ..add(
          ChangeSelectionRequest(
            DocumentSelection.collapsed(
              position: DocumentPosition(
                nodeId: danach.id,
                nodePosition: danach.beginningPosition,
              ),
            ),
            SelectionChangeType.placeCaret,
            SelectionReason.userInteraction,
          ),
        );
    }
    e.execute(anfragen);
    _fokus.requestFocus();
    _linksLaden();
  }

  /// Drive-Browser, wenn mit Google angemeldet (in Tests ohne Umgebung
  /// nie).
  DriveBrowser? get _driveBrowser =>
      context.getInheritedWidgetOfExactType<Umgebung>()?.dienste.driveBrowser;

  /// Aus dem Drive importieren (Verknüpfen gibt es nur auf Boards).
  Future<void> _ausDrive() async {
    final browser = _driveBrowser;
    if (browser == null) return;
    final r = await driveBrowserZeigen(context, browser, verknuepfen: false);
    if (r == null || !mounted) return;
    _einsetzen(
      await _bloecke([
        for (final d in r.dateien) RohDatei(d.inhalt, d.eintrag.dateiname),
      ]),
    );
  }

  Future<void> _dateienWaehlen() async {
    final roh = await dateienAuswaehlen();
    if (roh.isEmpty || !mounted) return;
    _einsetzen(await _bloecke(roh));
  }

  /// ⌘V: kopierte Dateien und Bilder werden Blöcke; ein Link allein in
  /// einer leeren Zeile wird zur Link-Karte; sonst normales Einsetzen.
  ExecutionInstruction _einfuegen({
    required SuperEditorContext editContext,
    required KeyEvent keyEvent,
  }) {
    if (keyEvent is! KeyDownEvent ||
        keyEvent.logicalKey != LogicalKeyboardKey.keyV ||
        HardwareKeyboard.instance.isShiftPressed ||
        !(HardwareKeyboard.instance.isMetaPressed ||
            HardwareKeyboard.instance.isControlPressed) ||
        editContext.composer.selection == null) {
      return ExecutionInstruction.continueExecution;
    }
    unawaited(_einfuegenAusAblage(editContext));
    return ExecutionInstruction.haltExecution;
  }

  /// Eigenes Format in der Zwischenablage, damit Kopiertes innerhalb von
  /// Erry mit Listen und Marken ankommt.
  static const _erryText = CustomValueFormat<String>(
    applicationId: 'app.erry.text',
  );

  /// ⌘C und ⌘X: formatiert kopieren (Feedback-Runde 1). Andere Apps
  /// bekommen HTML und Klartext mit Aufzählungszeichen, Erry sein Format.
  ExecutionInstruction _kopieren({
    required SuperEditorContext editContext,
    required KeyEvent keyEvent,
  }) {
    final k = keyEvent.logicalKey;
    if (keyEvent is! KeyDownEvent ||
        (k != LogicalKeyboardKey.keyC && k != LogicalKeyboardKey.keyX) ||
        !keyEvent.isPrimaryShortcutKeyPressed ||
        HardwareKeyboard.instance.isShiftPressed) {
      return ExecutionInstruction.continueExecution;
    }
    final auswahl = editContext.composer.selection;
    if (auswahl == null) return ExecutionInstruction.continueExecution;
    if (auswahl.isCollapsed) return ExecutionInstruction.haltExecution;
    unawaited(_inAblage(auswahlAlsDokument(editContext.document, auswahl)));
    if (k == LogicalKeyboardKey.keyX) {
      editContext.commonOps.deleteSelection(TextAffinity.downstream);
    }
    return ExecutionInstruction.haltExecution;
  }

  Future<void> _inAblage(TextDokument d) async {
    final ablage = SystemClipboard.instance;
    if (ablage == null) {
      await Clipboard.setData(ClipboardData(text: d.kopiertext));
      return;
    }
    await ablage.write([
      DataWriterItem()
        ..add(Formats.htmlText(d.html))
        ..add(Formats.plainText(d.kopiertext))
        ..add(_erryText(d.kodieren())),
    ]);
  }

  /// Aus Erry Kopiertes über mehrere Zeilen oder mit Listen; sonst null.
  Future<TextDokument?> _erryAusAblage() async {
    try {
      final leser = await SystemClipboard.instance?.read();
      if (leser == null || !leser.canProvide(_erryText)) return null;
      final roh = await leser.readValue(_erryText);
      if (roh == null) return null;
      final d = TextDokument.lesen(roh);
      final einfach =
          d.bloecke.length == 1 && d.bloecke.single.art == BlockArt.absatz;
      return d.bloecke.isEmpty || einfach ? null : d;
    } on Object {
      return null;
    }
  }

  Future<void> _einfuegenAusAblage(SuperEditorContext editContext) async {
    final eigenes = await _erryAusAblage();
    if (!mounted) return;
    if (eigenes != null) {
      _einsetzen(alsNeueBloecke(eigenes));
      return;
    }
    final roh = await dateienAusZwischenablage(textVorrang: true);
    if (!mounted) return;
    if (roh.isNotEmpty) {
      _einsetzen(await _bloecke(roh));
      return;
    }
    final text = (await Clipboard.getData(Clipboard.kTextPlain))?.text;
    final link = text == null ? null : LinkAngaben.linkAus(text);
    final n = _aktuelleZeile;
    if (!mounted) return;
    if (link != null &&
        n is ParagraphNode &&
        n.text.toPlainText().trim().isEmpty &&
        (editContext.composer.selection?.isCollapsed ?? false)) {
      _einsetzen(await _bloecke(const [], links: [link]));
      return;
    }
    if (editContext.composer.selection != null) editContext.commonOps.paste();
  }

  Future<void> _abgelegt(PerformDropEvent ev) async {
    final an = _positionBei(ev.position.global);
    final roh = <RohDatei>[];
    final links = <Uri>[];
    for (final item in ev.session.items) {
      final leser = item.dataReader;
      if (leser == null) continue;
      switch (await ablageAus(leser)) {
        case final RohDatei d:
          roh.add(d);
        case final Uri u:
          links.add(u);
      }
    }
    if (!mounted || (roh.isEmpty && links.isEmpty)) return;
    _einsetzen(await _bloecke(roh, links: links), an: an);
  }

  /// Aus dem Eingang hineinziehen (Eingangs-Spalte): wird einsortiert.
  Future<void> _ausDemEingang(EingangEintrag e, Offset global) async {
    final an = _positionBei(global);
    List<TextBlock> bloecke;
    if (e.art == EingangArt.link) {
      final link = LinkAngaben.linkAus(e.inhalt);
      if (link == null) return;
      bloecke = await _bloecke(const [], links: [link], eingang: e);
    } else {
      final d = e.datei;
      final bytes = d == null ? null : await _daten.dateiLesen(d);
      if (bytes == null) return;
      bloecke = await _bloecke([RohDatei(bytes, e.inhalt)]);
    }
    if (!mounted || bloecke.isEmpty) return;
    _ausEingang[bloecke.first.id] = e.id;
    _einsetzen(bloecke, an: an);
  }

  void _eingangAbgleichen() {
    final e = _editor;
    if (e == null || _ausEingang.isEmpty) return;
    for (final MapEntry(key: knoten, value: eintrag) in _ausEingang.entries) {
      final da = e.document.getNodeById(knoten) != null;
      if (da == _einsortiert.contains(eintrag)) continue;
      da ? _einsortiert.add(eintrag) : _einsortiert.remove(eintrag);
      unawaited(
        _daten.eingangAendern(eintrag, {
          'einsortiertAm': da ? DateTime.now().toIso8601String() : null,
        }),
      );
    }
  }

  /// Holt Titel und Bild für Link-Karten, die noch keine haben.
  void _linksLaden() {
    final e = _editor;
    if (e == null) return;
    for (final n in e.document) {
      if (n is! MedienKnoten || n.block.art != BlockArt.link) continue;
      if (n.block.angaben[TextBlock.standSchluessel] == 'fertig') continue;
      if (!LinkLader.anfangen(n.id)) continue;
      unawaited(_linkLaden(n.id, n.block.text));
    }
  }

  Future<void> _linkLaden(String id, String adresse) async {
    final felder = await _linkLader.laden(adresse, praefix: '');
    final e = _editor;
    if (felder == null || !mounted || e == null) return;
    final n = e.document.getNodeById(id);
    if (n is! MedienKnoten) return;
    final datei = felder.remove('datei') as String?;
    e.execute([
      ReplaceNodeRequest(
        existingNodeId: id,
        newNode: MedienKnoten(
          n.block.kopie(datei: datei, angaben: {...n.block.angaben, ...felder}),
          metadata: n.metadata,
        ),
      ),
    ]);
  }

  // -------------------------------------------------------------------------

  Future<void> _konfliktAlsSeite(TextDokument d) async {
    final seiten = await _daten.seiten(widget.projektId).first;
    final alt = seiten.where((s) => s.id == widget.seiteId).firstOrNull;
    final s = await _daten.neueSeite(
      widget.projektId,
      SeitenArt.text,
      '${alt?.titel ?? 'Text'} (Konfliktkopie)',
    );
    await _daten.textSpeichern(s.id, d, basis: null);
    if (!mounted) return;
    setState(() => _konflikte = _konflikte.where((k) => k != d).toList());
  }

  bool get _leer {
    final e = _editor;
    if (e == null) return false;
    final d = e.document;
    return d.nodeCount == 1 &&
        d.first is ParagraphNode &&
        (d.first as ParagraphNode).text.toPlainText().isEmpty &&
        const [
          null,
          paragraphAttribution,
        ].contains((d.first as ParagraphNode).metadata['blockType']);
  }

  @override
  Widget build(BuildContext context) {
    final c = ErryTheme.of(context);
    final e = _editor;
    if (e == null) return const SizedBox();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final k in _konflikte)
          _KonfliktHinweis(onSichern: () => _konfliktAlsSeite(k)),
        Expanded(
          child: _ablagen(
            GestureDetector(
              onSecondaryTapDown: (d) => _menue(d.globalPosition),
              child: Stack(
                children: [
                  // Abstand oben als Rand: super_editor ignoriert den
                  // oberen Abstand des ersten Blocks.
                  Positioned.fill(
                    top: ErrySpace.x8,
                    child: SuperEditor(
                      key: const ValueKey('text-editor'),
                      editor: e,
                      focusNode: _fokus,
                      documentLayoutKey: _layoutKey,
                      stylesheet: textStil(
                        c,
                        rand: ErryAccess.touch(context)
                            ? ErrySpace.x4
                            : ErrySpace.x8,
                      ),
                      selectionStyle: textAuswahl(c),
                      documentOverlayBuilders: textEbenen(
                        c,
                        touch: ErryAccess.touch(context),
                      ),
                      componentBuilders: [
                        _medien,
                        _checkboxen!,
                        ZitatBaustein(c),
                        ...defaultComponentBuilders,
                      ],
                      keyboardActions: [
                        _kopieren,
                        _einfuegen,
                        _leertaste,
                        _kuerzelZurAufgabe,
                        ...defaultKeyboardActions,
                      ],
                    ),
                  ),
                  if (_leer)
                    IgnorePointer(
                      child: Align(
                        alignment: Alignment.topCenter,
                        child: ConstrainedBox(
                          constraints: const BoxConstraints(
                            maxWidth: ErrySize.lesebreite,
                          ),
                          child: Padding(
                            padding: EdgeInsets.fromLTRB(
                              ErryAccess.touch(context)
                                  ? ErrySpace.x4
                                  : ErrySpace.x8,
                              ErrySpace.x8,
                              ErrySpace.x4,
                              0,
                            ),
                            child: SizedBox(
                              width: double.infinity,
                              child: Text(
                                'Schreib los … „# “ für eine Überschrift, '
                                '„- “ für eine Liste, „[] “ für eine Checkbox',
                                style: ErryText.fliesstext.copyWith(
                                  color: c.text3,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  /// Ablegen aus Finder, Explorer oder Browser und aus dem Eingang. In
  /// Widget-Tests fehlt der native Teil fürs Ablegen von außen.
  Widget _ablagen(Widget kind) {
    final eingang = DragTarget<EingangEintrag>(
      onAcceptWithDetails: (d) =>
          // Mit pointerDragAnchorStrategy ist [d.offset] der Zeiger.
          unawaited(_ausDemEingang(d.data, d.offset)),
      builder: (context, _, _) => kind,
    );
    if (Platform.environment.containsKey('FLUTTER_TEST')) return eingang;
    return DropRegion(
      formats: dateiFormate,
      hitTestBehavior: HitTestBehavior.opaque,
      onDropOver: (e) =>
          e.session.allowedOperations.contains(DropOperation.copy)
          ? DropOperation.copy
          : DropOperation.none,
      onPerformDrop: _abgelegt,
      child: eingang,
    );
  }
}

class _KonfliktHinweis extends StatelessWidget {
  const _KonfliktHinweis({required this.onSichern});

  final VoidCallback onSichern;

  @override
  Widget build(BuildContext context) {
    final c = ErryTheme.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        ErrySpace.x4,
        ErrySpace.x3,
        ErrySpace.x4,
        0,
      ),
      child: ErryActiveCard(
        active: true,
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: ErrySpace.x3,
            vertical: ErrySpace.x2,
          ),
          child: Row(
            children: [
              Icon(LucideIcons300.gitFork, size: 16, color: c.text2),
              const SizedBox(width: ErrySpace.x2),
              Expanded(
                child: Text(
                  'Auf einem anderen Gerät wurde diese Seite gleichzeitig '
                  'geändert. Beide Fassungen sind erhalten.',
                  style: ErryText.oberflaeche.copyWith(color: c.text1),
                ),
              ),
              ErryKnopf(
                label: 'Andere Fassung als Seite sichern',
                hinweis: 'Konfliktkopie sichern',
                onTap: onSichern,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
