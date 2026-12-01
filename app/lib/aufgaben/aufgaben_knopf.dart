import 'package:erry_core/erry_core.dart';
import 'package:erry_ui/erry_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:lucide_icons_flutter/lucide_icons_300.dart';

import '../umgebung.dart';
import 'aufgaben_liste.dart';

/// Knopf „4/9“ in der Topbar (KONZEPT.md, 4). Öffnet das Aufgaben-Panel aus
/// Glas; ein Klick daneben schließt es. Bei Überfälligem steht die Zahl rot.
class AufgabenKnopf extends StatefulWidget {
  const AufgabenKnopf({required this.projektId, super.key});

  final String projektId;

  @override
  State<AufgabenKnopf> createState() => _AufgabenKnopfState();
}

class _AufgabenKnopfState extends State<AufgabenKnopf> {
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

  void _oeffnen() {
    if (_panel != null) return _schliessen();
    final box = context.findRenderObject()! as RenderBox;
    final unten = box.localToGlobal(Offset(box.size.width, box.size.height));
    final overlay = Overlay.of(context);
    final projektId = widget.projektId;
    _panel = OverlayEntry(
      builder: (ctx) {
        final groesse = MediaQuery.sizeOf(ctx);
        final rechts = groesse.width - unten.dx;
        return Stack(
          children: [
            Positioned.fill(
              child: GestureDetector(
                key: const ValueKey('panel-schliessen'),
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
                        key: const ValueKey('aufgaben-panel'),
                        padding: const EdgeInsets.all(ErrySpace.x2),
                        child: AufgabenListe(projektId: projektId),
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
    overlay.insert(_panel!);
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final daten = Umgebung.daten(context);
    final c = ErryTheme.of(context);
    return StreamBuilder<List<Aufgabe>>(
      stream: daten.aufgaben(widget.projektId),
      builder: (context, s) {
        final alle = s.data ?? const <Aufgabe>[];
        final f = AufgabenBaum(alle).projekt;
        final jetzt = DateTime.now();
        final rot = alle.any((a) => a.ueberfaellig(jetzt));
        return ErryKnopf(
          icon: LucideIcons300.listChecks,
          label: f.gesamt == 0 ? null : '$f',
          erhaben: true,
          aktiv: _panel != null,
          farbe: rot ? c.ueberfaellig : null,
          hinweis: 'Aufgaben',
          onTap: _oeffnen,
        );
      },
    );
  }
}
