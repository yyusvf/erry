import 'dart:async';

import 'package:cupertino_ui/cupertino_ui.dart' show CupertinoTextField;
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:lucide_icons_flutter/lucide_icons_300.dart';

import 'colors.dart';
import 'materials.dart';
import 'theme.dart';
import 'tokens.dart';
import 'typography.dart';

/// Knopf nach STIL.md, Abschnitt 8: Hover, Druck, Aktiv-Karte.
class ErryKnopf extends StatefulWidget {
  const ErryKnopf({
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
    this.hinweis,
    this.linksbuendig = false,
    super.key,
  });

  final VoidCallback? onTap;

  /// Inhalt links statt mittig, wenn der Knopf breiter ist (Menüs).
  final bool linksbuendig;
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

  /// Beschreibung für Bildschirmleser und Prüfskripte.
  final String? hinweis;

  @override
  State<ErryKnopf> createState() => _ErryKnopfState();
}

class _ErryKnopfState extends State<ErryKnopf> {
  bool _hover = false;
  bool _unten = false;

  @override
  Widget build(BuildContext context) {
    final c = ErryTheme.of(context);
    final karte = widget.aktiv || widget.erhaben;
    final vorder = widget.farbe ?? (widget.aktiv ? c.text1 : c.text2);
    final eigeneHover = _hover && widget.hoverFarbe != null;
    Color grund;
    if (eigeneHover) {
      grund = widget.hoverFarbe!;
    } else if (karte) {
      grund = c.karte;
    } else if (_hover || _unten) {
      grund = c.hover;
    } else {
      grund = const Color(0x00000000);
    }
    final zeichen = eigeneHover ? const Color(0xFFFFFFFF) : vorder;
    Widget knopf = MouseRegion(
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
            // Nur mit fester Breite zentrieren – sonst wäre der Knopf so
            // breit wie der verfügbare Platz.
            alignment: widget.breite != null ? Alignment.center : null,
            decoration: BoxDecoration(
              color: grund,
              borderRadius: BorderRadius.circular(widget.radius),
              border: Border.all(
                width: 0.5,
                color: karte && !eigeneHover
                    ? const Color(0x0F000000)
                    : const Color(0x00000000),
              ),
              boxShadow: karte && !eigeneHover
                  ? ErryShadow.aktivKarte
                  : const [],
            ),
            child: Align(
              widthFactor: 1,
              alignment: widget.linksbuendig
                  ? Alignment.centerLeft
                  : Alignment.center,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (widget.icon != null)
                    Icon(widget.icon, size: 16, color: zeichen),
                  if (widget.icon != null && widget.label != null)
                    const SizedBox(width: 6),
                  if (widget.label != null)
                    Flexible(
                      child: Text(
                        widget.label!,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style:
                            (widget.aktiv
                                    ? ErryText.oberflaecheAktiv
                                    : ErryText.oberflaeche)
                                .copyWith(color: zeichen),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
    if (widget.hinweis != null) {
      knopf = KeyedSubtree(
        key: ValueKey('knopf:${widget.hinweis}'),
        child: Semantics(label: widget.hinweis, button: true, child: knopf),
      );
    }
    return knopf;
  }
}

/// Eingabefeld nach STIL.md (Radius m, Hover-Fläche, Fokus-Ring).
class ErryEingabe extends StatelessWidget {
  const ErryEingabe({
    required this.controller,
    this.platzhalter,
    this.fokus,
    this.autofokus = false,
    this.onSubmitted,
    this.schlicht = false,
    super.key,
  });

  final TextEditingController controller;
  final String? platzhalter;
  final FocusNode? fokus;
  final bool autofokus;
  final ValueChanged<String>? onSubmitted;

  /// Ohne Fläche und Innenabstand, z. B. zum Umbenennen direkt in einer
  /// Listenzeile.
  final bool schlicht;

  @override
  Widget build(BuildContext context) {
    final c = ErryTheme.of(context);
    return CupertinoTextField(
      controller: controller,
      focusNode: fokus,
      autofocus: autofokus,
      placeholder: platzhalter,
      placeholderStyle: ErryText.oberflaeche.copyWith(color: c.text3),
      style: ErryText.oberflaeche.copyWith(color: c.text1),
      cursorColor: c.text1,
      padding: schlicht
          ? EdgeInsets.zero
          : const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: schlicht
          ? null
          : BoxDecoration(
              color: c.hover,
              borderRadius: BorderRadius.circular(ErryRadius.m),
            ),
      onSubmitted: onSubmitted,
    );
  }
}

/// Kleiner Projekt-Punkt (STIL.md, 5).
class ErryProjektPunkt extends StatelessWidget {
  const ErryProjektPunkt(this.farbe, {super.key});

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
class ErryAufgleiten extends StatelessWidget {
  const ErryAufgleiten({required this.child, super.key});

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

/// Ein Eintrag in einem [erryMenueZeigen]-Menü.
class MenueEintrag {
  const MenueEintrag(this.text, this.aktion, {this.icon, this.gefahr = false});

  final String text;
  final VoidCallback aktion;
  final IconData? icon;

  /// Rot (z. B. „In den Papierkorb“).
  final bool gefahr;
}

/// Zeigt ein Kontextmenü aus Glas an [position] (globale Koordinaten).
void erryMenueZeigen(
  BuildContext context,
  Offset position,
  List<MenueEintrag> eintraege,
) {
  final overlay = Overlay.of(context);
  late final OverlayEntry eintrag;
  void schliessen() => eintrag.remove();
  eintrag = OverlayEntry(
    builder: (ctx) {
      final c = ErryTheme.of(ctx);
      final groesse = MediaQuery.sizeOf(ctx);
      const breite = 220.0;
      final links = position.dx + breite > groesse.width
          ? groesse.width - breite - 8
          : position.dx;
      // Passt es unten nicht hin, rückt das Menü nach oben.
      final hoehe = eintraege.length * ErrySize.zeile(ctx) + 10;
      final oben = position.dy + hoehe > groesse.height - 8
          ? (groesse.height - hoehe - 8).clamp(8.0, double.infinity)
          : position.dy;
      return Stack(
        children: [
          Positioned.fill(
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: schliessen,
              onSecondaryTap: schliessen,
            ),
          ),
          Positioned(
            left: links,
            top: oben,
            width: breite,
            child: Focus(
              autofocus: true,
              onKeyEvent: (_, e) {
                if (e is KeyDownEvent &&
                    e.logicalKey == LogicalKeyboardKey.escape) {
                  schliessen();
                  return KeyEventResult.handled;
                }
                return KeyEventResult.ignored;
              },
              child: ErryAufgleiten(
                child: ErryGlass(
                  child: Padding(
                    padding: const EdgeInsets.all(5),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        for (final m in eintraege)
                          ErryKnopf(
                            icon: m.icon,
                            label: m.text,
                            radius: ErryRadius.m,
                            hoehe: ErrySize.zeile(ctx),
                            linksbuendig: true,
                            farbe: m.gefahr ? c.ueberfaellig : c.text1,
                            hinweis: 'menue:${m.text}',
                            onTap: () {
                              schliessen();
                              m.aktion();
                            },
                          ),
                      ],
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
  overlay.insert(eintrag);
}

/// Zeigt einen Dialog aus Glas mit unscharfem Hintergrund (STIL.md, 3).
/// [inhalt] bekommt eine Funktion zum Schließen.
Future<T?> erryDialogZeigen<T>(
  BuildContext context, {
  required String titel,
  required Widget Function(BuildContext, void Function([T?])) inhalt,
  double breite = ErrySize.dialog,
}) {
  final overlay = Overlay.of(context);
  final fertig = Completer<T?>();
  late final OverlayEntry eintrag;
  void schliessen([T? wert]) {
    if (fertig.isCompleted) return;
    eintrag.remove();
    fertig.complete(wert);
  }

  eintrag = OverlayEntry(
    builder: (ctx) => _DialogRahmen(
      titel: titel,
      breite: breite,
      onSchliessen: schliessen,
      child: inhalt(ctx, schliessen),
    ),
  );
  overlay.insert(eintrag);
  return fertig.future;
}

class _DialogRahmen extends StatelessWidget {
  const _DialogRahmen({
    required this.titel,
    required this.breite,
    required this.onSchliessen,
    required this.child,
  });

  final String titel;
  final double breite;
  final VoidCallback onSchliessen;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final c = ErryTheme.of(context);
    final reduziert =
        ErryAccess.reduceTransparency(context) ||
        ErryAccess.reduceMotion(context);
    return Focus(
      autofocus: true,
      onKeyEvent: (_, e) {
        if (e is KeyDownEvent && e.logicalKey == LogicalKeyboardKey.escape) {
          onSchliessen();
          return KeyEventResult.handled;
        }
        return KeyEventResult.ignored;
      },
      child: TweenAnimationBuilder<double>(
        tween: Tween(begin: 0, end: 1),
        duration: reduziert ? ErryMotion.reduziert : ErryMotion.dialogAuf,
        curve: ErryMotion.dialog,
        builder: (context, t, kind) => Stack(
          children: [
            Positioned.fill(
              child: GestureDetector(
                onTap: onSchliessen,
                child: Opacity(
                  opacity: t.clamp(0, 1),
                  child: ErrySchleier(farbe: c.schleier),
                ),
              ),
            ),
            // Über der Bildschirmtastatur bleiben (iPhone).
            Padding(
              padding: EdgeInsets.only(
                bottom: MediaQuery.viewInsetsOf(context).bottom,
              ),
              child: Center(
                child: Opacity(
                  opacity: t.clamp(0, 1),
                  child: Transform.translate(
                    offset: Offset(0, (1 - t) * 8),
                    child: Transform.scale(scale: 0.98 + 0.02 * t, child: kind),
                  ),
                ),
              ),
            ),
          ],
        ),
        child: SizedBox(
          width: breite,
          child: ErryGlass(
            strength: GlassStrength.stark,
            radius: ErryRadius.xl,
            child: Padding(
              padding: const EdgeInsets.all(ErrySpace.x6),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    titel,
                    style: ErryText.zwischenueberschrift.copyWith(
                      color: c.text1,
                    ),
                  ),
                  const SizedBox(height: ErrySpace.x4),
                  child,
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Beschriftung über einem Feld im Dialog.
class ErryFeldTitel extends StatelessWidget {
  const ErryFeldTitel(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: ErrySpace.x1),
    child: Text(
      text,
      style: ErryText.beschriftung.copyWith(color: ErryTheme.of(context).text3),
    ),
  );
}

/// Knopfzeile am Ende eines Dialogs: Abbrechen und Hauptaktion.
class ErryDialogKnoepfe extends StatelessWidget {
  const ErryDialogKnoepfe({
    required this.haupt,
    required this.onHaupt,
    required this.onAbbrechen,
    super.key,
  });

  final String haupt;
  final VoidCallback onHaupt;
  final VoidCallback onAbbrechen;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: ErrySpace.x6),
    child: Row(
      mainAxisAlignment: MainAxisAlignment.end,
      children: [
        ErryKnopf(label: 'Abbrechen', onTap: onAbbrechen),
        const SizedBox(width: ErrySpace.x2),
        ErryKnopf(label: haupt, aktiv: true, onTap: onHaupt, hinweis: haupt),
      ],
    ),
  );
}

/// Runder Haken zum Abhaken (Aufgaben, Checkboxen in Text-Seiten).
class ErryHaken extends StatefulWidget {
  const ErryHaken({
    required this.erledigt,
    required this.onTap,
    this.hoehe,
    super.key,
  });

  final bool erledigt;
  final VoidCallback onTap;

  /// Höhe der Klickfläche (Standard: Listenzeile; im Text die Zeilenhöhe).
  final double? hoehe;

  @override
  State<ErryHaken> createState() => _ErryHakenState();
}

class _ErryHakenState extends State<ErryHaken> {
  bool _hover = false;

  @override
  Widget build(BuildContext context) {
    final c = ErryTheme.of(context);
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _hover = true),
      onExit: (_) => setState(() => _hover = false),
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: widget.onTap,
        child: SizedBox(
          width: 22,
          height: widget.hoehe ?? ErrySize.zeile(context),
          child: Center(
            child: AnimatedContainer(
              duration: ErryMotion.hover,
              width: ErrySize.haken,
              height: ErrySize.haken,
              decoration: BoxDecoration(
                color: widget.erledigt ? c.text2 : null,
                shape: BoxShape.circle,
                border: Border.all(
                  color: widget.erledigt
                      ? c.text2
                      : (_hover ? c.text2 : c.text3),
                ),
              ),
              child: widget.erledigt
                  ? Icon(LucideIcons300.check, size: 10, color: c.karte)
                  : null,
            ),
          ),
        ),
      ),
    );
  }
}
