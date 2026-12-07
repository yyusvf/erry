import 'package:flutter/rendering.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/widgets.dart';

import 'theme.dart';
import 'tokens.dart';

/// Ordnet die Einträge an, z. B. in einer `Column` oder einem `Wrap`.
typedef SortierAnordnung = Widget Function(
  BuildContext context,
  List<Widget> kinder,
);

/// Liste, die sich per Ziehen umsortieren lässt (STIL.md, 11): Der
/// gezogene Eintrag hebt sich an und folgt dem Zeiger direkt, die anderen
/// gleiten schon während des Ziehens an ihre neue Stelle. Funktioniert für
/// Listen und Raster, weil jeder Eintrag selbst merkt, dass er wandert.
class ErrySortierbar<T> extends StatefulWidget {
  const ErrySortierbar({
    required this.eintraege,
    required this.schluessel,
    required this.bauen,
    required this.anordnen,
    required this.onVerschoben,
    this.ziehbar,
    this.radius = ErryRadius.s,
    super.key,
  });

  final List<T> eintraege;
  final String Function(T eintrag) schluessel;
  final Widget Function(BuildContext context, T eintrag) bauen;
  final SortierAnordnung anordnen;

  /// Nach dem Loslassen an neuer Stelle: die Nachbarn dort (null am Rand).
  final void Function(T eintrag, T? davor, T? danach) onVerschoben;

  /// Ob ein Eintrag gerade gezogen werden darf (z. B. nicht beim Tippen).
  final bool Function(T eintrag)? ziehbar;

  /// Rundung der angehobenen Kopie.
  final double radius;

  @override
  State<ErrySortierbar<T>> createState() => _ErrySortierbarState<T>();
}

class _ErrySortierbarState<T> extends State<ErrySortierbar<T>>
    with SingleTickerProviderStateMixin {
  final _schluessel = <String, GlobalKey>{};
  final _bezug = GlobalKey();

  /// Reihenfolge während des Ziehens und bis die neuen Daten da sind.
  List<T>? _vorschau;
  String? _gezogen;
  OverlayEntry? _schwebend;
  Offset _griff = Offset.zero;
  Size _groesse = Size.zero;
  final _ecke = ValueNotifier<Offset>(Offset.zero);
  late final _ablegen = AnimationController(
    vsync: this,
    duration: ErryMotion.ablegen,
  );

  List<T> get _reihe => _vorschau ?? widget.eintraege;

  @override
  void didUpdateWidget(ErrySortierbar<T> alt) {
    super.didUpdateWidget(alt);
    if (_gezogen == null) _vorschau = null;
  }

  @override
  void dispose() {
    _schwebend?.remove();
    _ablegen.dispose();
    _ecke.dispose();
    super.dispose();
  }

  GlobalKey _key(String id) => _schluessel.putIfAbsent(id, GlobalKey.new);

  RenderBox? _box(String id) {
    final r = _schluessel[id]?.currentContext?.findRenderObject();
    return r is RenderBox && r.attached && r.hasSize ? r : null;
  }

  void _start(T e, DragStartDetails d) {
    if (_gezogen != null || _ablegen.isAnimating) return;
    final id = widget.schluessel(e);
    final box = _box(id);
    if (box == null) return;
    final ecke = box.localToGlobal(Offset.zero);
    _griff = d.globalPosition - ecke;
    _groesse = box.size;
    _ecke.value = ecke;
    final overlay = Overlay.of(context);
    final c = ErryTheme.of(context);
    final kopie = widget.bauen(context, e);
    _schwebend = OverlayEntry(
      builder: (ctx) => ValueListenableBuilder<Offset>(
        valueListenable: _ecke,
        builder: (ctx, ecke, kind) {
          final ort = (overlay.context.findRenderObject()! as RenderBox)
              .globalToLocal(ecke);
          return Positioned(
            left: ort.dx,
            top: ort.dy,
            width: _groesse.width,
            height: _groesse.height,
            child: kind!,
          );
        },
        child: IgnorePointer(
          child: Transform.scale(
            scale: ErryMotion.anheben,
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: c.karte,
                borderRadius: BorderRadius.circular(widget.radius),
                boxShadow: ErryShadow.schwebend,
              ),
              child: kopie,
            ),
          ),
        ),
      ),
    );
    overlay.insert(_schwebend!);
    setState(() {
      _gezogen = id;
      _vorschau = List.of(widget.eintraege);
    });
  }

  void _bewegen(DragUpdateDetails d) {
    final id = _gezogen;
    final reihe = _vorschau;
    if (id == null || reihe == null) return;
    _ecke.value = d.globalPosition - _griff;
    final mitte = _ecke.value + _groesse.center(Offset.zero);
    var bester = -1;
    var abstand = double.infinity;
    for (var i = 0; i < reihe.length; i++) {
      final b = _box(widget.schluessel(reihe[i]));
      if (b == null) continue;
      final m = b.localToGlobal(b.size.center(Offset.zero));
      final a = (m - mitte).distanceSquared;
      if (a < abstand) {
        abstand = a;
        bester = i;
      }
    }
    final alt = reihe.indexWhere((x) => widget.schluessel(x) == id);
    if (bester < 0 || bester == alt) return;
    setState(() => reihe.insert(bester, reihe.removeAt(alt)));
  }

  Future<void> _ende() async {
    final id = _gezogen;
    final reihe = _vorschau;
    if (id == null || reihe == null) return;
    // Die Kopie gleitet an ihren neuen Platz, erst dann wird getauscht.
    final ziel = _box(id)?.localToGlobal(Offset.zero);
    if (ziel != null && !ErryAccess.reduceMotion(context)) {
      final von = _ecke.value;
      void schritt() => _ecke.value = Offset.lerp(
        von,
        ziel,
        ErryMotion.ausklingend.transform(_ablegen.value),
      )!;
      _ablegen.addListener(schritt);
      await _ablegen.forward(from: 0);
      _ablegen.removeListener(schritt);
    }
    _schwebend?.remove();
    _schwebend = null;
    if (!mounted) return;
    final i = reihe.indexWhere((x) => widget.schluessel(x) == id);
    final vorher = widget.eintraege.indexWhere(
      (x) => widget.schluessel(x) == id,
    );
    setState(() {
      _gezogen = null;
      if (i == vorher) _vorschau = null;
    });
    if (i != vorher) {
      widget.onVerschoben(
        reihe[i],
        i > 0 ? reihe[i - 1] : null,
        i < reihe.length - 1 ? reihe[i + 1] : null,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final reduziert = ErryAccess.reduceMotion(context);
    return KeyedSubtree(
      key: _bezug,
      child: widget.anordnen(context, [
        for (final e in _reihe)
          _Wandernd(
            key: _key(widget.schluessel(e)),
            bezug: _bezug,
            dauer: reduziert ? Duration.zero : ErryMotion.umsortieren,
            child: Opacity(
              opacity: widget.schluessel(e) == _gezogen ? 0 : 1,
              child: GestureDetector(
                onPanStart: (widget.ziehbar?.call(e) ?? true)
                    ? (d) => _start(e, d)
                    : null,
                onPanUpdate: _bewegen,
                onPanEnd: (_) => _ende(),
                onPanCancel: _ende,
                child: widget.bauen(context, e),
              ),
            ),
          ),
      ]),
    );
  }
}

/// Merkt beim Zeichnen, dass sich der eigene Platz geändert hat, und
/// gleitet vom alten zum neuen Platz (ohne ein Bild am falschen Ort).
class _Wandernd extends SingleChildRenderObjectWidget {
  const _Wandernd({
    required this.bezug,
    required this.dauer,
    required super.child,
    super.key,
  });

  final GlobalKey bezug;
  final Duration dauer;

  @override
  _WanderndRender createRenderObject(BuildContext context) =>
      _WanderndRender(bezug, dauer);

  @override
  void updateRenderObject(BuildContext context, _WanderndRender r) => r
    ..bezug = bezug
    ..dauer = dauer;
}

class _WanderndRender extends RenderProxyBox {
  _WanderndRender(this.bezug, this.dauer);

  GlobalKey bezug;
  Duration dauer;
  Offset? _letzte;
  Offset _von = Offset.zero;
  Duration? _beginn;
  double _t = 1;
  Ticker? _ticker;

  Offset get _versatz =>
      _von * (1 - ErryMotion.ausklingend.transform(_t.clamp(0, 1)));

  @override
  void detach() {
    _ticker?.dispose();
    _ticker = null;
    super.detach();
  }

  void _tick(Duration seit) {
    _beginn ??= seit;
    final ms = dauer.inMicroseconds;
    _t = ms == 0 ? 1 : (seit - _beginn!).inMicroseconds / ms;
    if (_t >= 1) {
      _t = 1;
      _ticker?.stop();
    }
    markNeedsPaint();
  }

  @override
  void paint(PaintingContext context, Offset offset) {
    final b = bezug.currentContext?.findRenderObject();
    if (b is RenderBox && b.attached) {
      final ort = localToGlobal(Offset.zero, ancestor: b);
      final alt = _letzte;
      if (alt != null && (ort - alt).distance > 0.5 && dauer > Duration.zero) {
        _von = _versatz + (alt - ort);
        _t = 0;
        _beginn = null;
        _ticker ??= Ticker(_tick);
        if (!_ticker!.isActive) {
          // Erst nach dem Zeichnen starten (Ticker meldet sich sonst mitten
          // im Zeichnen).
          SchedulerBinding.instance.addPostFrameCallback((_) {
            if (attached && !(_ticker?.isActive ?? true)) _ticker!.start();
          });
        }
      }
      _letzte = ort;
    }
    context.paintChild(child!, offset + _versatz);
  }
}
