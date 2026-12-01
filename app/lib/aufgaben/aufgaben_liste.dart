import 'package:erry_core/erry_core.dart';
import 'package:erry_ui/erry_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:lucide_icons_flutter/lucide_icons_300.dart';

import '../datum.dart';
import '../umgebung.dart';

/// Einrückung pro Ebene von Unteraufgaben.
const _einzug = 20.0;

/// Aufgaben eines Projekts als Baum (KONZEPT.md, 8): abhaken, direkt
/// umbenennen, Unteraufgaben, „fällig am“ und „geplant für“.
/// Steht in der Übersicht und im Aufgaben-Panel der Topbar.
class AufgabenListe extends StatefulWidget {
  const AufgabenListe({required this.projektId, super.key});

  final String projektId;

  @override
  State<AufgabenListe> createState() => _AufgabenListeState();
}

class _AufgabenListeState extends State<AufgabenListe> {
  /// Aufgabe, deren Titel gerade bearbeitet wird.
  String? _bearbeitet;

  /// Wo gerade eine neue Aufgabe eingetippt wird: `''` = im Projekt,
  /// sonst die Id der übergeordneten Aufgabe. `null` = nirgends.
  String? _neuUnter;

  /// Eingeklappte Aufgaben (nur für diese Sitzung).
  final Set<String> _zu = {};

  @override
  Widget build(BuildContext context) {
    final daten = Umgebung.daten(context);
    final c = ErryTheme.of(context);
    return StreamBuilder<List<Aufgabe>>(
      stream: daten.aufgaben(widget.projektId),
      builder: (context, s) {
        final baum = AufgabenBaum(s.data ?? const []);
        final f = baum.projekt;
        final jetzt = DateTime.now();
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: ErrySpace.x2),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      'Aufgaben',
                      style: ErryText.oberflaecheAktiv.copyWith(color: c.text1),
                    ),
                  ),
                  if (f.gesamt > 0)
                    Text(
                      '$f',
                      key: const ValueKey('fortschritt'),
                      style: ErryText.ziffern(ErryText.oberflaeche)
                          .copyWith(color: c.text2),
                    ),
                ],
              ),
            ),
            if (f.gesamt > 0)
              Padding(
                padding: const EdgeInsets.fromLTRB(
                  ErrySpace.x2,
                  ErrySpace.x2,
                  ErrySpace.x2,
                  ErrySpace.x2,
                ),
                child: FortschrittsBalken(anteil: f.anteil),
              )
            else
              const SizedBox(height: ErrySpace.x2),
            ..._zeilen(baum, null, 0, jetzt),
            if (_neuUnter == '')
              _NeueAufgabe(
                tiefe: 0,
                onAnlegen: (t) => daten.neueAufgabe(widget.projektId, t),
                onFertig: () => setState(() => _neuUnter = null),
              )
            else
              Align(
                alignment: Alignment.centerLeft,
                child: ErryKnopf(
                  icon: LucideIcons300.plus,
                  label: 'Aufgabe',
                  hinweis: '+ Aufgabe',
                  onTap: () => setState(() => _neuUnter = ''),
                ),
              ),
          ],
        );
      },
    );
  }

  List<Widget> _zeilen(
    AufgabenBaum baum,
    String? elternId,
    int tiefe,
    DateTime jetzt,
  ) {
    final daten = Umgebung.daten(context);
    final aus = <Widget>[];
    for (final a in baum.kinder(elternId)) {
      final kinder = baum.kinder(a.id);
      final zu = _zu.contains(a.id);
      aus.add(
        _Zeile(
          key: ValueKey('aufgabe:${a.id}'),
          aufgabe: a,
          tiefe: tiefe,
          jetzt: jetzt,
          fortschritt: kinder.isEmpty ? null : baum.aufgabe(a.id),
          zu: kinder.isEmpty ? null : zu,
          bearbeiten: _bearbeitet == a.id,
          onKlappen: () =>
              setState(() => zu ? _zu.remove(a.id) : _zu.add(a.id)),
          onBearbeiten: (an) => setState(() => _bearbeitet = an ? a.id : null),
          onUnteraufgabe: () => setState(() {
            _zu.remove(a.id);
            _neuUnter = a.id;
          }),
        ),
      );
      if (!zu) aus.addAll(_zeilen(baum, a.id, tiefe + 1, jetzt));
      if (_neuUnter == a.id) {
        aus.add(
          _NeueAufgabe(
            tiefe: tiefe + 1,
            onAnlegen: (t) =>
                daten.neueAufgabe(widget.projektId, t, elternId: a.id),
            onFertig: () => setState(() => _neuUnter = null),
          ),
        );
      }
    }
    return aus;
  }
}

/// Dünner Fortschrittsbalken (Anteil 0 bis 1).
class FortschrittsBalken extends StatelessWidget {
  const FortschrittsBalken({required this.anteil, super.key});

  final double anteil;

  @override
  Widget build(BuildContext context) {
    final c = ErryTheme.of(context);
    final reduziert = ErryAccess.reduceMotion(context);
    return ClipRRect(
      borderRadius: BorderRadius.circular(ErrySpace.x1 / 2),
      child: SizedBox(
        height: ErrySpace.x1,
        child: ColoredBox(
          color: c.hover,
          child: Align(
            alignment: Alignment.centerLeft,
            child: TweenAnimationBuilder<double>(
              tween: Tween(end: anteil.clamp(0, 1)),
              duration: reduziert ? ErryMotion.reduziert : ErryMotion.panelAuf,
              curve: ErryMotion.ausklingend,
              builder: (context, t, _) => FractionallySizedBox(
                widthFactor: t,
                heightFactor: 1,
                child: ColoredBox(color: c.text2),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _Zeile extends StatefulWidget {
  const _Zeile({
    required this.aufgabe,
    required this.tiefe,
    required this.jetzt,
    required this.fortschritt,
    required this.zu,
    required this.bearbeiten,
    required this.onKlappen,
    required this.onBearbeiten,
    required this.onUnteraufgabe,
    super.key,
  });

  final Aufgabe aufgabe;
  final int tiefe;
  final DateTime jetzt;

  /// Nur bei Aufgaben mit Unteraufgaben.
  final Fortschritt? fortschritt;

  /// `null` = keine Unteraufgaben, sonst eingeklappt ja/nein.
  final bool? zu;
  final bool bearbeiten;
  final VoidCallback onKlappen;
  final ValueChanged<bool> onBearbeiten;
  final VoidCallback onUnteraufgabe;

  @override
  State<_Zeile> createState() => _ZeileState();
}

class _ZeileState extends State<_Zeile> {
  bool _hover = false;

  Aufgabe get a => widget.aufgabe;

  void _menue(Offset pos) {
    final daten = Umgebung.daten(context);
    erryMenueZeigen(context, pos, [
      MenueEintrag(
        a.faelligAm == null ? 'Fällig am …' : 'Fällig am ändern …',
        _faellig,
        icon: LucideIcons300.flag,
      ),
      MenueEintrag(
        a.geplantFuer == null ? 'Planen für …' : 'Planung ändern …',
        _geplant,
        icon: LucideIcons300.calendarClock,
      ),
      MenueEintrag(
        'Unteraufgabe',
        widget.onUnteraufgabe,
        icon: LucideIcons300.listPlus,
      ),
      MenueEintrag(
        'Umbenennen',
        () => widget.onBearbeiten(true),
        icon: LucideIcons300.pencil,
      ),
      MenueEintrag(
        'In den Papierkorb',
        () => daten.aufgabeInPapierkorb(a.id),
        icon: LucideIcons300.trash2,
        gefahr: true,
      ),
    ]);
  }

  Future<void> _faellig() async {
    final daten = Umgebung.daten(context);
    final w = await datumWaehlen(
      context,
      titel: 'Fällig am',
      aktuell: a.faelligAm,
    );
    switch (w) {
      case DatumGesetzt(:final datum):
        await daten.speichernAufgabe(a.kopie(faelligAm: datum));
      case DatumEntfernt():
        await daten.speichernAufgabe(a.kopie(faelligEntfernen: true));
      case null:
    }
  }

  Future<void> _geplant() async {
    final daten = Umgebung.daten(context);
    final w = await datumWaehlen(
      context,
      titel: 'Geplant für',
      aktuell: a.geplantFuer,
    );
    switch (w) {
      case DatumGesetzt(:final datum):
        await daten.speichernAufgabe(a.kopie(geplantFuer: datum));
      case DatumEntfernt():
        await daten.speichernAufgabe(a.kopie(geplantEntfernen: true));
      case null:
    }
  }

  void _abhaken() {
    final daten = Umgebung.daten(context);
    daten.speichernAufgabe(
      a.erledigt
          ? a.kopie(erledigtEntfernen: true)
          : a.kopie(erledigtAm: DateTime.now()),
    );
  }

  @override
  Widget build(BuildContext context) {
    final c = ErryTheme.of(context);
    final ueberfaellig = a.ueberfaellig(widget.jetzt);
    final textFarbe = a.erledigt ? c.text3 : c.text1;
    return MouseRegion(
      onEnter: (_) => setState(() => _hover = true),
      onExit: (_) => setState(() => _hover = false),
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onSecondaryTapDown: (d) => _menue(d.globalPosition),
        child: AnimatedContainer(
          duration: ErryMotion.hover,
          height: ErrySize.listenzeile,
          decoration: BoxDecoration(
            color: _hover && !widget.bearbeiten ? c.hover : null,
            borderRadius: BorderRadius.circular(ErryRadius.s),
          ),
          child: Row(
            children: [
              SizedBox(width: widget.tiefe * _einzug),
              SizedBox(
                width: 16,
                child: widget.zu == null
                    ? null
                    : GestureDetector(
                        onTap: widget.onKlappen,
                        child: Icon(
                          widget.zu!
                              ? LucideIcons300.chevronRight
                              : LucideIcons300.chevronDown,
                          size: 12,
                          color: c.text3,
                        ),
                      ),
              ),
              _Haken(
                key: ValueKey('haken:${a.titel}'),
                erledigt: a.erledigt,
                onTap: _abhaken,
              ),
              const SizedBox(width: ErrySpace.x2),
              Expanded(
                child: widget.bearbeiten
                    ? _TitelFeld(
                        alt: a.titel,
                        onFertig: (t) {
                          widget.onBearbeiten(false);
                          if (t != null && t.isNotEmpty && t != a.titel) {
                            Umgebung.daten(context)
                                .speichernAufgabe(a.kopie(titel: t));
                          }
                        },
                      )
                    : GestureDetector(
                        onTap: () => widget.onBearbeiten(true),
                        child: KeyedSubtree(
                          key: ValueKey('aufgabe:${a.titel}'),
                          child: Text(
                            a.titel,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: ErryText.oberflaeche.copyWith(
                              color: textFarbe,
                              decoration: a.erledigt
                                  ? TextDecoration.lineThrough
                                  : null,
                              decorationColor: c.text3,
                            ),
                          ),
                        ),
                      ),
              ),
              if (widget.fortschritt case final f?)
                Padding(
                  padding: const EdgeInsets.only(left: ErrySpace.x2),
                  child: Text(
                    '$f',
                    style: ErryText.ziffern(ErryText.klein)
                        .copyWith(color: c.text3),
                  ),
                ),
              if (!a.erledigt && a.faelligAm != null)
                _DatumMarke(
                  text: datumKurz(a.faelligAm!, widget.jetzt),
                  farbe: ueberfaellig ? c.ueberfaellig : c.text2,
                  onTap: _faellig,
                )
              else if (!a.erledigt && a.geplantFuer != null)
                _DatumMarke(
                  text: datumKurz(a.geplantFuer!, widget.jetzt),
                  icon: LucideIcons300.calendarClock,
                  farbe: c.text3,
                  onTap: _geplant,
                ),
              SizedBox(
                width: 24,
                child: _hover && !widget.bearbeiten
                    ? Builder(
                        builder: (ctx) => ErryKnopf(
                          icon: LucideIcons300.ellipsis,
                          hoehe: 22,
                          breite: 22,
                          hinweis: 'mehr:${a.titel}',
                          onTap: () {
                            final box = ctx.findRenderObject()! as RenderBox;
                            _menue(
                              box.localToGlobal(Offset(0, box.size.height)),
                            );
                          },
                        ),
                      )
                    : null,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Kleines Datum rechts in einer Aufgabenzeile.
class _DatumMarke extends StatelessWidget {
  const _DatumMarke({
    required this.text,
    required this.farbe,
    required this.onTap,
    this.icon,
  });

  final String text;
  final Color farbe;
  final VoidCallback onTap;
  final IconData? icon;

  @override
  Widget build(BuildContext context) => GestureDetector(
    onTap: onTap,
    child: Padding(
      padding: const EdgeInsets.only(left: ErrySpace.x2),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 12, color: farbe),
            const SizedBox(width: 3),
          ],
          Text(text, style: ErryText.klein.copyWith(color: farbe)),
        ],
      ),
    ),
  );
}

/// Runder Haken zum Abhaken.
class _Haken extends StatefulWidget {
  const _Haken({required this.erledigt, required this.onTap, super.key});

  final bool erledigt;
  final VoidCallback onTap;

  @override
  State<_Haken> createState() => _HakenState();
}

class _HakenState extends State<_Haken> {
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
          height: ErrySize.listenzeile,
          child: Center(
            child: AnimatedContainer(
              duration: ErryMotion.hover,
              width: 15,
              height: 15,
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

/// Titel direkt in der Zeile bearbeiten. Enter oder Klick daneben sichert,
/// Escape verwirft.
class _TitelFeld extends StatefulWidget {
  const _TitelFeld({required this.alt, required this.onFertig});

  final String alt;

  /// `null` = verworfen.
  final void Function(String?) onFertig;

  @override
  State<_TitelFeld> createState() => _TitelFeldState();
}

class _TitelFeldState extends State<_TitelFeld> {
  late final _c = TextEditingController(text: widget.alt);
  final _fokus = FocusNode();
  bool _fertig = false;

  @override
  void initState() {
    super.initState();
    _fokus.addListener(() {
      if (!_fokus.hasFocus) _beenden(_c.text.trim());
    });
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _fokus.requestFocus();
      _c.selection = TextSelection(baseOffset: 0, extentOffset: _c.text.length);
    });
  }

  void _beenden(String? wert) {
    if (_fertig) return;
    _fertig = true;
    widget.onFertig(wert);
  }

  @override
  void dispose() {
    _c.dispose();
    _fokus.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Focus(
    onKeyEvent: (_, e) {
      if (e is KeyDownEvent && e.logicalKey == LogicalKeyboardKey.escape) {
        _beenden(null);
        return KeyEventResult.handled;
      }
      return KeyEventResult.ignored;
    },
    child: ErryEingabe(
      key: const ValueKey('feld:Titel'),
      controller: _c,
      fokus: _fokus,
      schlicht: true,
      onSubmitted: (t) => _beenden(t.trim()),
    ),
  );
}

/// Eingabezeile für neue Aufgaben. Enter legt an und bleibt offen für die
/// nächste, Escape oder ein leeres Enter schließt.
class _NeueAufgabe extends StatefulWidget {
  const _NeueAufgabe({
    required this.tiefe,
    required this.onAnlegen,
    required this.onFertig,
  });

  final int tiefe;
  final Future<void> Function(String) onAnlegen;
  final VoidCallback onFertig;

  @override
  State<_NeueAufgabe> createState() => _NeueAufgabeState();
}

class _NeueAufgabeState extends State<_NeueAufgabe> {
  final _c = TextEditingController();
  final _fokus = FocusNode();

  @override
  void initState() {
    super.initState();
    _fokus.addListener(() {
      if (!_fokus.hasFocus && _c.text.trim().isEmpty) widget.onFertig();
    });
    WidgetsBinding.instance.addPostFrameCallback((_) => _fokus.requestFocus());
  }

  @override
  void dispose() {
    _c.dispose();
    _fokus.dispose();
    super.dispose();
  }

  Future<void> _anlegen(String t) async {
    final titel = t.trim();
    if (titel.isEmpty) {
      widget.onFertig();
      return;
    }
    _c.clear();
    _fokus.requestFocus();
    await widget.onAnlegen(titel);
  }

  @override
  Widget build(BuildContext context) {
    final c = ErryTheme.of(context);
    return SizedBox(
      height: ErrySize.listenzeile,
      child: Row(
        children: [
          SizedBox(width: widget.tiefe * _einzug + 16),
          SizedBox(
            width: 22,
            child: Center(
              child: Container(
                width: 15,
                height: 15,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(color: c.linie),
                ),
              ),
            ),
          ),
          const SizedBox(width: ErrySpace.x2),
          Expanded(
            child: Focus(
              onKeyEvent: (_, e) {
                if (e is KeyDownEvent &&
                    e.logicalKey == LogicalKeyboardKey.escape) {
                  widget.onFertig();
                  return KeyEventResult.handled;
                }
                return KeyEventResult.ignored;
              },
              child: ErryEingabe(
                key: const ValueKey('feld:Aufgabe'),
                controller: _c,
                fokus: _fokus,
                schlicht: true,
                platzhalter: 'Neue Aufgabe',
                onSubmitted: _anlegen,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
