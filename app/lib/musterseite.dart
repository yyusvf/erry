import 'dart:ui' as ui;

import 'package:erry_ui/erry_ui.dart';
import 'package:flutter/widgets.dart';

/// Musterseite aus Phase 0, Schritt 2: zeigt alle Tokens aus docs/STIL.md,
/// damit sie mit Variante D der Materialstudie abgeglichen werden können.
class Musterseite extends StatelessWidget {
  const Musterseite({
    required this.brightness,
    required this.onBrightnessChanged,
    super.key,
  });

  final Brightness? brightness;
  final ValueChanged<Brightness?> onBrightnessChanged;

  @override
  Widget build(BuildContext context) {
    final c = ErryTheme.of(context);
    return ColoredBox(
      color: c.rahmen,
      child: DefaultTextStyle(
        style: ErryText.oberflaeche.copyWith(color: c.text1),
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(ErrySpace.x8),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 980),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Erry · Musterseite', style: ErryText.projekttitel),
                  const SizedBox(height: ErrySpace.x2),
                  Text(
                    'Alle Werte aus docs/STIL.md. Zum Abgleich mit Variante D '
                    'der Materialstudie. Das Board lässt sich ziehen.',
                    style: ErryText.fliesstext.copyWith(color: c.text2),
                  ),
                  const SizedBox(height: ErrySpace.x4),
                  _ModusWahl(value: brightness, onChanged: onBrightnessChanged),
                  const SizedBox(height: ErrySpace.x6),
                  const _Fenster(),
                  const SizedBox(height: ErrySpace.x8),
                  const _Abschnitt(titel: 'Farben', child: _Farben()),
                  const _Abschnitt(titel: 'Projekt-Punkte', child: _Punkte()),
                  const _Abschnitt(titel: 'Schrift', child: _Schrift()),
                  const _Abschnitt(
                    titel: 'Radien und Aktiv-Karte',
                    child: _Radien(),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _ModusWahl extends StatelessWidget {
  const _ModusWahl({required this.value, required this.onChanged});

  final Brightness? value;
  final ValueChanged<Brightness?> onChanged;

  @override
  Widget build(BuildContext context) {
    Widget option(String label, Brightness? b) =>
        _Knopf(label: label, active: value == b, onTap: () => onChanged(b));
    return Row(
      children: [
        option('System', null),
        const SizedBox(width: ErrySpace.x1),
        option('Hell', Brightness.light),
        const SizedBox(width: ErrySpace.x1),
        option('Dunkel (Entwurf)', Brightness.dark),
      ],
    );
  }
}

/// Einfacher Knopf als Aktiv-Karte mit Hover und Druck (STIL.md, 8).
class _Knopf extends StatefulWidget {
  const _Knopf({required this.label, required this.onTap, this.active = false});

  final String label;
  final VoidCallback onTap;
  final bool active;

  @override
  State<_Knopf> createState() => _KnopfState();
}

class _KnopfState extends State<_Knopf> {
  bool _hover = false;
  bool _down = false;

  @override
  Widget build(BuildContext context) {
    final c = ErryTheme.of(context);
    return MouseRegion(
      onEnter: (_) => setState(() => _hover = true),
      onExit: (_) => setState(() => _hover = false),
      child: GestureDetector(
        onTapDown: (_) => setState(() => _down = true),
        onTapCancel: () => setState(() => _down = false),
        onTapUp: (_) => setState(() => _down = false),
        onTap: widget.onTap,
        child: AnimatedScale(
          scale: _down ? ErryMotion.druckSkalierung : 1,
          duration: ErryMotion.druecken,
          child: AnimatedContainer(
            duration: ErryMotion.hover,
            height: ErrySize.knopf,
            padding: const EdgeInsets.symmetric(horizontal: ErrySpace.x3),
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: widget.active
                  ? c.karte
                  : (_hover ? c.hover : const Color(0x00000000)),
              borderRadius: BorderRadius.circular(ErryRadius.s),
              border: Border.all(
                width: 0.5,
                color: widget.active
                    ? const Color(0x0F000000)
                    : const Color(0x00000000),
              ),
              boxShadow: widget.active ? ErryShadow.aktivKarte : const [],
            ),
            child: Text(
              widget.label,
              style:
                  (widget.active
                          ? ErryText.oberflaecheAktiv
                          : ErryText.oberflaeche)
                      .copyWith(color: widget.active ? c.text1 : c.text2),
            ),
          ),
        ),
      ),
    );
  }
}

/// Nachbau von Variante D: Seitenleiste, Topbar, Board, Glas.
class _Fenster extends StatefulWidget {
  const _Fenster();

  @override
  State<_Fenster> createState() => _FensterState();
}

class _FensterState extends State<_Fenster> {
  bool _seitenleiste = true;
  bool _dialog = false;
  Offset _pan = const Offset(24, 24);

  @override
  Widget build(BuildContext context) {
    final c = ErryTheme.of(context);
    final reduceMotion = ErryAccess.reduceMotion(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          height: 480,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(ErryRadius.l),
            border: Border.all(color: c.linie, width: hairline(context)),
          ),
          clipBehavior: Clip.antiAlias,
          child: Stack(
            children: [
              Row(
                children: [
                  AnimatedContainer(
                    duration: reduceMotion
                        ? ErryMotion.reduziert
                        : ErryMotion.seitenleiste,
                    curve: ErryMotion.seitenleisteKurve,
                    width: _seitenleiste ? ErrySize.seitenleiste : 0,
                    color: c.rahmen,
                    child: const ClipRect(
                      child: OverflowBox(
                        alignment: Alignment.topLeft,
                        minWidth: ErrySize.seitenleiste,
                        maxWidth: ErrySize.seitenleiste,
                        child: _Seitenleiste(),
                      ),
                    ),
                  ),
                  if (_seitenleiste) const ErryHairline(vertical: true),
                  Expanded(
                    child: Column(
                      children: [
                        _Topbar(
                          onSeitenleiste: () =>
                              setState(() => _seitenleiste = !_seitenleiste),
                        ),
                        const ErryHairline(),
                        Expanded(
                          child: GestureDetector(
                            onPanUpdate: (d) => setState(() => _pan += d.delta),
                            child: _Board(pan: _pan),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              if (_dialog)
                _Dialog(onClose: () => setState(() => _dialog = false)),
            ],
          ),
        ),
        const SizedBox(height: ErrySpace.x3),
        Row(
          children: [
            _Knopf(
              label: 'Dialog zeigen',
              onTap: () => setState(() => _dialog = true),
            ),
            const SizedBox(width: ErrySpace.x1),
            _Knopf(
              label: _seitenleiste
                  ? 'Seitenleiste einklappen'
                  : 'Seitenleiste zeigen',
              onTap: () => setState(() => _seitenleiste = !_seitenleiste),
            ),
            const SizedBox(width: ErrySpace.x1),
            _Knopf(
              label: 'Board zurücksetzen',
              onTap: () => setState(() => _pan = const Offset(24, 24)),
            ),
          ],
        ),
      ],
    );
  }
}

class _Seitenleiste extends StatelessWidget {
  const _Seitenleiste();

  @override
  Widget build(BuildContext context) {
    final c = ErryTheme.of(context);
    Widget eintrag(String t, {ProjektFarbe? punkt, bool aktiv = false}) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 1),
        child: ErryActiveCard(
          active: aktiv,
          child: SizedBox(
            height: ErrySize.listenzeile,
            child: Row(
              children: [
                const SizedBox(width: ErrySpace.x2),
                Container(
                  width: ErrySize.projektPunkt,
                  height: ErrySize.projektPunkt,
                  decoration: BoxDecoration(
                    color: punkt?.farbe ?? c.text3,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
                const SizedBox(width: ErrySpace.x2),
                Text(t, style: aktiv ? ErryText.oberflaecheAktiv : null),
              ],
            ),
          ),
        ),
      );
    }

    Widget gruppe(String t) => Padding(
      padding: const EdgeInsets.fromLTRB(
        ErrySpace.x2,
        ErrySpace.x3,
        0,
        ErrySpace.x1,
      ),
      child: Text(t, style: ErryText.beschriftung.copyWith(color: c.text3)),
    );

    return Padding(
      padding: const EdgeInsets.all(ErrySpace.x2),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          eintrag('Heute'),
          eintrag('Eingang'),
          eintrag('Suchen'),
          gruppe('Uni'),
          eintrag('Entwerfen 3', punkt: ProjektFarbe.ton, aktiv: true),
          eintrag('Baukonstruktion', punkt: ProjektFarbe.petrol),
          eintrag('Bachelorarbeit', punkt: ProjektFarbe.pflaume),
          gruppe('Apps'),
          eintrag('Erry', punkt: ProjektFarbe.graphit),
          gruppe('Leben'),
          eintrag('Gym', punkt: ProjektFarbe.salbei),
        ],
      ),
    );
  }
}

class _Topbar extends StatelessWidget {
  const _Topbar({required this.onSeitenleiste});

  final VoidCallback onSeitenleiste;

  @override
  Widget build(BuildContext context) {
    final c = ErryTheme.of(context);
    Widget tab(String t, {bool aktiv = false}) => Padding(
      padding: const EdgeInsets.only(right: ErrySpace.x1),
      child: ErryActiveCard(
        active: aktiv,
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: 10,
            vertical: ErrySpace.x1,
          ),
          child: Text(
            t,
            style: (aktiv ? ErryText.oberflaecheAktiv : ErryText.oberflaeche)
                .copyWith(color: aktiv ? c.text1 : c.text2),
          ),
        ),
      ),
    );
    return Container(
      height: ErrySize.topbar,
      color: c.rahmen,
      padding: const EdgeInsets.symmetric(horizontal: ErrySpace.x2),
      child: Row(
        children: [
          GestureDetector(
            onTap: onSeitenleiste,
            child: Padding(
              padding: const EdgeInsets.all(ErrySpace.x1),
              child: Text('▯', style: TextStyle(color: c.text3, fontSize: 16)),
            ),
          ),
          const SizedBox(width: ErrySpace.x2),
          Text('Entwerfen 3', style: ErryText.oberflaecheAktiv),
          const SizedBox(width: ErrySpace.x3),
          // Tabs werden bei schmalem Fenster abgeschnitten statt zu überlaufen.
          Expanded(
            child: ClipRect(
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                physics: const NeverScrollableScrollPhysics(),
                child: Row(
                  children: [
                    tab('Moodboard', aktiv: true),
                    tab('Grundriss'),
                    tab('+'),
                  ],
                ),
              ),
            ),
          ),
          ErryActiveCard(
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: 10,
                vertical: ErrySpace.x1,
              ),
              child: Row(
                children: [
                  Text('4/9', style: ErryText.oberflaeche),
                  const SizedBox(width: ErrySpace.x2),
                  Text(
                    '· 1 überfällig',
                    style: ErryText.oberflaeche.copyWith(color: c.ueberfaellig),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Board extends StatelessWidget {
  const _Board({required this.pan});

  final Offset pan;

  @override
  Widget build(BuildContext context) {
    final c = ErryTheme.of(context);
    Widget bild(double x, double y, double w, double h, List<Color> farben) =>
        Positioned(
          left: pan.dx + x,
          top: pan.dy + y,
          width: w,
          height: h,
          child: DecoratedBox(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(3),
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: farben,
              ),
            ),
          ),
        );

    return Stack(
      clipBehavior: Clip.hardEdge,
      children: [
        Positioned.fill(
          child: CustomPaint(painter: _Raster(c.flaeche, c.raster, pan)),
        ),
        // Platzhalter-Fotos in Materialtönen (Terrakotta, Eiche, Salbei, Messing).
        bild(0, 0, 220, 150, const [Color(0xFFCB7550), Color(0xFF9A4E33)]),
        bild(232, 0, 120, 210, const [Color(0xFFD3B08A), Color(0xFFBC966E)]),
        bild(364, 0, 190, 130, const [Color(0xFFEDE6DA), Color(0xFF8C6E52)]),
        bild(364, 142, 130, 96, const [Color(0xFFB9C6AB), Color(0xFF93A585)]),
        bild(506, 142, 52, 96, const [Color(0xFFE6C984), Color(0xFF8C6A2F)]),
        Positioned(
          left: pan.dx,
          top: pan.dy + 164,
          width: 220,
          child: Text(
            'Lichtkonzept\nwarm, indirekt, Messing-Akzente',
            style: ErryText.oberflaeche.copyWith(color: c.text1),
          ),
        ),
        // Auswahl mit Halo (STIL.md, 9).
        Positioned(
          left: pan.dx + 229,
          top: pan.dy - 3,
          width: 126,
          height: 216,
          child: IgnorePointer(
            // Halo als Rand außen herum, nicht als Füllung.
            child: DecoratedBox(
              decoration: BoxDecoration(
                border: Border.all(
                  color: c.halo,
                  width: 2,
                  strokeAlign: BorderSide.strokeAlignOutside,
                ),
                borderRadius: BorderRadius.circular(2),
              ),
              child: DecoratedBox(
                decoration: BoxDecoration(
                  border: Border.all(color: c.auswahl, width: 1.25),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
          ),
        ),
        // Aufgaben-Panel aus Glas.
        Positioned(
          right: ErrySpace.x3,
          top: ErrySpace.x2,
          width: ErrySize.aufgabenPanel,
          child: ErryGlass(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(
                ErrySpace.x3,
                10,
                ErrySpace.x3,
                ErrySpace.x2,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Text(
                        'Aufgaben',
                        style: ErryText.beschriftung.copyWith(color: c.text3),
                      ),
                      const Spacer(),
                      Text(
                        '4 von 9',
                        style: ErryText.beschriftung.copyWith(color: c.text3),
                      ),
                    ],
                  ),
                  const SizedBox(height: ErrySpace.x1),
                  _aufgabe(c, 'Grundriss M 1:50', 'Fr'),
                  _aufgabe(c, 'Materialcollage', 'Mo'),
                  _aufgabe(c, 'Lichtplanung', 'gestern', ueberfaellig: true),
                ],
              ),
            ),
          ),
        ),
        // Werkzeugpalette aus Glas.
        Positioned(
          left: 0,
          right: 0,
          bottom: ErrySpace.x4,
          child: Center(
            child: ErryGlass(
              child: Padding(
                padding: const EdgeInsets.all(5),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    for (final (i, t) in const [
                      'Auswahl',
                      'Text',
                      'Notiz',
                      'Form',
                      'Bild',
                      'Stift',
                    ].indexed)
                      ErryActiveCard(
                        active: i == 0,
                        radius: ErryRadius.m,
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 6,
                          ),
                          child: Text(
                            t,
                            style: ErryText.klein.copyWith(
                              color: i == 0 ? c.text1 : c.text2,
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _aufgabe(
    ErryColors c,
    String t,
    String d, {
    bool ueberfaellig = false,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        children: [
          Container(
            width: 13,
            height: 13,
            decoration: BoxDecoration(
              border: Border.all(color: c.text3, width: 1.25),
              borderRadius: BorderRadius.circular(4),
            ),
          ),
          const SizedBox(width: ErrySpace.x2),
          Expanded(
            child: Text(t, maxLines: 1, overflow: TextOverflow.ellipsis),
          ),
          const SizedBox(width: ErrySpace.x2),
          Text(
            d,
            style: ErryText.oberflaeche.copyWith(
              color: ueberfaellig ? c.ueberfaellig : c.text3,
            ),
          ),
        ],
      ),
    );
  }
}

class _Raster extends CustomPainter {
  _Raster(this.flaeche, this.punkt, this.pan);

  final Color flaeche;
  final Color punkt;
  final Offset pan;

  static const double abstand = 22;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawRect(Offset.zero & size, Paint()..color = flaeche);
    final p = Paint()..color = punkt;
    final ox = pan.dx % abstand;
    final oy = pan.dy % abstand;
    for (var x = ox; x < size.width; x += abstand) {
      for (var y = oy; y < size.height; y += abstand) {
        canvas.drawCircle(Offset(x, y), 1, p);
      }
    }
  }

  @override
  bool shouldRepaint(_Raster old) =>
      old.pan != pan || old.flaeche != flaeche || old.punkt != punkt;
}

class _Dialog extends StatelessWidget {
  const _Dialog({required this.onClose});

  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    final c = ErryTheme.of(context);
    final reduce = ErryAccess.reduceTransparency(context);
    return Positioned.fill(
      child: GestureDetector(
        onTap: onClose,
        child: Stack(
          children: [
            Positioned.fill(
              child: reduce
                  ? ColoredBox(color: c.schleier)
                  : BackdropFilter(
                      filter: ui.ImageFilter.blur(
                        sigmaX: ErryGlassRecipe.blurSigmaSchleier,
                        sigmaY: ErryGlassRecipe.blurSigmaSchleier,
                      ),
                      child: ColoredBox(color: c.schleier),
                    ),
            ),
            Center(
              child: GestureDetector(
                onTap: () {}, // Klicks im Dialog schließen ihn nicht.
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
                            style: ErryText.beschriftung.copyWith(
                              color: c.text3,
                            ),
                          ),
                          const SizedBox(height: ErrySpace.x1),
                          Container(
                            height: 34,
                            alignment: Alignment.centerLeft,
                            padding: const EdgeInsets.symmetric(horizontal: 10),
                            decoration: BoxDecoration(
                              color: c.hover,
                              borderRadius: BorderRadius.circular(ErryRadius.m),
                            ),
                            child: const Text('Entwerfen 4'),
                          ),
                          const SizedBox(height: ErrySpace.x6),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.end,
                            children: [
                              _Knopf(label: 'Abbrechen', onTap: onClose),
                              const SizedBox(width: ErrySpace.x2),
                              _Knopf(
                                label: 'Anlegen',
                                active: true,
                                onTap: onClose,
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Abschnitt extends StatelessWidget {
  const _Abschnitt({required this.titel, required this.child});

  final String titel;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: ErrySpace.x8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(titel, style: ErryText.seitentitel),
          const SizedBox(height: ErrySpace.x3),
          child,
        ],
      ),
    );
  }
}

class _Farben extends StatelessWidget {
  const _Farben();

  @override
  Widget build(BuildContext context) {
    final c = ErryTheme.of(context);
    final farben = <String, Color>{
      'rahmen': c.rahmen,
      'flaeche': c.flaeche,
      'karte': c.karte,
      'text-1': c.text1,
      'text-2': c.text2,
      'text-3': c.text3,
      'linie': c.linie,
      'hover': c.hover,
      'auswahl': c.auswahl,
      'ueberfaellig': c.ueberfaellig,
    };
    return Wrap(
      spacing: ErrySpace.x3,
      runSpacing: ErrySpace.x3,
      children: [
        for (final e in farben.entries)
          SizedBox(
            width: 110,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  height: 48,
                  decoration: BoxDecoration(
                    color: e.value,
                    borderRadius: BorderRadius.circular(ErryRadius.s),
                    border: Border.all(
                      color: c.linie,
                      width: hairline(context),
                    ),
                  ),
                ),
                const SizedBox(height: ErrySpace.x1),
                Text(e.key, style: ErryText.klein.copyWith(color: c.text2)),
              ],
            ),
          ),
      ],
    );
  }
}

class _Punkte extends StatelessWidget {
  const _Punkte();

  @override
  Widget build(BuildContext context) {
    final c = ErryTheme.of(context);
    return Wrap(
      spacing: ErrySpace.x4,
      runSpacing: ErrySpace.x2,
      children: [
        for (final p in ProjektFarbe.values)
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: ErrySize.projektPunkt,
                height: ErrySize.projektPunkt,
                decoration: BoxDecoration(
                  color: p.farbe,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              const SizedBox(width: ErrySpace.x2),
              Text(
                p.name,
                style: ErryText.oberflaeche.copyWith(color: c.text2),
              ),
            ],
          ),
      ],
    );
  }
}

class _Schrift extends StatelessWidget {
  const _Schrift();

  @override
  Widget build(BuildContext context) {
    final c = ErryTheme.of(context);
    final stufen = <String, TextStyle>{
      'Projekttitel 30': ErryText.projekttitel,
      'Seitentitel 22': ErryText.seitentitel,
      'Zwischenüberschrift 17': ErryText.zwischenueberschrift,
      'Fließtext 15': ErryText.fliesstext,
      'Oberfläche 13': ErryText.oberflaeche,
      'Klein 12': ErryText.klein,
      'Beschriftung 11': ErryText.beschriftung,
    };
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (final e in stufen.entries)
          Padding(
            padding: const EdgeInsets.only(bottom: ErrySpace.x2),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.baseline,
              textBaseline: TextBaseline.alphabetic,
              children: [
                SizedBox(
                  width: 170,
                  child: Text(
                    e.key,
                    style: ErryText.klein.copyWith(color: c.text3),
                  ),
                ),
                Expanded(
                  child: Text(
                    'Lichtkonzept für die Lobby · 120 m² · Di 10:00 · 4/9',
                    style: e.value.copyWith(color: c.text1),
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}

class _Radien extends StatelessWidget {
  const _Radien();

  @override
  Widget build(BuildContext context) {
    final c = ErryTheme.of(context);
    final radien = <String, double>{
      's · 8': ErryRadius.s,
      'm · 10': ErryRadius.m,
      'l · 14': ErryRadius.l,
      'xl · 20': ErryRadius.xl,
    };
    return Wrap(
      spacing: ErrySpace.x4,
      runSpacing: ErrySpace.x4,
      children: [
        for (final e in radien.entries)
          Column(
            children: [
              ErryActiveCard(
                radius: e.value,
                child: const SizedBox(width: 96, height: 64),
              ),
              const SizedBox(height: ErrySpace.x1),
              Text(e.key, style: ErryText.klein.copyWith(color: c.text2)),
            ],
          ),
      ],
    );
  }
}
