import 'package:erry_ui/erry_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

/// Knopf in der Topbar, der ein schwebendes Panel aus Glas öffnet
/// (KONZEPT.md, 4; STIL.md, 3). Ein Klick daneben oder Escape schließt es.
class PanelKnopf extends StatefulWidget {
  const PanelKnopf({
    required this.knopf,
    required this.inhalt,
    required this.name,
    super.key,
  });

  /// Der Knopf selbst; bekommt „offen“ und die Aktion zum Umschalten.
  final Widget Function(bool offen, VoidCallback umschalten) knopf;

  /// Inhalt des Panels.
  final WidgetBuilder inhalt;

  /// Für Schlüssel im Prüfskript: `<name>-panel`, `<name>-schliessen`.
  final String name;

  @override
  State<PanelKnopf> createState() => _PanelKnopfState();
}

class _PanelKnopfState extends State<PanelKnopf> {
  OverlayEntry? _panel;

  @override
  void dispose() {
    _panel?.remove();
    _panel = null;
    super.dispose();
  }

  void _schliessen() {
    _panel?.remove();
    _panel = null;
    if (mounted) setState(() {});
  }

  void _umschalten() {
    if (_panel != null) return _schliessen();
    final box = context.findRenderObject()! as RenderBox;
    final unten = box.localToGlobal(Offset(box.size.width, box.size.height));
    final inhalt = widget.inhalt;
    final name = widget.name;
    _panel = OverlayEntry(
      builder: (ctx) {
        final rechts = MediaQuery.sizeOf(ctx).width - unten.dx;
        return Stack(
          children: [
            Positioned.fill(
              child: GestureDetector(
                key: ValueKey('$name-schliessen'),
                behavior: HitTestBehavior.opaque,
                onTap: _schliessen,
                onSecondaryTap: _schliessen,
              ),
            ),
            Positioned(
              right: rechts,
              top: unten.dy + ErrySpace.x1,
              width: ErrySize.aufgabenPanel,
              child: Focus(
                autofocus: true,
                onKeyEvent: (_, e) {
                  if (e is KeyDownEvent &&
                      e.logicalKey == LogicalKeyboardKey.escape) {
                    _schliessen();
                    return KeyEventResult.handled;
                  }
                  return KeyEventResult.ignored;
                },
                child: ErryAufgleiten(
                  child: ErryGlass(
                    child: ConstrainedBox(
                      constraints: BoxConstraints(
                        maxHeight: ErrySize.glasMax.height,
                      ),
                      child: SingleChildScrollView(
                        key: ValueKey('$name-panel'),
                        padding: const EdgeInsets.all(ErrySpace.x2),
                        child: Builder(builder: inhalt),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        );
      },
    );
    Overlay.of(context).insert(_panel!);
    setState(() {});
  }

  @override
  Widget build(BuildContext context) =>
      widget.knopf(_panel != null, _umschalten);
}
