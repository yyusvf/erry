import 'dart:async';

import 'package:erry_board/erry_board.dart';
import 'package:erry_core/erry_core.dart';
import 'package:erry_data/erry_data.dart';
import 'package:erry_ui/erry_ui.dart';
import 'package:flutter/widgets.dart';

import 'pdf_quelle.dart';

/// Vorschaubild eines Boards auf der Seiten-Karte (PHASE-2.md, Schritt 10):
/// mit derselben Engine klein gezeichnet, alles eingepasst. So ist nichts
/// zu speichern oder zu synchronisieren, und die Vorschau ist immer aktuell.
/// Leeres Board: [leer].
class BoardVorschau extends StatefulWidget {
  const BoardVorschau({
    required this.daten,
    required this.seiteId,
    required this.leer,
    super.key,
  });

  final ErryDaten daten;
  final String seiteId;
  final Widget leer;

  @override
  State<BoardVorschau> createState() => _BoardVorschauState();
}

/// Bilder und PDF-Seiten für alle Vorschauen gemeinsam, mit kleinem
/// Budget (es werden nur die kleinsten Stufen gebraucht).
class _Gemeinsam {
  _Gemeinsam(this.daten)
    : bilder = BildSpeicher(laden: daten.dateiLesen, budget: 32 << 20),
      quelle = PdfQuelle(daten.dateiLesen) {
    pdfs = PdfSpeicher(rendern: quelle.rendern, budget: 16 << 20);
  }

  final ErryDaten daten;
  final BildSpeicher bilder;
  final PdfQuelle quelle;
  late final PdfSpeicher pdfs;

  static _Gemeinsam? _jetzt;

  /// Für jede Datenbank eigene Speicher (in Tests wechselt sie).
  static _Gemeinsam fuer(ErryDaten daten) {
    final da = _jetzt;
    if (da != null && identical(da.daten, daten)) return da;
    return _jetzt = _Gemeinsam(daten);
  }
}

class _BoardVorschauState extends State<BoardVorschau> {
  final _szene = Szene();
  final _kamera = Kamera();
  final _texte = TextSpeicher(groesse: 200);
  StreamSubscription<List<BoardElement>>? _abo;
  bool _leer = true;

  @override
  void initState() {
    super.initState();
    _abo = widget.daten.elemente(widget.seiteId).listen((liste) {
      if (!mounted) return;
      setState(() {
        _szene.aktualisieren(liste);
        _leer = liste.isEmpty;
      });
    });
  }

  @override
  void dispose() {
    unawaited(_abo?.cancel());
    _kamera.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_leer) return widget.leer;
    final g = _szene.gesamt;
    if (g == null) return widget.leer;
    final gemeinsam = _Gemeinsam.fuer(widget.daten);
    return LayoutBuilder(
      builder: (context, groesse) {
        final (pan, zoom) = Kamera.eingepasst(
          g,
          groesse.biggest,
          rand: ErryBoard.vorschauRand,
        );
        if (pan != _kamera.pan || zoom != _kamera.zoom) {
          _kamera.setzen(pan, zoom);
        }
        return IgnorePointer(
          child: CustomPaint(
            size: groesse.biggest,
            painter: BoardMaler(
              szene: _szene,
              kamera: _kamera,
              farben: ErryTheme.of(context),
              texte: _texte,
              raster: false,
              bilder: gemeinsam.bilder,
              pdfs: gemeinsam.pdfs,
              pixelDichte: MediaQuery.devicePixelRatioOf(context),
            ),
          ),
        );
      },
    );
  }
}
