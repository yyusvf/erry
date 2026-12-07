import 'package:super_editor/super_editor.dart';

/// Baut den super_editor für eine Text-Seite: Standardverhalten plus
/// Rückgängig (⌘Z) und „[] “ für Checkboxen, ohne die Umwandlung von
/// Bild-Adressen in Bilder aus dem Netz (Erry legt Bilder als eigene
/// Dateien ab, siehe medien.dart).
Editor textEditor(MutableDocument dokument) => Editor(
  editables: {
    Editor.documentKey: dokument,
    Editor.composerKey: MutableDocumentComposer(),
  },
  requestHandlers: List.from(defaultRequestHandlers),
  reactionPipeline: [
    for (final r in defaultEditorReactions)
      if (r is! ImageUrlConversionReaction) r as EditReaction,
    const CheckboxKuerzel(),
  ],
  isHistoryEnabled: true,
);

/// „[] “ oder „[x] “ am Anfang eines Absatzes macht ihn zur Checkbox.
class CheckboxKuerzel extends ParagraphPrefixConversionReaction {
  const CheckboxKuerzel();

  static final _muster = RegExp(r'^\[\s?[xX]?\]\s$');

  @override
  RegExp get pattern => _muster;

  @override
  void onPrefixMatched(
    EditContext editContext,
    RequestDispatcher requestDispatcher,
    List<EditEvent> changeList,
    ParagraphNode paragraph,
    String match,
  ) {
    requestDispatcher.execute([
      ReplaceNodeRequest(
        existingNodeId: paragraph.id,
        newNode: TaskNode(
          id: paragraph.id,
          text: AttributedText(),
          isComplete: match.toLowerCase().contains('x'),
        ),
      ),
      ChangeSelectionRequest(
        DocumentSelection.collapsed(
          position: DocumentPosition(
            nodeId: paragraph.id,
            nodePosition: const TextNodePosition(offset: 0),
          ),
        ),
        SelectionChangeType.placeCaret,
        SelectionReason.contentChange,
      ),
    ]);
  }
}
