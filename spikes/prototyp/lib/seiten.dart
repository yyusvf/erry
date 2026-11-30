import 'package:cupertino_ui/cupertino_ui.dart' show CupertinoTextField;
import 'package:erry_ui/erry_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:lucide_icons_flutter/lucide_icons_300.dart';

import 'bausteine.dart';
import 'model.dart';

/// Leichte Projekt-Übersicht (KONZEPT.md, 4): Seiten groß, daneben Aufgaben
/// und Termine.
class Uebersicht extends StatelessWidget {
  const Uebersicht({super.key});

  @override
  Widget build(BuildContext context) {
    final z = Zustand.of(context);
    final p = z.aktiv;
    final c = ErryTheme.of(context);
    return ColoredBox(
      color: c.flaeche,
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(ErrySpace.x8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.baseline,
              textBaseline: TextBaseline.alphabetic,
              children: [
                ProjektPunkt(p.farbe),
                const SizedBox(width: ErrySpace.x3),
                Expanded(child: Text(p.name, style: ErryText.projekttitel)),
                if (p.abgabe != null)
                  Text(
                    'Abgabe ${p.abgabe}',
                    style: ErryText.oberflaeche.copyWith(color: c.text2),
                  ),
              ],
            ),
            const SizedBox(height: ErrySpace.x6),
            LayoutBuilder(
              builder: (context, box) {
                final schmal = box.maxWidth < 760;
                final seiten = Wrap(
                  spacing: ErrySpace.x4,
                  runSpacing: ErrySpace.x4,
                  children: [
                    for (final (i, s) in p.seiten.indexed)
                      _SeitenKarte(seite: s, onTap: () => z.zeigeSeite(i)),
                    _NeueSeiteKarte(onNeu: z.neueSeite),
                  ],
                );
                final spalte = SizedBox(
                  width: schmal ? double.infinity : 240,
                  child: _AufgabenUndTermine(projekt: p),
                );
                return schmal
                    ? Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          seiten,
                          const SizedBox(height: ErrySpace.x6),
                          spalte,
                        ],
                      )
                    : Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(child: seiten),
                          const SizedBox(width: ErrySpace.x8),
                          spalte,
                        ],
                      );
              },
            ),
          ],
        ),
      ),
    );
  }
}

class _SeitenKarte extends StatefulWidget {
  const _SeitenKarte({required this.seite, required this.onTap});

  final Seite seite;
  final VoidCallback onTap;

  @override
  State<_SeitenKarte> createState() => _SeitenKarteState();
}

class _SeitenKarteState extends State<_SeitenKarte> {
  bool _hover = false;

  @override
  Widget build(BuildContext context) {
    final c = ErryTheme.of(context);
    final s = widget.seite;
    return MouseRegion(
      onEnter: (_) => setState(() => _hover = true),
      onExit: (_) => setState(() => _hover = false),
      child: GestureDetector(
        onTap: widget.onTap,
        child: SizedBox(
          width: 220,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              AnimatedContainer(
                duration: ErryMotion.hover,
                height: 140,
                decoration: BoxDecoration(
                  color: c.rahmen,
                  borderRadius: BorderRadius.circular(ErryRadius.m),
                  border: Border.all(
                    color: _hover ? c.text3 : c.linie,
                    width: _hover ? 1 : hairline(context),
                  ),
                ),
                clipBehavior: Clip.antiAlias,
                child: s.art == SeitenArt.board
                    ? _BoardVorschau(seite: s)
                    : Padding(
                        padding: const EdgeInsets.all(ErrySpace.x3),
                        child: Text(
                          s.text.isEmpty ? 'Leer' : s.text,
                          maxLines: 6,
                          overflow: TextOverflow.fade,
                          style: ErryText.klein.copyWith(color: c.text2),
                        ),
                      ),
              ),
              const SizedBox(height: ErrySpace.x2),
              Row(
                children: [
                  Icon(
                    s.art == SeitenArt.board
                        ? LucideIcons300.layoutDashboard
                        : LucideIcons300.fileText,
                    size: 16,
                    color: c.text2,
                  ),
                  const SizedBox(width: 6),
                  Text(s.titel, style: ErryText.oberflaecheAktiv),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Grobe Vorschau: Elemente als Flächen, auf die Kachel eingepasst.
class _BoardVorschau extends StatelessWidget {
  const _BoardVorschau({required this.seite});

  final Seite seite;

  @override
  Widget build(BuildContext context) {
    final c = ErryTheme.of(context);
    if (seite.elemente.isEmpty) {
      return Center(
        child: Text('Leer', style: ErryText.klein.copyWith(color: c.text3)),
      );
    }
    var grenze = seite.elemente.first.rect;
    for (final e in seite.elemente) {
      grenze = grenze.expandToInclude(e.rect);
    }
    return Padding(
      padding: const EdgeInsets.all(ErrySpace.x3),
      child: FittedBox(
        child: SizedBox(
          width: grenze.width,
          height: grenze.height,
          child: Stack(
            children: [
              for (final e in seite.elemente)
                Positioned.fromRect(
                  rect: e.rect.shift(-grenze.topLeft),
                  child: e.bild != null
                      ? RawImage(image: e.bild, fit: BoxFit.fill)
                      : DecoratedBox(
                          decoration: BoxDecoration(
                            color: e.farben == null
                                ? (e.art == ElementArt.notiz
                                      ? const Color(0xFFF7E7C6)
                                      : c.text3.withValues(alpha: 0.25))
                                : null,
                            gradient: e.farben == null
                                ? null
                                : LinearGradient(colors: e.farben!),
                          ),
                        ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _NeueSeiteKarte extends StatelessWidget {
  const _NeueSeiteKarte({required this.onNeu});

  final void Function(SeitenArt) onNeu;

  @override
  Widget build(BuildContext context) {
    final c = ErryTheme.of(context);
    return SizedBox(
      width: 220,
      height: 140,
      child: DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(ErryRadius.m),
          border: Border.all(color: c.linie),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Knopf(
              icon: LucideIcons300.layoutDashboard,
              label: 'Neues Board',
              onTap: () => onNeu(SeitenArt.board),
            ),
            const SizedBox(height: ErrySpace.x1),
            Knopf(
              icon: LucideIcons300.fileText,
              label: 'Neuer Text',
              onTap: () => onNeu(SeitenArt.text),
            ),
          ],
        ),
      ),
    );
  }
}

class _AufgabenUndTermine extends StatelessWidget {
  const _AufgabenUndTermine({required this.projekt});

  final Projekt projekt;

  @override
  Widget build(BuildContext context) {
    final c = ErryTheme.of(context);
    final p = projekt;
    final gesamt = p.aufgaben.length;
    return Column(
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
              '${p.erledigt}/$gesamt',
              style: ErryText.beschriftung.copyWith(color: c.text3),
            ),
          ],
        ),
        const SizedBox(height: 6),
        ClipRRect(
          borderRadius: BorderRadius.circular(2),
          child: SizedBox(
            height: 4,
            child: Stack(
              children: [
                Positioned.fill(child: ColoredBox(color: c.hover)),
                FractionallySizedBox(
                  widthFactor: gesamt == 0 ? 0 : p.erledigt / gesamt,
                  child: ColoredBox(color: c.text2),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: ErrySpace.x2),
        AufgabenListe(projekt: p),
        const SizedBox(height: ErrySpace.x6),
        Text('Termine', style: ErryText.beschriftung.copyWith(color: c.text3)),
        const SizedBox(height: ErrySpace.x2),
        _termin(c, 'Di 10:00', 'Korrektur'),
        _termin(c, 'Do 14:00', 'Werkstatt'),
      ],
    );
  }

  Widget _termin(ErryColors c, String wann, String was) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 3),
    child: Row(
      children: [
        SizedBox(
          width: 64,
          child: Text(
            wann,
            style: ErryText.oberflaeche.copyWith(color: c.text3),
          ),
        ),
        Text(was),
      ],
    ),
  );
}

/// Aufgabenliste, auch im schwebenden Panel verwendet.
class AufgabenListe extends StatelessWidget {
  const AufgabenListe({required this.projekt, super.key});

  final Projekt projekt;

  @override
  Widget build(BuildContext context) {
    final z = Zustand.of(context);
    final c = ErryTheme.of(context);
    if (projekt.aufgaben.isEmpty) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: ErrySpace.x1),
        child: Text(
          'Noch keine Aufgaben',
          style: ErryText.oberflaeche.copyWith(color: c.text3),
        ),
      );
    }
    return Column(
      children: [
        for (final a in projekt.aufgaben)
          GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: () => z.aufgabeUmschalten(a),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 4),
              child: Row(
                children: [
                  AnimatedContainer(
                    duration: ErryMotion.hover,
                    width: 14,
                    height: 14,
                    decoration: BoxDecoration(
                      color: a.erledigt ? c.text2 : null,
                      border: Border.all(
                        color: a.erledigt ? c.text2 : c.text3,
                        width: 1.25,
                      ),
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: a.erledigt
                        ? Icon(LucideIcons300.check, size: 11, color: c.karte)
                        : null,
                  ),
                  const SizedBox(width: ErrySpace.x2),
                  Expanded(
                    child: Text(
                      a.titel,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: ErryText.oberflaeche.copyWith(
                        color: a.erledigt ? c.text3 : c.text1,
                        decoration: a.erledigt
                            ? TextDecoration.lineThrough
                            : null,
                      ),
                    ),
                  ),
                  if (!a.erledigt)
                    Text(
                      a.datum,
                      style: ErryText.oberflaeche.copyWith(
                        color: a.ueberfaellig ? c.ueberfaellig : c.text3,
                      ),
                    ),
                ],
              ),
            ),
          ),
      ],
    );
  }
}

/// Text-Seite: Titel und Fließtext. Dient im Prototyp vor allem dazu,
/// das Tippgefühl zu prüfen (Markieren, Emoji, Diktat, Rechtschreibung).
class TextSeite extends StatefulWidget {
  const TextSeite({required this.seite, super.key});

  final Seite seite;

  @override
  State<TextSeite> createState() => _TextSeiteState();
}

class _TextSeiteState extends State<TextSeite> {
  late final TextEditingController _titel = TextEditingController(
    text: widget.seite.titel,
  );
  late final TextEditingController _text = TextEditingController(
    text: widget.seite.text,
  );

  @override
  void dispose() {
    _titel.dispose();
    _text.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = ErryTheme.of(context);
    return ColoredBox(
      color: c.flaeche,
      child: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(
          vertical: ErrySpace.x8,
          horizontal: ErrySpace.x6,
        ),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 680),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                CupertinoTextField.borderless(
                  controller: _titel,
                  padding: EdgeInsets.zero,
                  style: ErryText.seitentitel.copyWith(color: c.text1),
                  cursorColor: c.text1,
                  onChanged: (v) {
                    widget.seite.titel = v;
                    Zustand.of(context).geaendert();
                  },
                ),
                const SizedBox(height: ErrySpace.x4),
                CupertinoTextField.borderless(
                  controller: _text,
                  padding: EdgeInsets.zero,
                  maxLines: null,
                  minLines: 12,
                  style: ErryText.fliesstext.copyWith(color: c.text1),
                  cursorColor: c.text1,
                  placeholder: 'Schreib los …',
                  placeholderStyle: ErryText.fliesstext.copyWith(
                    color: c.text3,
                  ),
                  onChanged: (v) => widget.seite.text = v,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
