import 'dart:async';

import 'package:erry_core/erry_core.dart';
import 'package:erry_data/erry_data.dart';
import 'package:erry_ui/erry_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:lucide_icons_flutter/lucide_icons_300.dart';
import 'package:super_editor/super_editor.dart';

import 'editor.dart';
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
  }

  void _geaendert() {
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
          child: GestureDetector(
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
                      _checkboxen!,
                      ZitatBaustein(c),
                      ...defaultComponentBuilders,
                    ],
                    keyboardActions: [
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
      ],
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
