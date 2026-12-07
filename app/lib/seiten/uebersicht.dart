import 'package:erry_core/erry_core.dart';
import 'package:erry_ui/erry_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:lucide_icons_flutter/lucide_icons_300.dart';

import '../aufgaben/aufgaben_liste.dart';
import '../board/board_vorschau.dart';
import '../datum.dart';
import '../kalender/projekt_termine.dart';
import '../dialoge/dialoge.dart';
import '../umgebung.dart';

/// Ab dieser Breite steht die Aufgaben-Spalte neben den Seiten, sonst
/// darunter.
const _spalteAb = 720.0;

/// Seiten-Karten in der Übersicht: Breite am Mac, Seitenverhältnis überall.
const _kartenBreite = ErrySize.karte;
const _kartenSeiten = ErrySize.karteVorschau / ErrySize.karte;

/// Leichte Projekt-Übersicht (KONZEPT.md, 4): Seiten groß, daneben eine
/// schmale Spalte mit Aufgaben (Termine folgen in Schritt 7).
class UebersichtSeite extends StatelessWidget {
  const UebersichtSeite({required this.projektId, super.key});

  final String projektId;

  @override
  Widget build(BuildContext context) {
    final daten = Umgebung.daten(context);
    final nav = Umgebung.nav(context);
    final c = ErryTheme.of(context);
    return StreamBuilder<List<Projekt>>(
      stream: daten.projekte(),
      builder: (context, sp) {
        final p = sp.data?.where((x) => x.id == projektId).firstOrNull;
        if (p == null) return const SizedBox();
        return StreamBuilder<List<Seite>>(
          stream: daten.seiten(p.id),
          builder: (context, ss) {
            final seiten = ss.data ?? const <Seite>[];
            final kopf = Row(
              children: [
                ErryProjektPunkt(
                  ProjektFarbe.values[p.farbe % ProjektFarbe.values.length],
                ),
                const SizedBox(width: ErrySpace.x3),
                Expanded(
                  child: Text(
                    p.name,
                    style: ErryText.projekttitel.copyWith(color: c.text1),
                  ),
                ),
                _Abgabe(projekt: p),
              ],
            );
            // Auf dem iPhone zwei Karten nebeneinander über die volle
            // Breite, sonst feste Kartengröße.
            final seitenRaster = LayoutBuilder(
              builder: (context, g) {
                final breite = ErryAccess.touch(context)
                    ? (g.maxWidth - ErrySpace.x4) / 2
                    : _kartenBreite;
                return ErrySortierbar<Seite>(
                  eintraege: seiten,
                  schluessel: (s) => s.id,
                  radius: ErryRadius.m,
                  anordnen: (context, kinder) => Wrap(
                    spacing: ErrySpace.x4,
                    runSpacing: ErrySpace.x4,
                    children: [
                      ...kinder,
                      _NeueSeite(projektId: p.id, breite: breite),
                    ],
                  ),
                  bauen: (context, s) => _SeitenKarte(
                    seite: s,
                    breite: breite,
                    onTap: () => nav.seiteOeffnen(p.id, s.id),
                  ),
                  onVerschoben: (s, davor, danach) => daten.speichernSeite(
                    s.kopie(
                      reihenfolge: zwischenSicher(
                        davor?.reihenfolge,
                        danach?.reihenfolge,
                      ),
                    ),
                  ),
                );
              },
            );
            final aufgaben = Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                AufgabenListe(projektId: p.id),
                const SizedBox(height: ErrySpace.x6),
                ProjektTermine(projektId: p.id, anzahl: 5),
              ],
            );
            return LayoutBuilder(
              builder: (context, groesse) {
                final nebeneinander = groesse.maxWidth >= _spalteAb;
                return ListView(
                  padding: EdgeInsets.all(
                    ErryAccess.touch(context) ? ErrySpace.x4 : ErrySpace.x8,
                  ),
                  children: [
                    kopf,
                    const SizedBox(height: ErrySpace.x6),
                    if (nebeneinander)
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(child: seitenRaster),
                          const SizedBox(width: ErrySpace.x8),
                          SizedBox(
                            width: ErrySize.aufgabenPanel,
                            child: aufgaben,
                          ),
                        ],
                      )
                    else ...[
                      seitenRaster,
                      const SizedBox(height: ErrySpace.x8),
                      aufgaben,
                    ],
                  ],
                );
              },
            );
          },
        );
      },
    );
  }
}

class _SeitenKarte extends StatefulWidget {
  const _SeitenKarte({
    required this.seite,
    required this.breite,
    required this.onTap,
  });

  final Seite seite;
  final double breite;
  final VoidCallback onTap;

  @override
  State<_SeitenKarte> createState() => _SeitenKarteState();
}

class _SeitenKarteState extends State<_SeitenKarte> {
  bool _hover = false;

  void _menue(Offset pos) {
    final s = widget.seite;
    erryMenueZeigen(context, pos, [
      MenueEintrag(
        'Umbenennen',
        () => seiteUmbenennen(context, s),
        icon: LucideIcons300.pencil,
      ),
      MenueEintrag(
        'In den Papierkorb',
        () => Umgebung.daten(context).seiteInPapierkorb(s.id),
        icon: LucideIcons300.trash2,
        gefahr: true,
      ),
    ]);
  }

  @override
  Widget build(BuildContext context) {
    final c = ErryTheme.of(context);
    final s = widget.seite;
    final board = s.art == SeitenArt.board;
    final symbol = Center(
      child: Icon(
        board ? LucideIcons300.layoutDashboard : LucideIcons300.fileText,
        size: 28,
        color: c.text3,
      ),
    );
    return MouseRegion(
      onEnter: (_) => setState(() => _hover = true),
      onExit: (_) => setState(() => _hover = false),
      child: GestureDetector(
        onTap: widget.onTap,
        onSecondaryTapDown: (d) => _menue(d.globalPosition),
        onLongPressStart: (d) => _menue(d.globalPosition),
        child: KeyedSubtree(
          key: ValueKey('seite:${s.titel}'),
          child: SizedBox(
            width: widget.breite,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                AnimatedContainer(
                  duration: ErryMotion.hover,
                  width: double.infinity,
                  height: widget.breite * _kartenSeiten,
                  decoration: BoxDecoration(
                    color: c.rahmen,
                    borderRadius: BorderRadius.circular(ErryRadius.m),
                    border: Border.all(
                      color: _hover ? c.text3 : c.linie,
                      width: _hover ? 1 : hairline(context),
                    ),
                  ),
                  // Board: kleines Abbild; sonst (und leer) das Symbol.
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(ErryRadius.m),
                    child: board
                        ? BoardVorschau(
                            daten: Umgebung.daten(context),
                            seiteId: s.id,
                            leer: symbol,
                          )
                        : symbol,
                  ),
                ),
                const SizedBox(height: ErrySpace.x2),
                Row(
                  children: [
                    Icon(
                      board
                          ? LucideIcons300.layoutDashboard
                          : LucideIcons300.fileText,
                      size: 16,
                      color: c.text2,
                    ),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        s.titel,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: ErryText.oberflaecheAktiv.copyWith(
                          color: c.text1,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _NeueSeite extends StatelessWidget {
  const _NeueSeite({required this.projektId, required this.breite});

  final String projektId;
  final double breite;

  @override
  Widget build(BuildContext context) {
    final daten = Umgebung.daten(context);
    final nav = Umgebung.nav(context);
    final c = ErryTheme.of(context);
    Future<void> neu(SeitenArt art) async {
      final anzahl = (await daten.seiten(projektId).first).length;
      final s = await daten.neueSeite(
        projektId,
        art,
        art == SeitenArt.board ? 'Board ${anzahl + 1}' : 'Text ${anzahl + 1}',
      );
      nav.seiteOeffnen(projektId, s.id);
    }

    return SizedBox(
      width: breite,
      height: breite * _kartenSeiten,
      child: DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(ErryRadius.m),
          border: Border.all(color: c.linie),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            ErryKnopf(
              icon: LucideIcons300.layoutDashboard,
              label: 'Neues Board',
              hinweis: 'Neues Board',
              onTap: () => neu(SeitenArt.board),
            ),
            const SizedBox(height: ErrySpace.x1),
            ErryKnopf(
              icon: LucideIcons300.fileText,
              label: 'Neuer Text',
              hinweis: 'Neuer Text',
              onTap: () => neu(SeitenArt.text),
            ),
          ],
        ),
      ),
    );
  }
}

/// „Abgabe 18. Jan“ oben rechts; Klick öffnet den Kalender.
class _Abgabe extends StatelessWidget {
  const _Abgabe({required this.projekt});

  final Projekt projekt;

  @override
  Widget build(BuildContext context) {
    final daten = Umgebung.daten(context);
    final c = ErryTheme.of(context);
    final z = projekt.zieldatum;
    final vorbei = z != null && tag(z).isBefore(tag(DateTime.now()));
    return ErryKnopf(
      icon: z == null ? LucideIcons300.flag : null,
      label: z == null ? 'Abgabe' : 'Abgabe ${datumKurz(z)}',
      farbe: z == null ? c.text3 : (vorbei ? c.ueberfaellig : c.text2),
      hinweis: 'Abgabe',
      onTap: () async {
        final w = await datumWaehlen(context, titel: 'Abgabe', aktuell: z);
        switch (w) {
          case DatumGesetzt(:final datum):
            await daten.speichernProjekt(projekt.kopie(zieldatum: datum));
          case DatumEntfernt():
            await daten.speichernProjekt(
              projekt.kopie(zieldatumEntfernen: true),
            );
          case null:
        }
      },
    );
  }
}
