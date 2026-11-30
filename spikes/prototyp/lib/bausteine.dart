import 'package:erry_ui/erry_ui.dart';
import 'package:flutter/widgets.dart';

/// Knopf nach STIL.md, Abschnitt 8: Hover, Druck, Aktiv-Karte.
class Knopf extends StatefulWidget {
  const Knopf({
    required this.onTap,
    this.icon,
    this.label,
    this.aktiv = false,
    this.erhaben = false,
    this.farbe,
    this.radius = ErryRadius.s,
    this.hoehe = ErrySize.knopf,
    this.breite,
    this.hoverFarbe,
    this.tooltip,
    super.key,
  });

  final VoidCallback onTap;
  final IconData? icon;
  final String? label;

  /// Aktiv = weiße Aktiv-Karte.
  final bool aktiv;

  /// Erhaben = auch inaktiv als Karte (z. B. Knöpfe in der Topbar).
  final bool erhaben;
  final Color? farbe;
  final double radius;
  final double hoehe;
  final double? breite;
  final Color? hoverFarbe;
  final String? tooltip;

  @override
  State<Knopf> createState() => _KnopfState();
}

class _KnopfState extends State<Knopf> {
  bool _hover = false;
  bool _unten = false;

  @override
  Widget build(BuildContext context) {
    final c = ErryTheme.of(context);
    final karte = widget.aktiv || widget.erhaben;
    final vorder = widget.farbe ?? (widget.aktiv ? c.text1 : c.text2);
    final hover = widget.hoverFarbe;
    Color grund;
    if (_hover && hover != null) {
      grund = hover;
    } else if (karte) {
      grund = c.karte;
    } else if (_unten) {
      grund = Color.lerp(c.hover, c.text1, 0.05)!;
    } else if (_hover) {
      grund = c.hover;
    } else {
      grund = const Color(0x00000000);
    }
    final inhalt = Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (widget.icon != null)
          Icon(
            widget.icon,
            size: 16,
            color: _hover && hover != null ? const Color(0xFFFFFFFF) : vorder,
          ),
        if (widget.icon != null && widget.label != null)
          const SizedBox(width: 6),
        if (widget.label != null)
          Text(
            widget.label!,
            style:
                (widget.aktiv
                        ? ErryText.oberflaecheAktiv
                        : ErryText.oberflaeche)
                    .copyWith(color: vorder),
          ),
      ],
    );
    Widget knopf = MouseRegion(
      cursor: SystemMouseCursors.basic,
      onEnter: (_) => setState(() => _hover = true),
      onExit: (_) => setState(() => _hover = false),
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTapDown: (_) => setState(() => _unten = true),
        onTapCancel: () => setState(() => _unten = false),
        onTapUp: (_) => setState(() => _unten = false),
        onTap: widget.onTap,
        child: AnimatedScale(
          scale: _unten ? ErryMotion.druckSkalierung : 1,
          duration: ErryMotion.druecken,
          child: AnimatedContainer(
            duration: ErryMotion.hover,
            curve: ErryMotion.ausklingend,
            height: widget.hoehe,
            width: widget.breite,
            padding: widget.breite == null
                ? EdgeInsets.symmetric(
                    horizontal: widget.label == null ? 6 : 10,
                  )
                : EdgeInsets.zero,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: grund,
              borderRadius: BorderRadius.circular(widget.radius),
              border: Border.all(
                width: 0.5,
                color: karte
                    ? const Color(0x0F000000)
                    : const Color(0x00000000),
              ),
              boxShadow: karte ? ErryShadow.aktivKarte : const [],
            ),
            child: inhalt,
          ),
        ),
      ),
    );
    if (widget.tooltip != null) {
      // Kennung, damit Prüfskripte den Knopf finden.
      knopf = KeyedSubtree(
        key: ValueKey('knopf:${widget.tooltip}'),
        child: Semantics(label: widget.tooltip, button: true, child: knopf),
      );
    }
    return knopf;
  }
}

/// Kleiner Projekt-Punkt (STIL.md, 5).
class ProjektPunkt extends StatelessWidget {
  const ProjektPunkt(this.farbe, {super.key});

  final ProjektFarbe farbe;

  @override
  Widget build(BuildContext context) => Container(
    width: ErrySize.projektPunkt,
    height: ErrySize.projektPunkt,
    decoration: BoxDecoration(
      color: farbe.farbe,
      borderRadius: BorderRadius.circular(2),
    ),
  );
}

/// Panel, das beim Öffnen weich hochgleitet (STIL.md, 11).
class Aufgleiten extends StatelessWidget {
  const Aufgleiten({required this.child, super.key});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final reduziert = ErryAccess.reduceMotion(context);
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: reduziert ? ErryMotion.reduziert : ErryMotion.panelAuf,
      curve: ErryMotion.ausklingend,
      builder: (context, t, kind) => Opacity(
        opacity: t,
        child: Transform.translate(
          offset: Offset(0, reduziert ? 0 : (1 - t) * ErryMotion.panelHub),
          child: Transform.scale(
            scale: reduziert ? 1 : 0.98 + 0.02 * t,
            child: kind,
          ),
        ),
      ),
      child: child,
    );
  }
}
