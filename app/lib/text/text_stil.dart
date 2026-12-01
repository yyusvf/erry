import 'package:erry_ui/erry_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:super_editor/super_editor.dart';

import 'umwandeln.dart';

/// Gestaltung der Text-Seiten nach STIL.md, Abschnitt 7 („Text-Seiten“).
/// Alle Werte kommen aus den Erry-Tokens, nichts aus super_editor.
/// [rand]: seitlicher Abstand (Mac 32, iPhone 16).
Stylesheet textStil(ErryColors c, {double rand = ErrySpace.x8}) => Stylesheet(
  rules: [
    StyleRule(
      BlockSelector.all,
      (doc, node) => {
        Styles.maxWidth: ErrySize.lesebreite,
        Styles.padding: CascadingPadding.only(
          left: rand,
          right: rand,
          top: ErrySpace.x2,
        ),
        Styles.textStyle: ErryText.fliesstext.copyWith(color: c.text1),
        Styles.dotColor: c.text2,
        Styles.listNumeralStyle: ErryText.fliesstext.copyWith(color: c.text2),
      },
    ),
    StyleRule(
      const BlockSelector('header1'),
      (doc, node) => {
        Styles.padding: const CascadingPadding.only(top: ErrySpace.x6),
        Styles.textStyle: ErryText.seitentitel.copyWith(color: c.text1),
      },
    ),
    StyleRule(
      const BlockSelector('header2'),
      (doc, node) => {
        Styles.padding: const CascadingPadding.only(top: ErrySpace.x6),
        Styles.textStyle: ErryText.zwischenueberschrift.copyWith(
          color: c.text1,
        ),
      },
    ),
    StyleRule(
      const BlockSelector('header3'),
      (doc, node) => {
        Styles.padding: const CascadingPadding.only(top: ErrySpace.x6),
        Styles.textStyle: ErryText.fliesstextFett.copyWith(color: c.text1),
      },
    ),
    for (final h in ['header1', 'header2', 'header3'])
      StyleRule(
        BlockSelector.all.after(h),
        (doc, node) => {
          Styles.padding: const CascadingPadding.only(top: ErrySpace.x1),
        },
      ),
    StyleRule(
      const BlockSelector('blockquote'),
      (doc, node) => {
        Styles.textStyle: ErryText.fliesstext.copyWith(color: c.text2),
        Styles.borderRadius: BorderRadius.zero,
        Styles.backgroundColor: const Color(0x00000000),
      },
    ),
    StyleRule(
      BlockSelector.all.last(),
      (doc, node) => {Styles.padding: const CascadingPadding.only(bottom: 96)},
    ),
  ],
  inlineTextStyler: (attributions, style) {
    var s = style;
    for (final a in attributions) {
      if (a == boldAttribution) {
        s = s.copyWith(fontWeight: FontWeight.w600);
      } else if (a == italicsAttribution) {
        s = s.copyWith(fontStyle: FontStyle.italic);
      } else if (a == underlineAttribution) {
        s = s.copyWith(decoration: TextDecoration.underline);
      } else if (a == strikethroughAttribution) {
        s = s.copyWith(decoration: TextDecoration.lineThrough);
      } else if (a == codeAttribution) {
        s = s.copyWith(
          fontFamily: 'Menlo',
          fontSize: (s.fontSize ?? 15) * 0.9,
          backgroundColor: c.hover,
        );
      } else if (a is LinkAttribution) {
        s = s.copyWith(
          decoration: TextDecoration.underline,
          decorationColor: c.text3,
        );
      }
    }
    return s;
  },
  inlineWidgetBuilders: defaultInlineWidgetBuilderChain,
);

SelectionStyles textAuswahl(ErryColors c) =>
    SelectionStyles(selectionColor: c.markierung);

/// Ebenen über dem Text: Cursor in Erry-Farbe; auf dem iPhone zusätzlich
/// die Markier-Griffe und die Werkzeugleiste (Kopieren, Einsetzen).
List<SuperEditorLayerBuilder> textEbenen(
  ErryColors c, {
  bool touch = false,
}) => [
  if (touch) ...[
    const SuperEditorIosToolbarFocalPointDocumentLayerBuilder(),
    SuperEditorIosHandlesDocumentLayerBuilder(handleColor: c.text1),
  ],
  DefaultCaretOverlayBuilder(caretStyle: CaretStyle(width: 2, color: c.text1)),
];

/// Checkbox-Zeilen in Erry-Optik. Ist die Zeile mit einer Aufgabe
/// verbunden, kommt der Haken-Zustand von dort ([erledigtVonAufgabe]) und
/// ein Klick hakt die Aufgabe ab ([aufgabeUmschalten]).
class CheckboxBaustein implements ComponentBuilder {
  CheckboxBaustein(
    this._editor, {
    required this.erledigtVonAufgabe,
    required this.aufgabeUmschalten,
  });

  final Editor _editor;
  final bool? Function(String aufgabeId) erledigtVonAufgabe;
  final void Function(String aufgabeId, bool erledigt) aufgabeUmschalten;

  /// Zeilen, die mit einer Aufgabe verbunden sind.
  final Set<String> _mitAufgabe = {};

  @override
  TaskComponentViewModel? createViewModel(
    Document document,
    DocumentNode node,
  ) {
    if (node is! TaskNode) return null;
    final aufgabe = node.metadata[aufgabeSchluessel] as String?;
    aufgabe == null ? _mitAufgabe.remove(node.id) : _mitAufgabe.add(node.id);
    final erledigt =
        (aufgabe == null ? null : erledigtVonAufgabe(aufgabe)) ??
        node.isComplete;
    return TaskComponentViewModel(
      nodeId: node.id,
      createdAt: node.metadata[NodeMetadata.createdAt] as DateTime?,
      padding: EdgeInsets.zero,
      indent: node.indent,
      indentCalculator: (style, einzug) => ErrySize.texteinzug * einzug,
      isComplete: erledigt,
      setComplete: (fertig) {
        _editor.execute([
          ChangeTaskCompletionRequest(nodeId: node.id, isComplete: fertig),
        ]);
        if (aufgabe != null) aufgabeUmschalten(aufgabe, fertig);
      },
      text: node.text,
      textDirection: TextDirection.ltr,
      textAlignment: TextAlign.left,
      textStyleBuilder: noStyleBuilder,
      selectionColor: const Color(0x00000000),
    );
  }

  @override
  Widget? createComponent(
    SingleColumnDocumentComponentContext componentContext,
    SingleColumnLayoutComponentViewModel componentViewModel,
  ) {
    if (componentViewModel is! TaskComponentViewModel) return null;
    return _Checkbox(
      key: componentContext.componentKey,
      viewModel: componentViewModel,
      mitAufgabe: _mitAufgabe.contains(componentViewModel.nodeId),
    );
  }
}

class _Checkbox extends StatefulWidget {
  const _Checkbox({
    required this.viewModel,
    required this.mitAufgabe,
    super.key,
  });

  final TaskComponentViewModel viewModel;
  final bool mitAufgabe;

  @override
  State<_Checkbox> createState() => _CheckboxState();
}

class _CheckboxState extends State<_Checkbox>
    with ProxyDocumentComponent<_Checkbox>, ProxyTextComposable {
  final _textKey = GlobalKey();

  @override
  GlobalKey<State<StatefulWidget>> get childDocumentComponentKey => _textKey;

  @override
  TextComposable get childTextComposable =>
      childDocumentComponentKey.currentState! as TextComposable;

  @override
  Widget build(BuildContext context) {
    final c = ErryTheme.of(context);
    final vm = widget.viewModel;
    final basis = vm.textStyleBuilder({});
    final zeile = (basis.fontSize ?? 15) * (basis.height ?? 1.6);
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(width: vm.indentCalculator(basis, vm.indent)),
        ErryHaken(
          key: ValueKey('textHaken:${vm.text.toPlainText()}'),
          erledigt: vm.isComplete,
          hoehe: zeile,
          onTap: () => vm.setComplete?.call(!vm.isComplete),
        ),
        const SizedBox(width: ErrySpace.x1),
        Expanded(
          child: TextComponent(
            key: _textKey,
            text: vm.text,
            textDirection: vm.textDirection,
            textAlign: vm.textAlignment,
            textStyleBuilder: (a) {
              final s = vm.textStyleBuilder(a);
              return vm.isComplete
                  ? s.copyWith(
                      color: c.text3,
                      decoration: TextDecoration.lineThrough,
                      decorationColor: c.text3,
                    )
                  : s;
            },
            inlineWidgetBuilders: vm.inlineWidgetBuilders,
            textSelection: vm.selection,
            selectionColor: vm.selectionColor,
            highlightWhenEmpty: vm.highlightWhenEmpty,
            underlines: vm.createUnderlines(),
          ),
        ),
        if (widget.mitAufgabe)
          SizedBox(
            height: zeile,
            child: Padding(
              padding: const EdgeInsets.only(left: ErrySpace.x2),
              child: Center(
                child: Text(
                  'Aufgabe',
                  style: ErryText.beschriftung.copyWith(color: c.text3),
                ),
              ),
            ),
          ),
      ],
    );
  }
}

/// Zitat mit Linie links (STIL.md, Text-Seiten).
class ZitatBaustein implements ComponentBuilder {
  const ZitatBaustein(this.c);

  final ErryColors c;

  static const _innen = BlockquoteComponentBuilder();

  @override
  SingleColumnLayoutComponentViewModel? createViewModel(
    Document document,
    DocumentNode node,
  ) => _innen.createViewModel(document, node);

  @override
  Widget? createComponent(
    SingleColumnDocumentComponentContext componentContext,
    SingleColumnLayoutComponentViewModel componentViewModel,
  ) {
    final innen = _innen.createComponent(componentContext, componentViewModel);
    if (innen == null) return null;
    return DecoratedBox(
      decoration: BoxDecoration(
        border: Border(left: BorderSide(color: c.linie, width: 2)),
      ),
      child: innen,
    );
  }
}
