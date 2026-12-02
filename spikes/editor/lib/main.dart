// Spike: Vergleich super_editor und AppFlowy-Editor am Tippgefühl
// (PHASE-1.md, Schritt 6). Nicht in die App kopieren.
import 'package:appflowy_editor/appflowy_editor.dart' as af;
import 'package:flutter/material.dart';
import 'package:flutter_driver/driver_extension.dart';
import 'package:super_editor/super_editor.dart' as se;

const _pruefen = bool.fromEnvironment('PRUEFEN');

void main() {
  if (_pruefen) enableFlutterDriverExtension();
  runApp(const VergleichApp());
}

const _titel = 'Vorlesung Baukonstruktion';
const _absatz =
    'Heute: Wandaufbauten im Bestand. Schreib hier einfach weiter, markiere '
    'Wörter mit Doppelklick, ziehe Auswahlen über mehrere Absätze, probiere '
    'Emoji (Strg+Cmd+Leertaste), Diktat (zweimal Fn) und Rechtschreibung.';
const _liste = [
  'Innendämmung: Tauwasser beachten',
  'Holzständerwand',
  'Sockel',
];
const _todo = 'Skizze Detail 1:5 nachzeichnen';

class VergleichApp extends StatelessWidget {
  const VergleichApp({super.key});

  @override
  Widget build(BuildContext context) => MaterialApp(
    debugShowCheckedModeBanner: false,
    localizationsDelegates: const [af.AppFlowyEditorLocalizations.delegate],
    theme: ThemeData(
      useMaterial3: true,
      colorSchemeSeed: Colors.grey,
      scaffoldBackgroundColor: const Color(0xFFFAFAFA),
    ),
    home: const _Vergleich(),
  );
}

class _Vergleich extends StatefulWidget {
  const _Vergleich();

  @override
  State<_Vergleich> createState() => _VergleichState();
}

class _VergleichState extends State<_Vergleich> {
  int _welcher = 0;

  @override
  Widget build(BuildContext context) => Scaffold(
    body: Column(
      children: [
        const SizedBox(height: 36),
        SegmentedButton<int>(
          segments: const [
            ButtonSegment(
              value: 0,
              label: Text('A · super_editor', key: ValueKey('tab:a')),
            ),
            ButtonSegment(
              value: 1,
              label: Text('B · AppFlowy', key: ValueKey('tab:b')),
            ),
          ],
          selected: {_welcher},
          onSelectionChanged: (s) => setState(() => _welcher = s.first),
        ),
        const SizedBox(height: 12),
        Expanded(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 720),
              child: IndexedStack(
                index: _welcher,
                children: const [_SuperEditor(), _AppFlowy()],
              ),
            ),
          ),
        ),
      ],
    ),
  );
}

// ---------------------------------------------------------------------------
// A: super_editor
// ---------------------------------------------------------------------------

class _SuperEditor extends StatefulWidget {
  const _SuperEditor();

  @override
  State<_SuperEditor> createState() => _SuperEditorState();
}

class _SuperEditorState extends State<_SuperEditor> {
  late final se.MutableDocument _doc = se.MutableDocument(
    nodes: [
      se.ParagraphNode(
        id: se.Editor.createNodeId(),
        text: se.AttributedText(_titel),
        metadata: const {'blockType': se.header1Attribution},
      ),
      se.ParagraphNode(
        id: se.Editor.createNodeId(),
        text: se.AttributedText(_absatz),
      ),
      for (final l in _liste)
        se.ListItemNode.unordered(
          id: se.Editor.createNodeId(),
          text: se.AttributedText(l),
        ),
      se.TaskNode(
        id: se.Editor.createNodeId(),
        text: se.AttributedText(_todo),
        isComplete: false,
      ),
      se.ParagraphNode(
        id: se.Editor.createNodeId(),
        text: se.AttributedText(''),
      ),
    ],
  );
  late final _composer = se.MutableDocumentComposer();
  late final _editor = se.createDefaultDocumentEditor(
    document: _doc,
    composer: _composer,
  );

  @override
  Widget build(BuildContext context) => se.SuperEditor(
    key: const ValueKey('editor:a'),
    editor: _editor,
    stylesheet: se.defaultStylesheet.copyWith(
      documentPadding: const EdgeInsets.symmetric(horizontal: 40, vertical: 24),
    ),
    componentBuilders: [
      se.TaskComponentBuilder(_editor),
      ...se.defaultComponentBuilders,
    ],
  );
}

// ---------------------------------------------------------------------------
// B: AppFlowy-Editor
// ---------------------------------------------------------------------------

class _AppFlowy extends StatefulWidget {
  const _AppFlowy();

  @override
  State<_AppFlowy> createState() => _AppFlowyState();
}

class _AppFlowyState extends State<_AppFlowy> {
  late final _state = af.EditorState(
    document: af.Document(
      root: af.pageNode(
        children: [
          af.headingNode(level: 1, text: _titel),
          af.paragraphNode(text: _absatz),
          for (final l in _liste) af.bulletedListNode(text: l),
          af.todoListNode(checked: false, text: _todo),
          af.paragraphNode(),
        ],
      ),
    ),
  );

  @override
  Widget build(BuildContext context) => af.AppFlowyEditor(
    key: const ValueKey('editor:b'),
    editorState: _state,
    editorStyle: const af.EditorStyle.desktop(
      padding: EdgeInsets.symmetric(horizontal: 40, vertical: 24),
    ),
  );
}
