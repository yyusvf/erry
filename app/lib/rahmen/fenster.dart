import 'dart:io' show Platform;

import 'package:erry_core/erry_core.dart';
import 'package:erry_ui/erry_ui.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/widgets.dart';
import 'package:lucide_icons_flutter/lucide_icons_300.dart';
import 'package:window_manager/window_manager.dart';

import '../aufgaben/aufgaben_knopf.dart';
import '../eingang/eingang_seite.dart';
import '../kalender/projekt_termine.dart';
import '../navigation.dart';
import '../seiten/heute.dart';
import '../seiten/papierkorb.dart';
import '../seiten/seite.dart';
import '../seiten/uebersicht.dart';
import '../umgebung.dart';
import 'seitenleiste.dart';

bool get istMac => Platform.isMacOS;
bool get istWindows => Platform.isWindows;

/// Das Hauptfenster nach STIL.md, Abschnitt 2.
class Fenster extends StatelessWidget {
  const Fenster({super.key});

  @override
  Widget build(BuildContext context) {
    final nav = Umgebung.nav(context);
    final c = ErryTheme.of(context);
    final reduziert = ErryAccess.reduceMotion(context);
    final ziel = nav.ziel;
    final Widget inhalt = switch (ziel) {
      ZielHeute() || ZielProjekte() => const HeuteSeite(),
      ZielPapierkorb() => const PapierkorbSeite(),
      ZielEingang() => const EingangSeite(),
      ZielProjekt(:final projektId, :final seiteId) when seiteId == null =>
        UebersichtSeite(key: ValueKey(projektId), projektId: projektId),
      ZielProjekt(:final projektId, :final seiteId) => SeiteAnsicht(
        key: ValueKey(seiteId),
        projektId: projektId,
        seiteId: seiteId!,
      ),
    };
    // Seitentasten der Maus: Zurück und Vor.
    return Listener(
      onPointerDown: (e) {
        if (e.buttons == kBackMouseButton) nav.zurueck();
        if (e.buttons == kForwardMouseButton) nav.vor();
      },
      child: ColoredBox(
        color: c.rahmen,
        child: Row(
          children: [
            AnimatedContainer(
              duration: reduziert
                  ? ErryMotion.reduziert
                  : ErryMotion.seitenleiste,
              curve: ErryMotion.seitenleisteKurve,
              width: nav.seitenleiste ? ErrySize.seitenleiste : 0,
              child: const ClipRect(
                child: OverflowBox(
                  alignment: Alignment.topLeft,
                  minWidth: ErrySize.seitenleiste,
                  maxWidth: ErrySize.seitenleiste,
                  child: Seitenleiste(),
                ),
              ),
            ),
            if (nav.seitenleiste) const ErryHairline(vertical: true),
            Expanded(
              child: Column(
                children: [
                  const Topbar(),
                  const ErryHairline(),
                  Expanded(
                    child: Row(
                      children: [
                        // Eingang als Spalte neben einer offenen Seite,
                        // gleitet wie die Seitenleiste auf und zu.
                        if (ziel is ZielProjekt && ziel.seiteId != null)
                          AnimatedContainer(
                            duration: reduziert
                                ? ErryMotion.reduziert
                                : ErryMotion.seitenleiste,
                            curve: ErryMotion.seitenleisteKurve,
                            width: nav.eingangSpalte
                                ? ErrySize.eingangSpalte + 1
                                : 0,
                            child: const ClipRect(
                              child: OverflowBox(
                                alignment: Alignment.topRight,
                                minWidth: ErrySize.eingangSpalte + 1,
                                maxWidth: ErrySize.eingangSpalte + 1,
                                child: Row(
                                  crossAxisAlignment:
                                      CrossAxisAlignment.stretch,
                                  children: [
                                    SizedBox(
                                      width: ErrySize.eingangSpalte,
                                      child: EingangSpalte(),
                                    ),
                                    ErryHairline(vertical: true),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        Expanded(
                          child: ColoredBox(
                            color: c.flaeche,
                            child: AnimatedSwitcher(
                              duration: reduziert
                                  ? ErryMotion.reduziert
                                  : ErryMotion.tabWechsel,
                              layoutBuilder: (aktuell, vorige) => Stack(
                                fit: StackFit.expand,
                                children: [...vorige, ?aktuell],
                              ),
                              child: KeyedSubtree(
                                key: ValueKey(_zielSchluessel(ziel)),
                                child: inhalt,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  static String _zielSchluessel(Ziel z) => switch (z) {
    ZielProjekt(:final projektId, :final seiteId) => '$projektId/$seiteId',
    _ => z.runtimeType.toString(),
  };
}

/// Zurück und Vor (Feedback-Runde 1): oben rechts in der Seitenleiste neben
/// der Ampel, bei eingeklappter Seitenleiste in der Topbar.
class NavPfeile extends StatelessWidget {
  const NavPfeile({super.key});

  @override
  Widget build(BuildContext context) {
    final nav = Umgebung.nav(context);
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        ErryKnopf(
          key: const ValueKey('zurueck'),
          icon: LucideIcons300.chevronLeft,
          hinweis: istMac ? 'Zurück (⌘[)' : 'Zurück (Alt+←)',
          onTap: nav.kannZurueck ? nav.zurueck : null,
        ),
        ErryKnopf(
          key: const ValueKey('vor'),
          icon: LucideIcons300.chevronRight,
          hinweis: istMac ? 'Vor (⌘])' : 'Vor (Alt+→)',
          onTap: nav.kannVor ? nav.vor : null,
        ),
      ],
    );
  }
}

/// Topbar: Seitenleiste, Projektname, Seiten-Tabs, Fensterknöpfe.
class Topbar extends StatelessWidget {
  const Topbar({super.key});

  @override
  Widget build(BuildContext context) {
    final nav = Umgebung.nav(context);
    final daten = Umgebung.daten(context);
    final c = ErryTheme.of(context);
    final ziel = nav.ziel;
    return SizedBox(
      height: ErrySize.topbar,
      child: Stack(
        alignment: Alignment.centerLeft,
        children: [
          // ignore: prefer_const_constructors
          Positioned.fill(child: DragToMoveArea(child: SizedBox.expand())),
          Row(
            children: [
              // Bei eingeklappter Seitenleiste sitzen hier die Ampel-Knöpfe.
              SizedBox(width: istMac && !nav.seitenleiste ? 88 : ErrySpace.x2),
              ErryKnopf(
                icon: LucideIcons300.panelLeft,
                hinweis: 'Seitenleiste',
                onTap: nav.seitenleisteUmschalten,
              ),
              // Bei offener Seitenleiste sitzen die Pfeile dort neben der
              // Ampel.
              if (!nav.seitenleiste) ...[
                const SizedBox(width: ErrySpace.x1),
                const NavPfeile(),
              ],
              const SizedBox(width: ErrySpace.x1),
              if (ziel is ZielProjekt)
                Expanded(
                  child: StreamBuilder<List<Projekt>>(
                    stream: daten.projekte(),
                    builder: (context, s) {
                      final p = s.data
                          ?.where((x) => x.id == ziel.projektId)
                          .firstOrNull;
                      if (p == null) return const SizedBox();
                      return _ProjektLeiste(projekt: p, seiteId: ziel.seiteId);
                    },
                  ),
                )
              else
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.only(left: ErrySpace.x2),
                    child: Text(
                      switch (ziel) {
                        ZielPapierkorb() => 'Papierkorb',
                        ZielEingang() => 'Eingang',
                        _ => 'Heute',
                      },
                      style: ErryText.oberflaecheAktiv.copyWith(color: c.text1),
                    ),
                  ),
                ),
              if (istWindows) const _WindowsKnoepfe(),
              if (!istWindows) const SizedBox(width: ErrySpace.x2),
            ],
          ),
        ],
      ),
    );
  }
}

class _ProjektLeiste extends StatelessWidget {
  const _ProjektLeiste({required this.projekt, required this.seiteId});

  final Projekt projekt;
  final String? seiteId;

  @override
  Widget build(BuildContext context) {
    final nav = Umgebung.nav(context);
    final daten = Umgebung.daten(context);
    final c = ErryTheme.of(context);
    return Row(
      children: [
        ErryKnopf(
          icon: seiteId == null ? null : LucideIcons300.chevronLeft,
          label: projekt.name,
          aktiv: seiteId == null,
          farbe: c.text1,
          hinweis: 'zur Übersicht',
          onTap: () => nav.uebersicht(projekt.id),
        ),
        const SizedBox(width: ErrySpace.x2),
        if (seiteId != null)
          Expanded(
            child: StreamBuilder<List<Seite>>(
              stream: daten.seiten(projekt.id),
              builder: (context, s) {
                final seiten = s.data ?? const <Seite>[];
                if (seiten.length < 2) return const SizedBox();
                return ClipRect(
                  child: SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: [
                        for (final x in seiten)
                          Padding(
                            padding: const EdgeInsets.only(right: 2),
                            child: ErryKnopf(
                              label: x.titel,
                              aktiv: x.id == seiteId,
                              hinweis: 'tab:${x.titel}',
                              onTap: () => nav.seiteOeffnen(projekt.id, x.id),
                            ),
                          ),
                      ],
                    ),
                  ),
                );
              },
            ),
          )
        else
          const Spacer(),
        if (seiteId != null) ...[
          const SizedBox(width: ErrySpace.x2),
          StreamBuilder<List<EingangEintrag>>(
            stream: daten.eingang(),
            builder: (context, s) {
              final n = s.data?.length ?? 0;
              return ErryKnopf(
                icon: LucideIcons300.inbox,
                label: n == 0 ? null : '$n',
                erhaben: true,
                aktiv: nav.eingangSpalte,
                hinweis: 'Eingang',
                onTap: nav.eingangSpalteUmschalten,
              );
            },
          ),
          const SizedBox(width: ErrySpace.x1),
          AufgabenKnopf(projektId: projekt.id),
          const SizedBox(width: ErrySpace.x1),
          TerminKnopf(projektId: projekt.id),
          if (!Platform.isIOS)
            StreamBuilder<List<Seite>>(
              stream: daten.seiten(projekt.id),
              builder: (context, s) {
                final board =
                    s.data?.where((x) => x.id == seiteId).firstOrNull?.art ==
                    SeitenArt.board;
                if (!board) return const SizedBox();
                return Padding(
                  padding: const EdgeInsets.only(left: ErrySpace.x1),
                  child: ErryKnopf(
                    icon: LucideIcons300.panelRight,
                    aktiv: nav.einstellungen,
                    hinweis: 'Einstellungen',
                    onTap: nav.einstellungenUmschalten,
                  ),
                );
              },
            ),
        ],
      ],
    );
  }
}

/// Eigene Fensterknöpfe für Windows inklusive Snap-Layouts (STIL.md, 2).
class _WindowsKnoepfe extends StatelessWidget {
  const _WindowsKnoepfe();

  @override
  Widget build(BuildContext context) {
    final c = ErryTheme.of(context);
    Window? w() => WindowManager.instance.getCurrent();
    return Row(
      children: [
        ErryKnopf(
          icon: LucideIcons300.minus,
          breite: 46,
          hoehe: ErrySize.topbar,
          radius: 0,
          onTap: () => w()?.minimize(),
        ),
        MaximizeButtonArea(
          child: ErryKnopf(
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
        ErryKnopf(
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
