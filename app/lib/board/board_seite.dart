import 'dart:async';

import 'package:erry_board/erry_board.dart';
import 'package:erry_core/erry_core.dart';
import 'package:erry_data/erry_data.dart';
import 'package:flutter/widgets.dart';

/// Eine Board-Seite im Arbeitsmodus (PHASE-2.md): Elemente aus der
/// Datenbank, gezeichnet von der Board-Engine.
class BoardSeite extends StatefulWidget {
  const BoardSeite({required this.daten, required this.seiteId, super.key});

  final ErryDaten daten;
  final String seiteId;

  @override
  State<BoardSeite> createState() => _BoardSeiteState();
}

class _BoardSeiteState extends State<BoardSeite> {
  final _szene = Szene();
  final _kamera = Kamera();
  final _ansicht = GlobalKey<BoardAnsichtState>();
  StreamSubscription<List<BoardElement>>? _abo;
  bool _geladen = false;

  @override
  void initState() {
    super.initState();
    _abo = widget.daten.elemente(widget.seiteId).listen((liste) {
      if (!mounted) return;
      setState(() => _szene.aktualisieren(liste));
      if (!_geladen) {
        _geladen = true;
        WidgetsBinding.instance.addPostFrameCallback((_) => _startAnsicht());
      }
    });
  }

  /// Beim Öffnen: alles zeigen bzw. leeres Board mittig bei 100 %.
  void _startAnsicht() {
    final box = context.findRenderObject() as RenderBox?;
    if (box == null || !box.hasSize) return;
    final g = _szene.gesamt;
    if (g == null) {
      _kamera.setzen(box.size.center(Offset.zero), 1);
    } else {
      final (pan, zoom) = Kamera.eingepasst(g, box.size);
      _kamera.setzen(pan, zoom);
    }
  }

  @override
  void dispose() {
    _abo?.cancel();
    _kamera.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) =>
      BoardAnsicht(key: _ansicht, szene: _szene, kamera: _kamera);
}
