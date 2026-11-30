import 'dart:io' show Platform;
import 'dart:ui' as ui;

import 'package:cupertino_ui/cupertino_ui.dart' show CupertinoTextField;
import 'package:erry_ui/erry_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:lucide_icons_flutter/lucide_icons_300.dart';
import 'package:window_manager/window_manager.dart';

import 'bausteine.dart';
import 'board.dart';
import 'model.dart';
import 'seiten.dart';

/// Fenster nach STIL.md, Abschnitt 2.
class Fenster extends StatelessWidget {
  const Fenster({required this.schluesselFuer, super.key});

  /// Liefert für jede Board-Seite einen eigenen, festen Schlüssel.
  final GlobalKey<BoardAnsichtState> Function(Object seite) schluesselFuer;

  @override
  Widget build(BuildContext context) {
    final z = Zustand.of(context);
    final c = ErryTheme.of(context);
    final seite = z.seite;
    final reduziert = ErryAccess.reduceMotion(context);

    Widget inhalt;
    if (seite == null) {
      inhalt = const Uebersicht();
    } else if (seite.art == SeitenArt.board) {
      inhalt = BoardAnsicht(key: schluesselFuer(seite), seite: seite);
    } else {
      inhalt = TextSeite(key: ObjectKey(seite), seite: seite);
    }

    return ColoredBox(
      color: c.rahmen,
      child: Stack(
        children: [
          Row(
            children: [
              AnimatedContainer(
                duration: reduziert
                    ? ErryMotion.reduziert
                    : ErryMotion.seitenleiste,
                curve: ErryMotion.seitenleisteKurve,
                width: z.seitenleiste ? ErrySize.seitenleiste : 0,
                child: const ClipRect(
                  child: OverflowBox(
                    alignment: Alignment.topLeft,
                    minWidth: ErrySize.seitenleiste,
                    maxWidth: ErrySize.seitenleiste,
                    child: _Seitenleiste(),
                  ),
                ),
              ),
              if (z.seitenleiste) const ErryHairline(vertical: true),
              Expanded(
                child: Column(
                  children: [
                    const _Topbar(),
                    const ErryHairline(),
                    Expanded(
                      child: Row(
                        children: [
                          Expanded(
                            child: Stack(
                              children: [
                                Positioned.fill(
                                  child: AnimatedSwitcher(
                                    duration: ErryMotion.tabWechsel,
                                    // Seiten füllen immer die ganze Fläche.
                                    layoutBuilder: (aktuell, vorige) => Stack(
                                      fit: StackFit.expand,
                                      children: [...vorige, ?aktuell],
                                    ),
                                    child: KeyedSubtree(
                                      key: ValueKey(
                                        '${z.aktiv.name}-${z.aktiv.letzterOrt}',
                                      ),
                                      child: inhalt,
                                    ),
                                  ),
                                ),
                                if (z.aufgabenPanel)
                                  Positioned(
                                    right: ErrySpace.x3,
                                    top: ErrySpace.x2,
                                    width: ErrySize.aufgabenPanel,
                                    child: Aufgleiten(
                                      child: ErryGlass(
                                        child: Padding(
                                          padding: const EdgeInsets.fromLTRB(
                                            ErrySpace.x3,
                                            10,
                                            ErrySpace.x3,
                                            ErrySpace.x2,
                                          ),
                                          child: AufgabenListe(
                                            projekt: z.aktiv,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                              ],
                            ),
                          ),
                          if (z.einstellungen && seite?.art == SeitenArt.board)
                            ..._einstellungen(context),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          if (z.dialogNeu) const _NeuesProjektDialog(),
        ],
      ),
    );
  }

  List<Widget> _einstellungen(BuildContext context) {
    final c = ErryTheme.of(context);
    final seite = Zustand.of(context).seite;
    final e = seite == null
        ? null
        : schluesselFuer(seite).currentState?.ausgewaehlt;
    Widget feld(String n, String w) => Expanded(
      child: Container(
        height: 28,
        margin: const EdgeInsets.only(right: ErrySpace.x2),
        padding: const EdgeInsets.symmetric(horizontal: ErrySpace.x2),
        alignment: Alignment.centerLeft,
        decoration: BoxDecoration(
          color: c.karte,
          borderRadius: BorderRadius.circular(ErryRadius.m),
          border: Border.all(color: c.linie, width: hairline(context)),
        ),
        child: Row(
          children: [
            Text(n, style: ErryText.klein.copyWith(color: c.text3)),
            const Spacer(),
            Text(w, style: ErryText.klein),
          ],
        ),
      ),
    );
    Widget abschnitt(String t) => Padding(
      padding: const EdgeInsets.only(top: ErrySpace.x4, bottom: ErrySpace.x2),
      child: Row(
        children: [
          Text(t, style: ErryText.beschriftung.copyWith(color: c.text2)),
          const Spacer(),
          Icon(LucideIcons300.chevronDown, size: 14, color: c.text3),
        ],
      ),
    );
    return [
      const ErryHairline(vertical: true),
      Container(
        width: ErrySize.einstellungsPanel,
        color: c.rahmen,
        padding: const EdgeInsets.all(ErrySpace.x4),
        child: e == null
            ? Text(
                'Nichts ausgewählt',
                style: ErryText.oberflaeche.copyWith(color: c.text3),
              )
            : Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    e.untertitel ??
                        switch (e.art) {
                          ElementArt.bild => 'Bild',
                          ElementArt.pdf => 'PDF',
                          ElementArt.text => 'Text',
                          ElementArt.notiz => 'Notiz',
                        },
                    style: ErryText.oberflaecheAktiv,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  abschnitt('Position und Größe'),
                  Row(
                    children: [
                      feld('X', '${e.rect.left.round()}'),
                      feld('Y', '${e.rect.top.round()}'),
                    ],
                  ),
                  const SizedBox(height: ErrySpace.x2),
                  Row(
                    children: [
                      feld('B', '${e.rect.width.round()}'),
                      feld('H', '${e.rect.height.round()}'),
                    ],
                  ),
                  abschnitt('Text'),
                  abschnitt('Füllung'),
                  abschnitt('Rahmen'),
                  abschnitt('Schatten und Deckkraft'),
                  abschnitt('Ebene'),
                ],
              ),
      ),
    ];
  }
}

bool get _mac => Platform.isMacOS;
bool get _windows => Platform.isWindows;

class _Seitenleiste extends StatelessWidget {
  const _Seitenleiste();

  @override
  Widget build(BuildContext context) {
    final z = Zustand.of(context);
    final c = ErryTheme.of(context);
    final bereiche = <String, List<Projekt>>{};
    for (final p in z.projekte) {
      bereiche.putIfAbsent(p.bereich, () => []).add(p);
    }
    Widget eintrag(
      IconData? icon,
      String t, {
      Projekt? projekt,
      bool aktiv = false,
      VoidCallback? onTap,
      String? zahl,
    }) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 1),
        child: GestureDetector(
          onTap: onTap,
          child: ErryActiveCard(
            active: aktiv,
            child: SizedBox(
              height: ErrySize.listenzeile,
              child: Row(
                children: [
                  const SizedBox(width: ErrySpace.x2),
                  if (projekt != null)
                    SizedBox(
                      width: 16,
                      child: Center(child: ProjektPunkt(projekt.farbe)),
                    )
                  else
                    Icon(icon, size: 16, color: c.text2),
                  const SizedBox(width: ErrySpace.x2),
                  Expanded(
                    child: Text(
                      t,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: aktiv ? ErryText.oberflaecheAktiv : null,
                    ),
                  ),
                  if (zahl != null)
                    Text(zahl, style: ErryText.klein.copyWith(color: c.text3)),
                  const SizedBox(width: ErrySpace.x2),
                ],
              ),
            ),
          ),
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Platz für die Ampel-Knöpfe auf dem Mac, zugleich Zieh-Fläche.
        DragToMoveArea(child: SizedBox(height: _mac ? 46 : ErrySpace.x2)),
        Expanded(
          child: ListView(
            padding: const EdgeInsets.symmetric(horizontal: ErrySpace.x2),
            children: [
              eintrag(LucideIcons300.sun, 'Heute', onTap: () {}),
              eintrag(LucideIcons300.inbox, 'Eingang', zahl: '3', onTap: () {}),
              eintrag(LucideIcons300.search, 'Suchen', onTap: () {}),
              for (final b in bereiche.entries) ...[
                Padding(
                  padding: const EdgeInsets.fromLTRB(
                    ErrySpace.x2,
                    ErrySpace.x4,
                    0,
                    ErrySpace.x1,
                  ),
                  child: Text(
                    b.key,
                    style: ErryText.beschriftung.copyWith(color: c.text3),
                  ),
                ),
                for (final p in b.value)
                  eintrag(
                    null,
                    p.name,
                    projekt: p,
                    aktiv: p == z.aktiv,
                    onTap: () => z.oeffne(p),
                  ),
              ],
              const SizedBox(height: ErrySpace.x2),
              eintrag(
                LucideIcons300.plus,
                'Neues Projekt',
                onTap: () => z.umschalten('dialog'),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _Topbar extends StatelessWidget {
  const _Topbar();

  @override
  Widget build(BuildContext context) {
    final z = Zustand.of(context);
    final c = ErryTheme.of(context);
    final p = z.aktiv;
    final seite = z.seite;
    final ueberfaellig = p.aufgaben.any((a) => a.ueberfaellig && !a.erledigt);
    return SizedBox(
      height: ErrySize.topbar,
      child: Stack(
        // Inhalt senkrecht mittig in der Topbar.
        alignment: Alignment.centerLeft,
        children: [
          // ignore: prefer_const_constructors
          Positioned.fill(
            // ignore: prefer_const_constructors
            child: DragToMoveArea(child: SizedBox.expand()),
          ),
          Row(
            children: [
              // Auf dem Mac sitzen bei eingeklappter Seitenleiste die
              // Ampel-Knöpfe hier.
              SizedBox(width: (_mac && !z.seitenleiste) ? 88 : ErrySpace.x2),
              Knopf(
                icon: LucideIcons300.panelLeft,
                tooltip: 'Seitenleiste',
                onTap: () => z.umschalten('seitenleiste'),
              ),
              const SizedBox(width: ErrySpace.x1),
              Knopf(
                icon: seite == null ? null : LucideIcons300.chevronLeft,
                label: p.name,
                aktiv: seite == null,
                farbe: c.text1,
                onTap: z.zurUebersicht,
              ),
              const SizedBox(width: ErrySpace.x2),
              if (seite != null && p.seiten.length > 1)
                Flexible(
                  child: SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: [
                        for (final (i, s) in p.seiten.indexed)
                          Padding(
                            padding: const EdgeInsets.only(right: 2),
                            child: Knopf(
                              label: s.titel,
                              aktiv: identical(s, seite),
                              onTap: () => z.zeigeSeite(i),
                            ),
                          ),
                      ],
                    ),
                  ),
                )
              else
                const Spacer(),
              if (seite != null && p.seiten.length > 1) const Spacer(),
              if (p.aufgaben.isNotEmpty)
                Knopf(
                  icon: LucideIcons300.squareCheck,
                  label: '${p.erledigt}/${p.aufgaben.length}',
                  erhaben: true,
                  aktiv: z.aufgabenPanel,
                  farbe: ueberfaellig ? c.ueberfaellig : null,
                  onTap: () => z.umschalten('aufgaben'),
                ),
              const SizedBox(width: ErrySpace.x1),
              Knopf(
                icon: LucideIcons300.calendar,
                label: 'Di 10:00',
                erhaben: true,
                onTap: () {},
              ),
              if (seite?.art == SeitenArt.board) ...[
                const SizedBox(width: ErrySpace.x1),
                Knopf(
                  icon: LucideIcons300.slidersHorizontal,
                  aktiv: z.einstellungen,
                  tooltip: 'Einstellungen',
                  onTap: () => z.umschalten('einstellungen'),
                ),
              ],
              const SizedBox(width: ErrySpace.x2),
              if (_windows) const _WindowsKnoepfe(),
            ],
          ),
        ],
      ),
    );
  }
}

/// Eigene Fensterknöpfe für Windows (STIL.md, 2), inkl. Snap-Layouts.
class _WindowsKnoepfe extends StatelessWidget {
  const _WindowsKnoepfe();

  @override
  Widget build(BuildContext context) {
    final c = ErryTheme.of(context);
    Window? w() => WindowManager.instance.getCurrent();
    return Row(
      children: [
        Knopf(
          icon: LucideIcons300.minus,
          breite: 46,
          hoehe: ErrySize.topbar,
          radius: 0,
          onTap: () => w()?.minimize(),
        ),
        MaximizeButtonArea(
          child: Knopf(
            icon: LucideIcons300.square,
            breite: 46,
            hoehe: ErrySize.topbar,
            radius: 0,
            onTap: () {
              final f = w();
              if (f == null) return;
              f.isMaximized ? f.restore() : f.maximize();
            },
          ),
        ),
        Knopf(
          icon: LucideIcons300.x,
          breite: 46,
          hoehe: ErrySize.topbar,
          radius: 0,
          hoverFarbe: c.ueberfaellig,
          onTap: () => w()?.close(),
        ),
      ],
    );
  }
}

class _NeuesProjektDialog extends StatefulWidget {
  const _NeuesProjektDialog();

  @override
  State<_NeuesProjektDialog> createState() => _NeuesProjektDialogState();
}

class _NeuesProjektDialogState extends State<_NeuesProjektDialog> {
  final _name = TextEditingController();
  final _nameFokus = FocusNode();

  @override
  void initState() {
    super.initState();
    // Cursor sofort ins Namensfeld (autofocus allein reicht hier nicht).
    WidgetsBinding.instance.addPostFrameCallback(
      (_) => _nameFokus.requestFocus(),
    );
  }

  String _bereich = 'Uni';
  SeitenArt _art = SeitenArt.board;

  @override
  void dispose() {
    _name.dispose();
    _nameFokus.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final z = Zustand.of(context);
    final c = ErryTheme.of(context);
    final reduziert =
        ErryAccess.reduceTransparency(context) ||
        ErryAccess.reduceMotion(context);
    void anlegen() => z.neuesProjekt(_name.text, _bereich, _art);

    Widget wahl<T>(T wert, T aktuell, String text, ValueChanged<T> setzen) =>
        Padding(
          padding: const EdgeInsets.only(right: 6),
          child: Knopf(
            label: text,
            aktiv: wert == aktuell,
            radius: ErryRadius.m,
            onTap: () => setState(() => setzen(wert)),
          ),
        );

    return Positioned.fill(
      child: GestureDetector(
        onTap: () => z.umschalten('dialog'),
        child: TweenAnimationBuilder<double>(
          tween: Tween(begin: 0, end: 1),
          duration: reduziert ? ErryMotion.reduziert : ErryMotion.dialogAuf,
          curve: ErryMotion.dialog,
          builder: (context, t, kind) => Stack(
            children: [
              Positioned.fill(
                child: Opacity(
                  opacity: t.clamp(0, 1),
                  child: ErryAccess.reduceTransparency(context)
                      ? ColoredBox(color: c.schleier)
                      : BackdropFilter(
                          filter: ui.ImageFilter.blur(
                            sigmaX: ErryGlassRecipe.blurSigmaSchleier,
                            sigmaY: ErryGlassRecipe.blurSigmaSchleier,
                          ),
                          child: ColoredBox(color: c.schleier),
                        ),
                ),
              ),
              Center(
                child: Opacity(
                  opacity: t.clamp(0, 1),
                  child: Transform.translate(
                    offset: Offset(0, (1 - t) * 8),
                    child: Transform.scale(scale: 0.98 + 0.02 * t, child: kind),
                  ),
                ),
              ),
            ],
          ),
          child: GestureDetector(
            onTap: () {},
            child: SizedBox(
              width: ErrySize.dialog,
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
                        'Neues Projekt',
                        style: ErryText.zwischenueberschrift,
                      ),
                      const SizedBox(height: ErrySpace.x4),
                      Text(
                        'Name',
                        style: ErryText.beschriftung.copyWith(color: c.text3),
                      ),
                      const SizedBox(height: ErrySpace.x1),
                      CupertinoTextField(
                        controller: _name,
                        focusNode: _nameFokus,
                        placeholder: 'Entwerfen 4',
                        placeholderStyle: ErryText.oberflaeche.copyWith(
                          color: c.text3,
                        ),
                        style: ErryText.oberflaeche.copyWith(color: c.text1),
                        cursorColor: c.text1,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 8,
                        ),
                        decoration: BoxDecoration(
                          color: c.hover,
                          borderRadius: BorderRadius.circular(ErryRadius.m),
                        ),
                        onSubmitted: (_) => anlegen(),
                      ),
                      const SizedBox(height: ErrySpace.x4),
                      Text(
                        'Bereich',
                        style: ErryText.beschriftung.copyWith(color: c.text3),
                      ),
                      const SizedBox(height: ErrySpace.x1),
                      Row(
                        children: [
                          for (final b in ['Uni', 'Apps', 'Leben'])
                            wahl(b, _bereich, b, (v) => _bereich = v),
                        ],
                      ),
                      const SizedBox(height: ErrySpace.x4),
                      Text(
                        'Beginnt mit',
                        style: ErryText.beschriftung.copyWith(color: c.text3),
                      ),
                      const SizedBox(height: ErrySpace.x1),
                      Row(
                        children: [
                          wahl(SeitenArt.board, _art, 'Board', (v) => _art = v),
                          wahl(SeitenArt.text, _art, 'Text', (v) => _art = v),
                        ],
                      ),
                      const SizedBox(height: ErrySpace.x6),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          Knopf(
                            label: 'Abbrechen',
                            onTap: () => z.umschalten('dialog'),
                          ),
                          const SizedBox(width: ErrySpace.x2),
                          Knopf(label: 'Anlegen', aktiv: true, onTap: anlegen),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
