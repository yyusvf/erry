import 'package:erry_core/erry_core.dart';
import 'package:erry_ui/erry_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import 'element_stil.dart';
import 'kamera.dart';
import 'szene.dart';
import 'werkzeug.dart';

/// Echtes Textfeld exakt über einem Text- oder Notiz-Element
/// (KONZEPT.md, 6): gleiche Schrift, mitgezoomt und mitgedreht, damit
/// Cursor, Markieren, Rechtschreibung, Emoji und Diktat funktionieren.
///
/// Fertig mit Klick daneben, Escape oder ⌘↩; [onFertig] bekommt den Text.
class TextBearbeiter extends StatefulWidget {
  const TextBearbeiter({
    required this.element,
    required this.kamera,
    required this.onFertig,
    this.onHoehe,
    super.key,
  });

  final BoardElement element;
  final Kamera kamera;
  final void Function(String text, double hoehe) onFertig;

  /// Neue Höhe des Textes schon beim Tippen, damit Rahmen und Fläche des
  /// Elements gleich mitwachsen (Feedback-Runde 1). Nur bei Texten.
  final void Function(double hoehe)? onHoehe;

  @override
  State<TextBearbeiter> createState() => _TextBearbeiterState();
}

class _TextBearbeiterState extends State<TextBearbeiter> {
  late final _c = TextEditingController(text: widget.element.inhalt);
  final _fokus = FocusNode();
  final _feld = GlobalKey();
  bool _fertig = false;
  double? _gemeldet;

  @override
  void initState() {
    super.initState();
    _c.addListener(_hoeheMelden);
    _fokus.addListener(() {
      if (!_fokus.hasFocus) _beenden();
    });
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _fokus.requestFocus();
      _c.selection = TextSelection(baseOffset: 0, extentOffset: _c.text.length);
    });
  }

  @override
  void dispose() {
    _c.dispose();
    _fokus.dispose();
    super.dispose();
  }

  void _hoeheMelden() {
    if (widget.onHoehe == null || widget.element.art != ElementArt.text) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || _fertig) return;
      final box = _feld.currentContext?.findRenderObject() as RenderBox?;
      final h = box?.size.height;
      if (h == null || h == _gemeldet) return;
      _gemeldet = h;
      widget.onHoehe!(h);
    });
  }

  void _beenden() {
    if (_fertig) return;
    _fertig = true;
    final box = _feld.currentContext?.findRenderObject() as RenderBox?;
    widget.onFertig(_c.text, box?.size.height ?? widget.element.hoehe);
  }

  @override
  Widget build(BuildContext context) {
    final c = ErryTheme.of(context);
    final e = widget.element;
    final bereich = textBereich(e);
    final notiz = e.art == ElementArt.notiz;
    return AnimatedBuilder(
      animation: widget.kamera,
      builder: (context, kind) {
        final k = widget.kamera;
        final m = e.mitte;
        // Board → Bildschirm, dazu die Drehung um die Mitte des Elements.
        final matrix = Matrix4.identity()
          ..translateByDouble(k.pan.dx, k.pan.dy, 0, 1)
          ..scaleByDouble(k.zoom, k.zoom, 1, 1)
          ..translateByDouble(m.dx, m.dy, 0, 1)
          ..rotateZ(e.drehung)
          ..translateByDouble(-m.dx, -m.dy, 0, 1)
          ..translateByDouble(bereich.left, bereich.top, 0, 1);
        return Transform(
          transform: matrix,
          alignment: Alignment.topLeft,
          child: kind,
        );
      },
      child: Align(
        alignment: Alignment.topLeft,
        child: SizedBox(
          width: bereich.width,
          // Notizen behalten ihre Größe, Text wächst nach unten.
          height: notiz ? bereich.height : null,
          child: Align(
            alignment: Alignment(-1, ElementStil.vertikalFaktor(e) * 2 - 1),
            child: Focus(
              onKeyEvent: (_, k) {
                if (k is! KeyDownEvent) return KeyEventResult.ignored;
                final enter =
                    k.logicalKey == LogicalKeyboardKey.enter &&
                    (HardwareKeyboard.instance.isMetaPressed ||
                        HardwareKeyboard.instance.isControlPressed);
                if (k.logicalKey == LogicalKeyboardKey.escape || enter) {
                  _fokus.unfocus();
                  return KeyEventResult.handled;
                }
                return KeyEventResult.ignored;
              },
              child: EditableText(
                key: _feld,
                controller: _c,
                focusNode: _fokus,
                style: elementSchrift(e, c),
                cursorColor: c.text1,
                cursorWidth: 2,
                backgroundCursorColor: c.text3,
                selectionColor: c.markierung,
                maxLines: null,
                keyboardType: TextInputType.multiline,
                textAlign: ElementStil.textAusrichtung(e),
                textInputAction: TextInputAction.newline,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
