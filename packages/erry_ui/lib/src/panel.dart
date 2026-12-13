import 'package:cupertino_ui/cupertino_ui.dart' show CupertinoTextField;
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:lucide_icons_flutter/lucide_icons_300.dart';

import 'bausteine.dart';
import 'colors.dart';
import 'materials.dart';
import 'theme.dart';
import 'tokens.dart';
import 'typography.dart';

/// Bausteine für das Einstellungs-Panel des Boards (STIL.md, 9).

/// Einklappbarer Abschnitt mit Kopf und Haarlinie darunter.
class ErryAbschnitt extends StatelessWidget {
  const ErryAbschnitt({
    required this.titel,
    required this.offen,
    required this.onUmschalten,
    required this.children,
    super.key,
  });

  final String titel;
  final bool offen;
  final VoidCallback onUmschalten;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final c = ErryTheme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Semantics(
          button: true,
          label: 'abschnitt:$titel',
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: onUmschalten,
            child: SizedBox(
              height: ErryPanel.kopf,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: ErrySpace.x4),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        titel,
                        style: ErryText.oberflaecheAktiv.copyWith(
                          color: c.text1,
                        ),
                      ),
                    ),
                    Icon(
                      offen
                          ? LucideIcons300.chevronDown
                          : LucideIcons300.chevronRight,
                      size: ErryPanel.chevron,
                      color: c.text3,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
        if (offen)
          Padding(
            padding: const EdgeInsets.fromLTRB(
              ErrySpace.x4,
              0,
              ErrySpace.x4,
              ErrySpace.x3,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (final (i, k) in children.indexed) ...[
                  if (i > 0) const SizedBox(height: ErryPanel.zeilenAbstand),
                  k,
                ],
              ],
            ),
          ),
        const ErryHairline(),
      ],
    );
  }
}

/// Eine Zeile: Bezeichnung links, Bedienelement rechts.
class ErryPanelZeile extends StatelessWidget {
  const ErryPanelZeile(this.bezeichnung, this.child, {super.key});

  final String bezeichnung;
  final Widget child;

  @override
  Widget build(BuildContext context) => Row(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      SizedBox(
        width: ErryPanel.bezeichnung,
        height: ErryPanel.zeile,
        child: Align(
          alignment: Alignment.centerLeft,
          child: Text(
            bezeichnung,
            style: ErryText.oberflaeche.copyWith(
              color: ErryTheme.of(context).text2,
            ),
          ),
        ),
      ),
      Expanded(child: child),
    ],
  );
}

/// Textfeld im Panel (z. B. Name eines Rahmens). Übernommen wird mit
/// Enter oder beim Verlassen; [wert] null heißt „gemischt“.
class ErryTextFeld extends StatefulWidget {
  const ErryTextFeld({
    required this.wert,
    required this.onFertig,
    this.platzhalter,
    this.hinweis,
    super.key,
  });

  final String? wert;
  final ValueChanged<String> onFertig;
  final String? platzhalter;
  final String? hinweis;

  @override
  State<ErryTextFeld> createState() => _ErryTextFeldState();
}

class _ErryTextFeldState extends State<ErryTextFeld> {
  late final _c = TextEditingController(text: widget.wert ?? '');
  final _fokus = FocusNode();

  @override
  void initState() {
    super.initState();
    _fokus.addListener(() {
      if (!_fokus.hasFocus) _uebernehmen();
    });
  }

  @override
  void didUpdateWidget(ErryTextFeld alt) {
    super.didUpdateWidget(alt);
    if (!_fokus.hasFocus && alt.wert != widget.wert) {
      _c.text = widget.wert ?? '';
    }
  }

  @override
  void dispose() {
    _c.dispose();
    _fokus.dispose();
    super.dispose();
  }

  void _uebernehmen() {
    final t = _c.text.trim();
    if (t != (widget.wert ?? '')) widget.onFertig(t);
  }

  @override
  Widget build(BuildContext context) {
    final c = ErryTheme.of(context);
    return Semantics(
      label: widget.hinweis,
      textField: true,
      child: SizedBox(
        height: ErryPanel.zeile,
        child: CupertinoTextField(
          controller: _c,
          focusNode: _fokus,
          textAlignVertical: TextAlignVertical.center,
          placeholder: widget.wert == null ? 'gemischt' : widget.platzhalter,
          placeholderStyle: ErryText.oberflaeche.copyWith(color: c.text3),
          style: ErryText.oberflaeche.copyWith(color: c.text1),
          cursorColor: c.text1,
          padding: const EdgeInsets.symmetric(horizontal: ErrySpace.x2),
          decoration: BoxDecoration(
            color: c.hover,
            borderRadius: BorderRadius.circular(ErryRadius.s),
          ),
          onSubmitted: (_) => _uebernehmen(),
        ),
      ),
    );
  }
}

/// Zahlenfeld: rechtsbündig, Einheit dahinter, ↑/↓ ändern um [schritt]
/// (mit ⇧ das Zehnfache). Übernommen wird mit Enter oder beim Verlassen.
/// [wert] null heißt „gemischt“.
class ErryZahlFeld extends StatefulWidget {
  const ErryZahlFeld({
    required this.wert,
    required this.onFertig,
    this.einheit = '',
    this.min = -double.infinity,
    this.max = double.infinity,
    this.schritt = 1,
    this.stellen = 0,
    this.hinweis,
    super.key,
  });

  final double? wert;
  final ValueChanged<double> onFertig;
  final String einheit;
  final double min;
  final double max;
  final double schritt;

  /// Nachkommastellen in der Anzeige.
  final int stellen;
  final String? hinweis;

  @override
  State<ErryZahlFeld> createState() => _ErryZahlFeldState();
}

class _ErryZahlFeldState extends State<ErryZahlFeld> {
  final _c = TextEditingController();
  final _fokus = FocusNode();

  String _text(double? w) {
    if (w == null) return '';
    final s = w.toStringAsFixed(widget.stellen);
    return s.replaceAll('.', ',');
  }

  @override
  void initState() {
    super.initState();
    _c.text = _text(widget.wert);
    _fokus.addListener(() {
      if (!_fokus.hasFocus) _uebernehmen();
    });
  }

  @override
  void didUpdateWidget(ErryZahlFeld alt) {
    super.didUpdateWidget(alt);
    if (!_fokus.hasFocus && alt.wert != widget.wert) {
      _c.text = _text(widget.wert);
    }
  }

  @override
  void dispose() {
    _c.dispose();
    _fokus.dispose();
    super.dispose();
  }

  void _uebernehmen() {
    final t = _c.text.trim().replaceAll(',', '.');
    final w = double.tryParse(t);
    if (w == null) {
      _c.text = _text(widget.wert);
      return;
    }
    final neu = w.clamp(widget.min, widget.max).toDouble();
    _c.text = _text(neu);
    if (neu != widget.wert) widget.onFertig(neu);
  }

  KeyEventResult _taste(FocusNode _, KeyEvent k) {
    if (k is! KeyDownEvent && k is! KeyRepeatEvent) {
      return KeyEventResult.ignored;
    }
    final hoch = k.logicalKey == LogicalKeyboardKey.arrowUp;
    final runter = k.logicalKey == LogicalKeyboardKey.arrowDown;
    if (!hoch && !runter) return KeyEventResult.ignored;
    final basis =
        double.tryParse(_c.text.replaceAll(',', '.')) ?? widget.wert ?? 0;
    final f = HardwareKeyboard.instance.isShiftPressed ? 10 : 1;
    final neu = (basis + (hoch ? 1 : -1) * widget.schritt * f)
        .clamp(widget.min, widget.max)
        .toDouble();
    _c.text = _text(neu);
    widget.onFertig(neu);
    return KeyEventResult.handled;
  }

  @override
  Widget build(BuildContext context) {
    final c = ErryTheme.of(context);
    return Semantics(
      label: widget.hinweis,
      textField: true,
      child: Focus(
        onKeyEvent: _taste,
        child: SizedBox(
          height: ErryPanel.zeile,
          child: CupertinoTextField(
            controller: _c,
            focusNode: _fokus,
            textAlign: TextAlign.right,
            // Auch ohne Einheit senkrecht mittig wie die anderen Felder.
            textAlignVertical: TextAlignVertical.center,
            placeholder: widget.wert == null ? 'gemischt' : null,
            placeholderStyle: ErryText.oberflaeche.copyWith(color: c.text3),
            style: ErryText.oberflaeche.copyWith(color: c.text1),
            cursorColor: c.text1,
            padding: const EdgeInsets.symmetric(horizontal: ErrySpace.x2),
            suffix: widget.einheit.isEmpty
                ? null
                : Padding(
                    padding: const EdgeInsets.only(right: ErrySpace.x2),
                    child: Text(
                      widget.einheit,
                      style: ErryText.oberflaeche.copyWith(color: c.text3),
                    ),
                  ),
            decoration: BoxDecoration(
              color: c.hover,
              borderRadius: BorderRadius.circular(ErryRadius.s),
            ),
            keyboardType: const TextInputType.numberWithOptions(
              decimal: true,
              signed: true,
            ),
            onSubmitted: (_) => _uebernehmen(),
          ),
        ),
      ),
    );
  }
}

/// Eine Option einer [ErryWahl].
class ErryOption<T> {
  const ErryOption(this.wert, {this.icon, this.text, required this.hinweis});

  final T wert;
  final IconData? icon;
  final String? text;
  final String hinweis;
}

/// Knopfreihe, aus der eins gewählt ist (Aktiv-Karte). [wert] null:
/// gemischt (nichts aktiv).
class ErryWahl<T> extends StatelessWidget {
  const ErryWahl({
    required this.optionen,
    required this.wert,
    required this.onWahl,
    super.key,
  });

  final List<ErryOption<T>> optionen;
  final T? wert;
  final ValueChanged<T> onWahl;

  @override
  Widget build(BuildContext context) => Container(
    height: ErryPanel.zeile,
    decoration: BoxDecoration(
      color: ErryTheme.of(context).hover,
      borderRadius: BorderRadius.circular(ErryRadius.s),
    ),
    padding: const EdgeInsets.all(2),
    child: Row(
      children: [
        for (final o in optionen)
          Expanded(
            child: ErryKnopf(
              icon: o.icon,
              label: o.text,
              aktiv: o.wert == wert,
              // Volle Breite ohne Innenabstand: Sonst passen kurze Texte
              // wie „A4“ bei fünf Knöpfen nicht mehr hinein.
              breite: double.infinity,
              hoehe: ErryPanel.zeile - 4,
              radius: ErryRadius.s - 2,
              hinweis: o.hinweis,
              onTap: () => onWahl(o.wert),
            ),
          ),
      ],
    ),
  );
}

/// Farbfelder (STIL.md, 9) und ein Hex-Feld für jede andere Farbe.
/// [wert]: „#RRGGBB“, „keine“ oder null (gemischt).
class ErryFarbwahl extends StatefulWidget {
  const ErryFarbwahl({
    required this.wert,
    required this.farben,
    required this.onWahl,
    this.mitKeine = true,
    this.hinweis = 'farbe',
    super.key,
  });

  final String? wert;
  final List<Color> farben;
  final ValueChanged<String> onWahl;
  final bool mitKeine;
  final String hinweis;

  @override
  State<ErryFarbwahl> createState() => _ErryFarbwahlState();
}

class _ErryFarbwahlState extends State<ErryFarbwahl> {
  final _c = TextEditingController();
  final _fokus = FocusNode();

  static String hex(Color f) =>
      '#${(f.toARGB32() & 0xFFFFFF).toRadixString(16).padLeft(6, '0').toUpperCase()}';

  String get _anzeige {
    final w = widget.wert;
    return w != null && w.startsWith('#') ? w.substring(1).toUpperCase() : '';
  }

  @override
  void initState() {
    super.initState();
    _c.text = _anzeige;
    _fokus.addListener(() {
      if (!_fokus.hasFocus) _hexUebernehmen();
    });
  }

  @override
  void didUpdateWidget(ErryFarbwahl alt) {
    super.didUpdateWidget(alt);
    if (!_fokus.hasFocus) _c.text = _anzeige;
  }

  @override
  void dispose() {
    _c.dispose();
    _fokus.dispose();
    super.dispose();
  }

  void _hexUebernehmen() {
    var t = _c.text.trim().replaceAll('#', '').toUpperCase();
    if (t.length == 3) t = t.split('').map((x) => '$x$x').join();
    if (t.length != 6 || int.tryParse(t, radix: 16) == null) {
      _c.text = _anzeige;
      return;
    }
    if ('#$t' != widget.wert?.toUpperCase()) widget.onWahl('#$t');
  }

  @override
  Widget build(BuildContext context) {
    final c = ErryTheme.of(context);
    final felder = <Widget>[
      if (widget.mitKeine)
        _Farbfeld(
          farbe: null,
          gewaehlt: widget.wert == 'keine',
          hinweis: '${widget.hinweis}:keine',
          onTap: () => widget.onWahl('keine'),
        ),
      for (final f in widget.farben)
        _Farbfeld(
          farbe: f,
          gewaehlt: widget.wert?.toUpperCase() == hex(f),
          hinweis: '${widget.hinweis}:${hex(f)}',
          onTap: () => widget.onWahl(hex(f)),
        ),
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Wrap(
          spacing: ErryPanel.farbfeldAbstand,
          runSpacing: ErryPanel.farbfeldAbstand,
          children: felder,
        ),
        const SizedBox(height: ErryPanel.zeilenAbstand),
        SizedBox(
          height: ErryPanel.zeile,
          child: CupertinoTextField(
            controller: _c,
            focusNode: _fokus,
            placeholder: widget.wert == null ? 'gemischt' : 'Hex',
            placeholderStyle: ErryText.oberflaeche.copyWith(color: c.text3),
            style: ErryText.oberflaeche.copyWith(color: c.text1),
            cursorColor: c.text1,
            prefix: Padding(
              padding: const EdgeInsets.only(left: ErrySpace.x2),
              child: Text(
                '#',
                style: ErryText.oberflaeche.copyWith(color: c.text3),
              ),
            ),
            padding: const EdgeInsets.symmetric(horizontal: ErrySpace.x1),
            decoration: BoxDecoration(
              color: c.hover,
              borderRadius: BorderRadius.circular(ErryRadius.s),
            ),
            onSubmitted: (_) => _hexUebernehmen(),
          ),
        ),
      ],
    );
  }
}

class _Farbfeld extends StatelessWidget {
  const _Farbfeld({
    required this.farbe,
    required this.gewaehlt,
    required this.hinweis,
    required this.onTap,
  });

  /// null: „keine“.
  final Color? farbe;
  final bool gewaehlt;
  final String hinweis;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = ErryTheme.of(context);
    const g = ErryPanel.farbfeld;
    return Semantics(
      button: true,
      selected: gewaehlt,
      label: hinweis,
      child: GestureDetector(
        onTap: onTap,
        child: MouseRegion(
          cursor: SystemMouseCursors.click,
          child: SizedBox(
            width: g,
            height: g,
            child: CustomPaint(painter: _FarbfeldMaler(farbe, gewaehlt, c)),
          ),
        ),
      ),
    );
  }
}

class _FarbfeldMaler extends CustomPainter {
  _FarbfeldMaler(this.farbe, this.gewaehlt, this.c);

  final Color? farbe;
  final bool gewaehlt;
  final ErryColors c;

  @override
  void paint(Canvas canvas, Size size) {
    final mitte = size.center(Offset.zero);
    var r = size.width / 2;
    if (gewaehlt) {
      canvas.drawCircle(
        mitte,
        r - ErryPanel.farbRing / 2,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = ErryPanel.farbRing
          ..color = c.auswahl,
      );
      r -= ErryPanel.farbRing + ErryPanel.farbLuft;
    }
    final f = farbe;
    if (f == null) {
      canvas
        ..drawCircle(mitte, r, Paint()..color = c.karte)
        ..drawCircle(
          mitte,
          r,
          Paint()
            ..style = PaintingStyle.stroke
            ..color = c.linie,
        )
        ..drawLine(
          mitte + Offset(-r * 0.7, r * 0.7),
          mitte + Offset(r * 0.7, -r * 0.7),
          Paint()
            ..strokeWidth = 1.25
            ..color = c.text3,
        );
      return;
    }
    canvas
      ..drawCircle(mitte, r, Paint()..color = f)
      // Haarlinie, damit Weiß auf hellem Panel zu sehen ist.
      ..drawCircle(
        mitte,
        r,
        Paint()
          ..style = PaintingStyle.stroke
          ..color = c.linie,
      );
  }

  @override
  bool shouldRepaint(_FarbfeldMaler alt) =>
      alt.farbe != farbe || alt.gewaehlt != gewaehlt || alt.c != c;
}

/// Schriftwahl (STIL.md, 9): eine Zeile je mitgelieferter Schrift, der
/// Name in der Schrift selbst, die Art in `text-3`. Die gewählte steht als
/// Aktiv-Karte. [wert] null: gemischt (keine aktiv).
class ErrySchriftwahl extends StatelessWidget {
  const ErrySchriftwahl({required this.wert, required this.onWahl, super.key});

  final String? wert;
  final ValueChanged<String> onWahl;

  @override
  Widget build(BuildContext context) => Container(
    decoration: BoxDecoration(
      color: ErryTheme.of(context).hover,
      borderRadius: BorderRadius.circular(ErryRadius.s),
    ),
    padding: const EdgeInsets.all(2),
    child: Column(
      children: [
        for (final s in ErrySchriften.alle)
          _SchriftZeile(
            schrift: s,
            aktiv: s.id == wert,
            onTap: () => onWahl(s.id),
          ),
      ],
    ),
  );
}

class _SchriftZeile extends StatefulWidget {
  const _SchriftZeile({
    required this.schrift,
    required this.aktiv,
    required this.onTap,
  });

  final ErrySchrift schrift;
  final bool aktiv;
  final VoidCallback onTap;

  @override
  State<_SchriftZeile> createState() => _SchriftZeileState();
}

class _SchriftZeileState extends State<_SchriftZeile> {
  bool _hover = false;

  @override
  Widget build(BuildContext context) {
    final c = ErryTheme.of(context);
    final s = widget.schrift;
    return Semantics(
      button: true,
      selected: widget.aktiv,
      label: 'schrift:${s.id}',
      excludeSemantics: true,
      child: MouseRegion(
        onEnter: (_) => setState(() => _hover = true),
        onExit: (_) => setState(() => _hover = false),
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: widget.onTap,
          child: AnimatedContainer(
            duration: ErryMotion.hover,
            curve: ErryMotion.ausklingend,
            height: ErryPanel.zeile,
            alignment: Alignment.centerLeft,
            padding: const EdgeInsets.symmetric(horizontal: ErrySpace.x2),
            decoration: BoxDecoration(
              color: widget.aktiv
                  ? c.karte
                  : _hover
                  ? c.hover
                  : const Color(0x00000000),
              borderRadius: BorderRadius.circular(ErryRadius.s - 2),
              border: Border.all(
                width: 0.5,
                color: widget.aktiv
                    ? const Color(0x0F000000)
                    : const Color(0x00000000),
              ),
              boxShadow: widget.aktiv ? ErryShadow.aktivKarte : const [],
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.baseline,
              textBaseline: TextBaseline.alphabetic,
              children: [
                Expanded(
                  child: Text(
                    s.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: ErryText.oberflaeche.copyWith(
                      fontFamily: s.familie,
                      package: 'erry_ui',
                      color: widget.aktiv ? c.text1 : c.text2,
                      fontVariations: [
                        FontVariation(
                          'wght',
                          (widget.aktiv ? 500.0 : 400.0).clamp(
                            s.gewichtMin,
                            s.gewichtMax,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                Text(
                  s.art,
                  style: ErryText.oberflaeche.copyWith(color: c.text3),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
