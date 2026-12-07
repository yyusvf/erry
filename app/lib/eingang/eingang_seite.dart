import 'dart:async';
import 'dart:io' show Platform;

import 'package:erry_core/erry_core.dart';
import 'package:erry_data/erry_data.dart';
import 'package:erry_ui/erry_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:lucide_icons_flutter/lucide_icons_300.dart';
import 'package:super_drag_and_drop/super_drag_and_drop.dart';

import '../board/bilder_holen.dart';
import '../board/link_angaben.dart';
import '../board/link_laden.dart';
import '../seiten/gemeinsam.dart';
import '../drive/drive_dialog.dart';
import '../umgebung.dart';
import 'eingang_karte.dart';

/// Legt Dateien und Links in den Eingang (PHASE-3.md, Schritt 3). Gibt
/// zurück, wie viele es waren.
Future<int> insEingang(
  ErryDaten daten, {
  List<RohDatei> dateien = const [],
  List<Uri> links = const [],
}) async {
  var n = 0;
  for (final r in dateien) {
    if (r.inhalt.isEmpty) continue;
    final endung = RegExp(r'^[a-z0-9]{1,5}$').hasMatch(r.endung)
        ? r.endung
        : 'bin';
    await daten.eingangHinzufuegen(
      art: EingangArt.datei,
      inhalt: r.name,
      datei: await daten.dateiAblegen(r.inhalt, endung),
      angaben: {'bytes': r.inhalt.length},
    );
    n++;
  }
  for (final l in links) {
    await daten.eingangHinzufuegen(art: EingangArt.link, inhalt: l.toString());
    n++;
  }
  return n;
}

/// ⌘V in den Eingang: Dateien aus der Zwischenablage, sonst ein Link.
Future<int> ausZwischenablageInsEingang(ErryDaten daten) async {
  final roh = await dateienAusZwischenablage();
  if (roh.isNotEmpty) return insEingang(daten, dateien: roh);
  final text = (await Clipboard.getData(Clipboard.kTextPlain))?.text;
  final link = text == null ? null : LinkAngaben.linkAus(text);
  if (link == null) return 0;
  return insEingang(daten, links: [link]);
}

/// Nimmt hineingezogene Dateien und Links auf (Finder, Explorer, Browser).
/// [aktiv] meldet, ob gerade etwas darüber schwebt. In Widget-Tests fehlt
/// der native Teil dafür, dort ohne.
class EingangAblage extends StatefulWidget {
  const EingangAblage({required this.child, this.aktiv, super.key});

  final Widget child;
  final ValueChanged<bool>? aktiv;

  @override
  State<EingangAblage> createState() => _EingangAblageState();
}

class _EingangAblageState extends State<EingangAblage> {
  @override
  Widget build(BuildContext context) {
    if (LinkLader.ohneNetz) return widget.child;
    final daten = Umgebung.daten(context);
    return DropRegion(
      formats: dateiFormate,
      hitTestBehavior: HitTestBehavior.opaque,
      onDropOver: (e) =>
          e.session.allowedOperations.contains(DropOperation.copy)
          ? DropOperation.copy
          : DropOperation.none,
      onDropEnter: (_) => widget.aktiv?.call(true),
      onDropLeave: (_) => widget.aktiv?.call(false),
      onPerformDrop: (e) async {
        widget.aktiv?.call(false);
        final roh = <RohDatei>[];
        final links = <Uri>[];
        for (final item in e.session.items) {
          final leser = item.dataReader;
          if (leser == null) continue;
          switch (await ablageAus(leser)) {
            case final RohDatei d:
              roh.add(d);
            case final Uri u:
              links.add(u);
          }
        }
        await insEingang(daten, dateien: roh, links: links);
      },
      child: widget.child,
    );
  }
}

/// Holt Titel und Bild für Links im Eingang, die noch keine haben.
void _linksVervollstaendigen(ErryDaten daten, List<EingangEintrag> liste) {
  for (final e in liste) {
    if (e.art != EingangArt.link ||
        e.angaben['linkStand'] == 'fertig' ||
        !LinkLader.anfangen(e.id)) {
      continue;
    }
    unawaited(() async {
      final lader = LinkLader(daten);
      try {
        final felder = await lader.laden(e.inhalt, praefix: 'a.');
        if (felder != null) await daten.eingangAendern(e.id, felder);
      } finally {
        lader.schliessen();
      }
    }());
  }
}

/// Der Eingang (KONZEPT.md, 4): alles Gesammelte als Karten, das Neueste
/// zuerst. Hineinziehen, ⌘V oder + fügt hinzu.
class EingangSeite extends StatefulWidget {
  const EingangSeite({super.key});

  @override
  State<EingangSeite> createState() => _EingangSeiteState();
}

class _EingangSeiteState extends State<EingangSeite> {
  final _fokus = FocusNode();
  bool _darueber = false;

  @override
  void dispose() {
    _fokus.dispose();
    super.dispose();
  }

  Future<void> _hinzufuegen() async {
    final daten = Umgebung.daten(context);
    final roh = await dateienAuswaehlen();
    await insEingang(daten, dateien: roh);
  }

  /// Aus dem Drive importieren (Verknüpfen gibt es nur auf Boards).
  Future<void> _ausDrive() async {
    final daten = Umgebung.daten(context);
    final browser = Umgebung.dienste_(context).driveBrowser;
    if (browser == null) return;
    final r = await driveBrowserZeigen(context, browser, verknuepfen: false);
    if (r == null) return;
    await insEingang(
      daten,
      dateien: [
        for (final d in r.dateien) RohDatei(d.inhalt, d.eintrag.dateiname),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final daten = Umgebung.daten(context);
    final c = ErryTheme.of(context);
    final einfuegen = SingleActivator(
      LogicalKeyboardKey.keyV,
      meta: Platform.isMacOS,
      control: !Platform.isMacOS,
    );
    return CallbackShortcuts(
      bindings: {
        einfuegen: () => unawaited(ausZwischenablageInsEingang(daten)),
      },
      child: Focus(
        focusNode: _fokus,
        autofocus: true,
        child: GestureDetector(
          behavior: HitTestBehavior.translucent,
          onTap: _fokus.requestFocus,
          child: EingangAblage(
            aktiv: (a) => setState(() => _darueber = a),
            child: StreamBuilder<List<EingangEintrag>>(
              stream: daten.eingang(),
              builder: (context, s) {
                final liste = s.data ?? const <EingangEintrag>[];
                _linksVervollstaendigen(daten, liste);
                final kopf = Row(
                  children: [
                    Expanded(
                      child: Text(
                        'Eingang',
                        style: ErryText.projekttitel.copyWith(color: c.text1),
                      ),
                    ),
                    if (liste.isNotEmpty)
                      Text(
                        '${liste.length}',
                        style: ErryText.oberflaeche.copyWith(color: c.text3),
                      ),
                    const SizedBox(width: ErrySpace.x3),
                    ErryKnopf(
                      icon: LucideIcons300.cloud,
                      hinweis: 'Aus Google Drive',
                      onTap: Umgebung.dienste_(context).angemeldet
                          ? () => unawaited(_ausDrive())
                          : null,
                    ),
                    ErryKnopf(
                      icon: LucideIcons300.plus,
                      hinweis: 'Dateien hinzufügen',
                      onTap: () => unawaited(_hinzufuegen()),
                    ),
                  ],
                );
                final hinweis = Text(
                  'Hineinziehen, ${Platform.isMacOS ? '⌘V' : 'Strg+V'} '
                  'oder + fügt hinzu. Einsortieren: in einer Seite den '
                  'Eingang einblenden und Karten aufs Board oder in den Text ziehen.',
                  style: ErryText.oberflaeche.copyWith(color: c.text3),
                );
                return DecoratedBox(
                  decoration: BoxDecoration(
                    border: _darueber
                        ? Border.all(color: c.text3, width: 1)
                        : null,
                  ),
                  child: liste.isEmpty
                      ? Padding(
                          padding: const EdgeInsets.all(ErrySpace.x8),
                          child: Column(
                            children: [
                              kopf,
                              Expanded(
                                child: LeerHinweis(
                                  icon: LucideIcons300.inbox,
                                  titel: 'Der Eingang ist leer',
                                  text:
                                      'Zieh Fotos, Dateien oder Links hierher '
                                      'oder füge sie mit '
                                      '${Platform.isMacOS ? '⌘V' : 'Strg+V'} '
                                      'ein. Später ziehst du sie aufs Board.',
                                ),
                              ),
                            ],
                          ),
                        )
                      : ListView(
                          padding: const EdgeInsets.all(ErrySpace.x8),
                          children: [
                            kopf,
                            const SizedBox(height: ErrySpace.x6),
                            Wrap(
                              spacing: ErrySpace.x4,
                              runSpacing: ErrySpace.x6,
                              children: [
                                for (final e in liste)
                                  EingangKarte(
                                    key: ValueKey(e.id),
                                    eintrag: e,
                                    breite: ErrySize.karte,
                                  ),
                              ],
                            ),
                            const SizedBox(height: ErrySpace.x8),
                            hinweis,
                          ],
                        ),
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}

/// Der Eingang als schmale Spalte neben einer offenen Seite: Karten von
/// hier aufs Board ziehen (PHASE-3.md, Schritt 3).
class EingangSpalte extends StatelessWidget {
  const EingangSpalte({super.key});

  @override
  Widget build(BuildContext context) {
    final daten = Umgebung.daten(context);
    final c = ErryTheme.of(context);
    const rand = ErryBoard.dateiRand;
    return ColoredBox(
      color: c.rahmen,
      child: EingangAblage(
        child: StreamBuilder<List<EingangEintrag>>(
          stream: daten.eingang(),
          builder: (context, s) {
            final liste = s.data ?? const <EingangEintrag>[];
            _linksVervollstaendigen(daten, liste);
            if (liste.isEmpty) {
              return Padding(
                padding: const EdgeInsets.all(ErrySpace.x4),
                child: Text(
                  'Der Eingang ist leer. Zieh Dateien oder Links hierher.',
                  style: ErryText.oberflaeche.copyWith(color: c.text3),
                ),
              );
            }
            return ListView.separated(
              key: const ValueKey('eingang-spalte'),
              padding: const EdgeInsets.all(rand),
              itemCount: liste.length,
              separatorBuilder: (_, _) => const SizedBox(height: ErrySpace.x4),
              itemBuilder: (context, i) => EingangKarte(
                key: ValueKey(liste[i].id),
                eintrag: liste[i],
                breite: ErrySize.eingangSpalte - 2 * rand,
                ziehbar: true,
              ),
            );
          },
        ),
      ),
    );
  }
}
