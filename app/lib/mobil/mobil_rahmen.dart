import 'package:erry_core/erry_core.dart';
import 'package:erry_ui/erry_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:lucide_icons_flutter/lucide_icons_300.dart';

import '../datum.dart';
import '../dialoge/dialoge.dart';
import '../kalender/termine_ui.dart' show projektFarbe;
import '../navigation.dart';
import '../rahmen/seitenleiste.dart' show SyncZeile;
import '../seiten/heute.dart';
import '../seiten/papierkorb.dart';
import '../seiten/seite.dart';
import '../seiten/uebersicht.dart';
import '../suche/schnellsuche.dart';
import '../umgebung.dart';

/// Rahmen der iPhone-Fassung (KONZEPT.md, 3; STIL.md, 12): Tab-Leiste aus
/// Glas mit Heute, Projekte und Suche. Projekt, Seite und Papierkorb öffnen
/// sich als Ebenen mit „‹“ zurück.
class MobilRahmen extends StatefulWidget {
  const MobilRahmen({super.key});

  @override
  State<MobilRahmen> createState() => _MobilRahmenState();
}

enum _Tab { heute, projekte, suche }

class _MobilRahmenState extends State<MobilRahmen> {
  bool _suche = false;

  _Tab _tab(Ziel z) =>
      _suche ? _Tab.suche : (z is ZielHeute ? _Tab.heute : _Tab.projekte);

  void _waehlen(_Tab t, Navigation nav) {
    setState(() => _suche = t == _Tab.suche);
    switch (t) {
      case _Tab.heute:
        nav.heute();
      case _Tab.projekte:
        // Zweimal tippen führt zurück zur Projektliste.
        if (_tab(nav.ziel) == _Tab.projekte || nav.ziel is ZielHeute) {
          nav.projekte();
        }
      case _Tab.suche:
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    final nav = Umgebung.nav(context);
    final c = ErryTheme.of(context);
    final mq = MediaQuery.of(context);
    final tastatur = mq.viewInsets.bottom > 0;
    final tab = _tab(nav.ziel);
    // Nach einer Auswahl in der Suche zeigt der Projekte-Tab das Ziel.
    final Widget inhalt = switch (tab) {
      _Tab.heute => const HeuteSeite(),
      _Tab.suche => _Suche(onGewaehlt: () => setState(() => _suche = false)),
      _Tab.projekte => switch (nav.ziel) {
        ZielProjekt(:final projektId, :final seiteId) when seiteId == null =>
          _Ebene(
            zurueck: 'Projekte',
            onZurueck: nav.projekte,
            child: UebersichtSeite(
              key: ValueKey(projektId),
              projektId: projektId,
            ),
          ),
        ZielProjekt(:final projektId, :final seiteId) => _Ebene(
          zurueck: 'Übersicht',
          onZurueck: () => nav.uebersicht(projektId),
          child: SeiteAnsicht(
            key: ValueKey(seiteId),
            projektId: projektId,
            seiteId: seiteId!,
          ),
        ),
        ZielPapierkorb() => _Ebene(
          zurueck: 'Projekte',
          onZurueck: nav.projekte,
          child: const PapierkorbSeite(),
        ),
        _ => const _Projekte(),
      },
    };
    final unten = tastatur ? mq.viewInsets.bottom : _TabLeiste.hoehe(mq);
    return ColoredBox(
      color: c.flaeche,
      child: Stack(
        children: [
          Positioned.fill(
            child: Padding(
              padding: EdgeInsets.only(top: mq.padding.top, bottom: unten),
              child: MediaQuery.removePadding(
                context: context,
                removeTop: true,
                removeBottom: true,
                child: AnimatedSwitcher(
                  duration: ErryAccess.reduceMotion(context)
                      ? ErryMotion.reduziert
                      : ErryMotion.tabWechsel,
                  child: KeyedSubtree(
                    key: ValueKey('$tab/${_schluessel(nav.ziel)}'),
                    child: inhalt,
                  ),
                ),
              ),
            ),
          ),
          if (!tastatur)
            Positioned(
              left: ErrySpace.x4,
              right: ErrySpace.x4,
              bottom: mq.padding.bottom + ErrySpace.x2,
              child: _TabLeiste(aktiv: tab, onWahl: (t) => _waehlen(t, nav)),
            ),
        ],
      ),
    );
  }

  static String _schluessel(Ziel z) => switch (z) {
    ZielProjekt(:final projektId, :final seiteId) => '$projektId/$seiteId',
    _ => z.runtimeType.toString(),
  };
}

/// Tab-Leiste aus Glas, schwebend über dem unteren Rand.
class _TabLeiste extends StatelessWidget {
  const _TabLeiste({required this.aktiv, required this.onWahl});

  final _Tab aktiv;
  final ValueChanged<_Tab> onWahl;

  static const _hoehe = 56.0;

  /// Platz, den Inhalte unten freilassen.
  static double hoehe(MediaQueryData mq) =>
      _hoehe + mq.padding.bottom + ErrySpace.x2 * 2;

  @override
  Widget build(BuildContext context) {
    final c = ErryTheme.of(context);
    Widget knopf(_Tab t, IconData icon, String text) {
      final an = t == aktiv;
      return Expanded(
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: () => onWahl(t),
          child: KeyedSubtree(
            key: ValueKey('tab:$text'),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(icon, size: 22, color: an ? c.text1 : c.text3),
                const SizedBox(height: 2),
                Text(
                  text,
                  style: ErryText.beschriftung.copyWith(
                    color: an ? c.text1 : c.text3,
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    }

    return ErryGlass(
      strength: GlassStrength.stark,
      radius: ErryRadius.xl,
      child: SizedBox(
        height: _hoehe,
        child: Row(
          children: [
            knopf(_Tab.heute, LucideIcons300.sun, 'Heute'),
            knopf(_Tab.projekte, LucideIcons300.folder, 'Projekte'),
            knopf(_Tab.suche, LucideIcons300.search, 'Suche'),
          ],
        ),
      ),
    );
  }
}

/// Eine Ebene mit Zurück-Knopf oben; Wischen vom linken Rand geht zurück.
class _Ebene extends StatelessWidget {
  const _Ebene({
    required this.zurueck,
    required this.onZurueck,
    required this.child,
  });

  final String zurueck;
  final VoidCallback onZurueck;
  final Widget child;

  @override
  Widget build(BuildContext context) => Stack(
    children: [
      Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(
            height: ErrySize.topbar,
            child: Align(
              alignment: Alignment.centerLeft,
              child: Padding(
                padding: const EdgeInsets.only(left: ErrySpace.x2),
                child: ErryKnopf(
                  icon: LucideIcons300.chevronLeft,
                  label: zurueck,
                  hoehe: ErrySize.listenzeileTouch,
                  hinweis: 'zurück',
                  onTap: onZurueck,
                ),
              ),
            ),
          ),
          Expanded(child: child),
        ],
      ),
      // Wischen vom linken Rand: zurück (wie in iOS).
      Positioned(
        left: 0,
        top: 0,
        bottom: 0,
        width: ErrySpace.x4,
        child: GestureDetector(
          behavior: HitTestBehavior.translucent,
          onHorizontalDragEnd: (d) {
            if ((d.primaryVelocity ?? 0) > 200) onZurueck();
          },
        ),
      ),
    ],
  );
}

/// Alle Projekte nach Bereichen, dazu Neues Projekt, Papierkorb und Sync.
class _Projekte extends StatelessWidget {
  const _Projekte();

  @override
  Widget build(BuildContext context) {
    final daten = Umgebung.daten(context);
    final nav = Umgebung.nav(context);
    final c = ErryTheme.of(context);
    return StreamBuilder<List<Bereich>>(
      stream: daten.bereiche(),
      builder: (context, sb) => StreamBuilder<List<Projekt>>(
        stream: daten.projekte(),
        builder: (context, sp) {
          final bereiche = sb.data ?? const <Bereich>[];
          final projekte = sp.data ?? const <Projekt>[];
          return ListView(
            padding: const EdgeInsets.all(ErrySpace.x4),
            children: [
              Text(
                'Projekte',
                style: ErryText.projekttitel.copyWith(color: c.text1),
              ),
              for (final b in bereiche) ...[
                Padding(
                  padding: const EdgeInsets.only(
                    top: ErrySpace.x6,
                    bottom: ErrySpace.x1,
                  ),
                  child: Text(
                    b.name,
                    style: ErryText.beschriftung.copyWith(color: c.text3),
                  ),
                ),
                for (final p in projekte.where((p) => p.bereichId == b.id))
                  _Zeile(
                    key: ValueKey('projekt:${p.name}'),
                    punkt: projektFarbe(p),
                    text: p.name,
                    zusatz: p.zieldatum == null
                        ? null
                        : 'Abgabe ${datumKurz(p.zieldatum!)}',
                    onTap: () => nav.uebersicht(p.id),
                  ),
              ],
              const SizedBox(height: ErrySpace.x6),
              _Zeile(
                icon: LucideIcons300.plus,
                text: 'Neues Projekt',
                gedimmt: true,
                onTap: () => neuesProjektDialog(context),
              ),
              _Zeile(
                icon: LucideIcons300.trash2,
                text: 'Papierkorb',
                gedimmt: true,
                onTap: nav.papierkorb,
              ),
              const SizedBox(height: ErrySpace.x4),
              const SyncZeile(),
            ],
          );
        },
      ),
    );
  }
}

class _Zeile extends StatelessWidget {
  const _Zeile({
    required this.text,
    required this.onTap,
    this.icon,
    this.punkt,
    this.zusatz,
    this.gedimmt = false,
    super.key,
  });

  final String text;
  final VoidCallback onTap;
  final IconData? icon;
  final ProjektFarbe? punkt;
  final String? zusatz;
  final bool gedimmt;

  @override
  Widget build(BuildContext context) {
    final c = ErryTheme.of(context);
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: SizedBox(
        height: ErrySize.listenzeileTouch,
        child: Row(
          children: [
            SizedBox(
              width: 20,
              child: Center(
                child: punkt != null
                    ? ErryProjektPunkt(punkt!)
                    : Icon(icon, size: 18, color: c.text2),
              ),
            ),
            const SizedBox(width: ErrySpace.x3),
            Expanded(
              child: Text(
                text,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: ErryText.fliesstext.copyWith(
                  color: gedimmt ? c.text2 : c.text1,
                ),
              ),
            ),
            if (zusatz != null)
              Text(zusatz!, style: ErryText.klein.copyWith(color: c.text3)),
            if (punkt != null) ...[
              const SizedBox(width: ErrySpace.x2),
              Icon(LucideIcons300.chevronRight, size: 16, color: c.text3),
            ],
          ],
        ),
      ),
    );
  }
}

/// Tab „Suche“: dieselbe Suche wie ⌘K am Mac.
class _Suche extends StatefulWidget {
  const _Suche({required this.onGewaehlt});

  final VoidCallback onGewaehlt;

  @override
  State<_Suche> createState() => _SucheState();
}

class _SucheState extends State<_Suche> {
  final _eingabe = TextEditingController();
  List<SuchZeile> _zeilen = const [];
  int _anfrage = 0;

  @override
  void initState() {
    super.initState();
    _eingabe.addListener(_suchen);
    WidgetsBinding.instance.addPostFrameCallback((_) => _suchen());
  }

  @override
  void dispose() {
    _eingabe.dispose();
    super.dispose();
  }

  Future<void> _suchen() async {
    final nr = ++_anfrage;
    final z = await suchzeilen(
      Umgebung.daten(context),
      Umgebung.nav(context),
      _eingabe.text,
    );
    if (!mounted || nr != _anfrage) return;
    setState(() => _zeilen = z);
  }

  @override
  Widget build(BuildContext context) {
    final c = ErryTheme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.all(ErrySpace.x4),
          child: ErryEingabe(
            key: const ValueKey('feld:Suche'),
            controller: _eingabe,
            platzhalter: 'Projekte, Seiten und Aufgaben',
          ),
        ),
        Expanded(
          child: _zeilen.isEmpty && _eingabe.text.trim().isNotEmpty
              ? Padding(
                  padding: const EdgeInsets.all(ErrySpace.x4),
                  child: Text(
                    'Nichts gefunden.',
                    style: ErryText.oberflaeche.copyWith(color: c.text3),
                  ),
                )
              : ListView.builder(
                  padding: const EdgeInsets.symmetric(horizontal: ErrySpace.x2),
                  itemCount: _zeilen.length,
                  itemBuilder: (context, i) => TrefferZeile(
                    zeile: _zeilen[i],
                    gewaehlt: false,
                    onTap: () {
                      widget.onGewaehlt();
                      _zeilen[i].oeffnen();
                    },
                  ),
                ),
        ),
      ],
    );
  }
}
