import 'dart:async';

import 'package:erry_core/erry_core.dart';
import 'package:erry_ui/erry_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:lucide_icons_flutter/lucide_icons_300.dart';
import 'package:window_manager/window_manager.dart';

import '../dialoge/dialoge.dart';
import '../dienste.dart';
import '../eingang/eingang_seite.dart';
import '../navigation.dart';
import '../umgebung.dart';
import 'fenster.dart';
import '../aktualisierung.dart';

/// Seitenleiste (KONZEPT.md, 4): Heute, Suchen, Bereiche mit Projekten,
/// Papierkorb und unten der Zustand des Syncs.
class Seitenleiste extends StatelessWidget {
  const Seitenleiste({super.key});

  @override
  Widget build(BuildContext context) {
    final nav = Umgebung.nav(context);
    final daten = Umgebung.daten(context);
    final c = ErryTheme.of(context);
    final ziel = nav.ziel;
    return ColoredBox(
      color: c.rahmen,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Platz für die Ampel-Knöpfe auf dem Mac, zugleich Zieh-Fläche;
          // rechtsbündig Zurück und Vor (so hoch wie die Topbar).
          // DragToMoveArea lässt sich nicht als const bauen (der Compiler
          // lehnt es ab, auch wenn die Analyse es vorschlägt).
          // ignore: prefer_const_constructors
          SizedBox(
            height: ErrySize.topbar,
            // ignore: prefer_const_constructors
            child: Stack(
              children: [
                // ignore: prefer_const_constructors
                Positioned.fill(
                  // ignore: prefer_const_constructors
                  child: DragToMoveArea(child: const SizedBox()),
                ),
                const Align(
                  alignment: Alignment.centerRight,
                  child: Padding(
                    padding: EdgeInsets.only(right: ErrySpace.x2),
                    child: NavPfeile(),
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: StreamBuilder<List<Bereich>>(
              stream: daten.bereiche(),
              builder: (context, sb) => StreamBuilder<List<Projekt>>(
                stream: daten.projekte(),
                builder: (context, sp) {
                  final bereiche = sb.data ?? const <Bereich>[];
                  final projekte = sp.data ?? const <Projekt>[];
                  return ListView(
                    padding: const EdgeInsets.symmetric(
                      horizontal: ErrySpace.x2,
                    ),
                    children: [
                      _Eintrag(
                        icon: LucideIcons300.sun,
                        text: 'Heute',
                        aktiv: ziel is ZielHeute,
                        onTap: nav.heute,
                      ),
                      const _EingangEintrag(),
                      _Eintrag(
                        icon: LucideIcons300.search,
                        text: 'Suchen',
                        zusatz: istMac ? '⌘K' : 'Strg+K',
                        onTap: nav.suche,
                      ),
                      for (final b in bereiche) ...[
                        _BereichKopf(bereich: b),
                        ErrySortierbar<Projekt>(
                          eintraege: projekte
                              .where((x) => x.bereichId == b.id)
                              .toList(),
                          schluessel: (p) => p.id,
                          anordnen: (context, kinder) => Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: kinder,
                          ),
                          bauen: (context, p) => _ProjektEintrag(
                            projekt: p,
                            geschwister: projekte
                                .where((x) => x.bereichId == b.id)
                                .toList(),
                            aktiv:
                                ziel is ZielProjekt && ziel.projektId == p.id,
                          ),
                          onVerschoben: (p, davor, danach) =>
                              daten.speichernProjekt(
                                p.kopie(
                                  reihenfolge: zwischenSicher(
                                    davor?.reihenfolge,
                                    danach?.reihenfolge,
                                  ),
                                ),
                              ),
                        ),
                      ],
                      const SizedBox(height: ErrySpace.x3),
                      _Eintrag(
                        icon: LucideIcons300.plus,
                        text: 'Neues Projekt',
                        gedimmt: true,
                        onTap: () => neuesProjektDialog(context),
                      ),
                    ],
                  );
                },
              ),
            ),
          ),
          const UpdateZeile(),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: ErrySpace.x2),
            child: _Eintrag(
              icon: LucideIcons300.trash2,
              text: 'Papierkorb',
              gedimmt: true,
              aktiv: ziel is ZielPapierkorb,
              onTap: nav.papierkorb,
            ),
          ),
          const SyncZeile(),
        ],
      ),
    );
  }
}

/// „Eingang“ mit der Zahl der Einträge; nimmt Hineingezogenes direkt auf.
class _EingangEintrag extends StatefulWidget {
  const _EingangEintrag();

  @override
  State<_EingangEintrag> createState() => _EingangEintragState();
}

class _EingangEintragState extends State<_EingangEintrag> {
  bool _darueber = false;

  @override
  Widget build(BuildContext context) {
    final nav = Umgebung.nav(context);
    final daten = Umgebung.daten(context);
    return EingangAblage(
      aktiv: (a) => setState(() => _darueber = a),
      child: StreamBuilder<List<EingangEintrag>>(
        stream: daten.eingang(),
        builder: (context, s) {
          final n = s.data?.length ?? 0;
          return _Eintrag(
            icon: LucideIcons300.inbox,
            text: 'Eingang',
            zusatz: n == 0 ? null : '$n',
            aktiv: _darueber || nav.ziel is ZielEingang,
            onTap: nav.eingang,
          );
        },
      ),
    );
  }
}

class _Eintrag extends StatelessWidget {
  const _Eintrag({
    required this.text,
    required this.onTap,
    this.icon,
    this.punkt,
    this.aktiv = false,
    this.gedimmt = false,
    this.zusatz,
    this.onMenue,
    this.einzug = 0,
    this.zu,
    this.onKlappen,
  });

  /// Einzug für Seiten unter ihrem Projekt.
  final double einzug;

  /// Klapp-Pfeil rechts: null = keiner, sonst ob zugeklappt.
  final bool? zu;
  final VoidCallback? onKlappen;

  final String text;
  final VoidCallback onTap;
  final IconData? icon;
  final ProjektFarbe? punkt;
  final bool aktiv;
  final bool gedimmt;
  final String? zusatz;
  final void Function(Offset)? onMenue;

  @override
  Widget build(BuildContext context) {
    final c = ErryTheme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 1),
      child: GestureDetector(
        onTap: onTap,
        onSecondaryTapDown: onMenue == null
            ? null
            : (d) => onMenue!(d.globalPosition),
        child: KeyedSubtree(
          key: ValueKey('eintrag:$text'),
          child: ErryActiveCard(
            active: aktiv,
            child: SizedBox(
              height: ErrySize.zeile(context),
              child: Row(
                children: [
                  SizedBox(width: ErrySpace.x2 + einzug),
                  SizedBox(
                    width: 16,
                    child: Center(
                      child: punkt != null
                          ? ErryProjektPunkt(punkt!)
                          : Icon(icon, size: 16, color: c.text2),
                    ),
                  ),
                  const SizedBox(width: ErrySpace.x2),
                  Expanded(
                    child: Text(
                      text,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style:
                          (aktiv
                                  ? ErryText.oberflaecheAktiv
                                  : ErryText.oberflaeche)
                              .copyWith(color: gedimmt ? c.text2 : c.text1),
                    ),
                  ),
                  if (zusatz != null)
                    Text(
                      zusatz!,
                      style: ErryText.klein.copyWith(color: c.text3),
                    ),
                  if (zu != null)
                    GestureDetector(
                      key: ValueKey('klappen:$text'),
                      behavior: HitTestBehavior.opaque,
                      onTap: onKlappen,
                      child: SizedBox(
                        width: ErrySpace.x6,
                        height: ErrySpace.x6,
                        child: Center(
                          child: AnimatedRotation(
                            turns: zu! ? 0 : 0.25,
                            duration: ErryAccess.reduceMotion(context)
                                ? ErryMotion.reduziert
                                : ErryMotion.hover,
                            child: Icon(
                              LucideIcons300.chevronRight,
                              size: 14,
                              color: c.text3,
                            ),
                          ),
                        ),
                      ),
                    ),
                  const SizedBox(width: ErrySpace.x2),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _BereichKopf extends StatelessWidget {
  const _BereichKopf({required this.bereich});

  final Bereich bereich;

  @override
  Widget build(BuildContext context) {
    final c = ErryTheme.of(context);
    return GestureDetector(
      onSecondaryTapDown: (d) => erryMenueZeigen(context, d.globalPosition, [
        MenueEintrag(
          'Neues Projekt hier',
          () => neuesProjektDialog(context, bereichId: bereich.id),
          icon: LucideIcons300.plus,
        ),
        MenueEintrag(
          'Umbenennen',
          () => bereichUmbenennen(context, bereich),
          icon: LucideIcons300.pencil,
        ),
      ]),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(
          ErrySpace.x2,
          ErrySpace.x4,
          0,
          ErrySpace.x1,
        ),
        child: Text(
          bereich.name,
          style: ErryText.beschriftung.copyWith(color: c.text3),
        ),
      ),
    );
  }
}

class _ProjektEintrag extends StatelessWidget {
  const _ProjektEintrag({
    required this.projekt,
    required this.geschwister,
    required this.aktiv,
  });

  final Projekt projekt;

  /// Alle Projekte im selben Bereich, in ihrer Reihenfolge.
  final List<Projekt> geschwister;
  final bool aktiv;

  /// Verschiebt das Projekt um eine Stelle. Nur das Projekt selbst bekommt
  /// einen neuen Reihenfolge-Schlüssel (sync-freundlich).
  Future<void> _verschieben(BuildContext context, int richtung) async {
    final daten = Umgebung.daten(context);
    final i = geschwister.indexWhere((x) => x.id == projekt.id);
    final (vor, nach) = richtung < 0
        ? (i >= 2 ? geschwister[i - 2] : null, geschwister[i - 1])
        : (
            geschwister[i + 1],
            i + 2 < geschwister.length ? geschwister[i + 2] : null,
          );
    try {
      final r = zwischen(vor?.reihenfolge, nach?.reihenfolge);
      await daten.speichernProjekt(projekt.kopie(reihenfolge: r));
    } on ArgumentError {
      // Gleiche Schlüssel (z. B. nach Sync): ans Ende bzw. an den Anfang.
      final r = richtung < 0
          ? zwischen(null, geschwister.first.reihenfolge)
          : zwischen(geschwister.last.reihenfolge, null);
      await daten.speichernProjekt(projekt.kopie(reihenfolge: r));
    }
  }

  @override
  Widget build(BuildContext context) {
    final nav = Umgebung.nav(context);
    final daten = Umgebung.daten(context);
    final i = geschwister.indexWhere((x) => x.id == projekt.id);
    final zu = !nav.aufgeklappt(projekt.id);
    final ziel = nav.ziel;
    final eintrag = _Eintrag(
      zu: zu,
      onKlappen: () => nav.aufklappen(projekt.id),
      text: projekt.name,
      punkt: ProjektFarbe.values[projekt.farbe % ProjektFarbe.values.length],
      aktiv: aktiv,
      onTap: () => nav.projektOeffnen(projekt.id),
      onMenue: (pos) => erryMenueZeigen(context, pos, [
        MenueEintrag(
          'Umbenennen',
          () => projektUmbenennen(context, projekt),
          icon: LucideIcons300.pencil,
        ),
        MenueEintrag(
          'Farbe ändern',
          () => projektFarbeDialog(context, projekt),
          icon: LucideIcons300.palette,
        ),
        if (i > 0)
          MenueEintrag(
            'Nach oben',
            () => _verschieben(context, -1),
            icon: LucideIcons300.arrowUp,
          ),
        if (i >= 0 && i < geschwister.length - 1)
          MenueEintrag(
            'Nach unten',
            () => _verschieben(context, 1),
            icon: LucideIcons300.arrowDown,
          ),
        MenueEintrag(
          'In den Papierkorb',
          () {
            if (aktiv) nav.heute();
            daten.projektInPapierkorb(projekt.id);
          },
          icon: LucideIcons300.trash2,
          gefahr: true,
        ),
      ]),
    );
    if (zu) return eintrag;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        eintrag,
        StreamBuilder<List<Seite>>(
          stream: daten.seiten(projekt.id),
          builder: (context, s) => ErrySortierbar<Seite>(
            eintraege: s.data ?? const [],
            schluessel: (x) => x.id,
            anordnen: (context, k) => Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              mainAxisSize: MainAxisSize.min,
              children: k,
            ),
            bauen: (context, x) => _Eintrag(
              text: x.titel,
              einzug: ErrySpace.x6,
              icon: x.art == SeitenArt.board
                  ? LucideIcons300.layoutDashboard
                  : LucideIcons300.fileText,
              gedimmt: true,
              aktiv:
                  ziel is ZielProjekt &&
                  ziel.projektId == projekt.id &&
                  ziel.seiteId == x.id,
              onTap: () => nav.seiteOeffnen(projekt.id, x.id),
            ),
            onVerschoben: (x, davor, danach) => daten.speichernSeite(
              x.kopie(
                reihenfolge: zwischenSicher(
                  davor?.reihenfolge,
                  danach?.reihenfolge,
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

/// Update-Knopf über dem Papierkorb, nur wenn es eine neue Version gibt
/// (Windows). Ein Klick lädt und installiert sie, Erry startet neu.
class UpdateZeile extends StatelessWidget {
  const UpdateZeile({super.key});

  @override
  Widget build(BuildContext context) {
    final a = Umgebung.dienste_(context).aktualisierung;
    return ListenableBuilder(
      listenable: a,
      builder: (context, _) {
        final z = a.zustand;
        final angebot = z.angebot;
        if (z.phase == UpdatePhase.keins || angebot == null) {
          return const SizedBox.shrink();
        }
        final text = switch (z.phase) {
          UpdatePhase.laedt when z.anteil >= 1 => 'Update wird installiert …',
          UpdatePhase.laedt => 'Update lädt … ${(z.anteil * 100).round()} %',
          UpdatePhase.fehler => 'Update erneut versuchen',
          _ => 'Update auf ${angebot.version}',
        };
        return Padding(
          padding: const EdgeInsets.symmetric(horizontal: ErrySpace.x2),
          child: _Eintrag(
            icon: LucideIcons300.download,
            text: text,
            aktiv: z.phase != UpdatePhase.fehler,
            onTap: () {
              if (z.phase != UpdatePhase.laedt) {
                unawaited(a.aktualisieren());
              }
            },
          ),
        );
      },
    );
  }
}

/// Zustand des Syncs, unten in der Seitenleiste. Klick: verbinden bzw.
/// sofort abgleichen.
class SyncZeile extends StatelessWidget {
  const SyncZeile({super.key});

  @override
  Widget build(BuildContext context) {
    final dienste = Umgebung.dienste_(context);
    final c = ErryTheme.of(context);
    return ValueListenableBuilder<SyncZustand>(
      valueListenable: dienste.zustand,
      builder: (context, z, _) {
        final (farbe, text) = switch (z.phase) {
          _ when dienste.beispiel => (
            ProjektFarbe.sand.farbe,
            'Beispieldaten – zum Ausblenden klicken',
          ),
          SyncPhase.nichtVerbunden =>
            dienste.zugang == null
                ? (c.text3, 'Ohne Google Drive')
                : (c.text3, 'Mit Google Drive verbinden'),
          SyncPhase.gleichtAb => (c.text2, 'Gleicht ab …'),
          SyncPhase.aktuell =>
            z.wartend > 0
                ? (c.text2, '${z.wartend} Änderungen warten')
                : (
                    ProjektFarbe.salbei.farbe,
                    'Synchronisiert ${_zeit(z.zuletzt)}',
                  ),
          SyncPhase.offline => (
            ProjektFarbe.sand.farbe,
            'Offline, Änderungen warten',
          ),
          SyncPhase.fehler => (c.ueberfaellig, z.meldung ?? 'Fehler'),
        };
        final umschalten = dienste.beispielUmschalten;
        return GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: dienste.beispiel
              ? umschalten
              : () => dienste.angemeldet
                    ? dienste.abgleichen()
                    : dienste.anmelden(),
          onSecondaryTapDown: umschalten == null
              ? null
              : (d) => erryMenueZeigen(context, d.globalPosition, [
                  MenueEintrag(
                    dienste.beispiel
                        ? 'Beispieldaten ausblenden'
                        : 'Beispieldaten zeigen',
                    umschalten,
                    icon: LucideIcons300.flaskConical,
                  ),
                ]),
          child: KeyedSubtree(
            key: const ValueKey('sync-zeile'),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(
                ErrySpace.x4,
                ErrySpace.x2,
                ErrySpace.x3,
                ErrySpace.x3,
              ),
              child: Row(
                children: [
                  Container(
                    width: 7,
                    height: 7,
                    decoration: BoxDecoration(
                      color: farbe,
                      shape: BoxShape.circle,
                    ),
                  ),
                  const SizedBox(width: ErrySpace.x2),
                  Expanded(
                    child: Text(
                      text,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: ErryText.klein.copyWith(color: c.text2),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  static String _zeit(DateTime? d) {
    if (d == null) return '';
    String zwei(int n) => n.toString().padLeft(2, '0');
    return '${zwei(d.hour)}:${zwei(d.minute)}';
  }
}
