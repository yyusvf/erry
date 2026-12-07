import 'dart:async';
import 'dart:typed_data';

import 'package:erry_board/erry_board.dart';
import 'package:erry_core/erry_core.dart';
import 'package:erry_data/erry_data.dart';
import 'package:erry_ui/erry_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:lucide_icons_flutter/lucide_icons_300.dart';

import '../board/datei_dienst.dart';
import '../board/link_angaben.dart';
import '../umgebung.dart';
import '../vorschau/vorschau.dart';

/// Bilder, die Flutter selbst lesen kann; alles andere zeigt Quick Look.
const _bildEndungen = {'png', 'jpg', 'jpeg', 'gif', 'webp', 'bmp'};

/// Endung des Namens in Kleinbuchstaben (ohne Punkt), sonst leer.
String endungVon(String name) {
  final i = name.lastIndexOf('.');
  return i < 0 ? '' : name.substring(i + 1).toLowerCase();
}

/// Ein Eintrag im Eingang als Karte (STIL.md, 9 „Eingang“): Vorschau,
/// darunter Name, Adresse oder Größe und die Notiz. Rechtsklick öffnet das
/// Menü, Doppelklick öffnet die Datei bzw. den Link. [ziehbar]: Die Karte
/// lässt sich auf ein Board ziehen (Eingangs-Spalte).
class EingangKarte extends StatefulWidget {
  const EingangKarte({
    required this.eintrag,
    required this.breite,
    this.ziehbar = false,
    super.key,
  });

  final EingangEintrag eintrag;
  final double breite;
  final bool ziehbar;

  @override
  State<EingangKarte> createState() => _EingangKarteState();
}

class _EingangKarteState extends State<EingangKarte> {
  bool _hover = false;

  EingangEintrag get _e => widget.eintrag;

  Future<void> _oeffnen() async {
    final daten = Umgebung.daten(context);
    final dienst = DateiDienst(daten);
    if (_e.art == EingangArt.link) {
      final l = LinkAngaben.linkAus(_e.inhalt);
      if (l != null) await dienst.linkOeffnen(l);
      return;
    }
    final d = _e.datei;
    if (d != null) await dienst.dateiOeffnen(d, _e.inhalt);
  }

  void _vorschau() => vorschauZeigen(
    context,
    Umgebung.daten(context),
    Ansicht.eingang(_e, oeffnen: () => unawaited(_oeffnen())),
  );

  void _menue(Offset ort) {
    final daten = Umgebung.daten(context);
    erryMenueZeigen(context, ort, [
      MenueEintrag('Vorschau', _vorschau, icon: LucideIcons300.eye),
      MenueEintrag(
        _e.art == EingangArt.link ? 'Link öffnen' : 'Öffnen',
        () => unawaited(_oeffnen()),
        icon: LucideIcons300.externalLink,
      ),
      MenueEintrag(
        _e.notiz.isEmpty ? 'Notiz hinzufügen' : 'Notiz bearbeiten',
        () => unawaited(notizBearbeiten(context, _e)),
        icon: LucideIcons300.stickyNote,
      ),
      MenueEintrag(
        'In den Papierkorb',
        () => unawaited(daten.eingangInPapierkorb(_e.id)),
        icon: LucideIcons300.trash2,
        gefahr: true,
        trennerDavor: true,
      ),
    ]);
  }

  @override
  Widget build(BuildContext context) {
    final c = ErryTheme.of(context);
    final b = widget.breite;
    final hoehe = b * ErrySize.karteVorschau / ErrySize.karte;
    final zweite = _zweiteZeile(_e);
    final karte = SizedBox(
      width: b,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          AnimatedContainer(
            duration: ErryMotion.hover,
            width: b,
            height: hoehe,
            decoration: BoxDecoration(
              color: c.rahmen,
              borderRadius: BorderRadius.circular(ErryRadius.m),
              border: Border.all(
                color: _hover ? c.text3 : c.linie,
                width: _hover ? 1 : hairline(context),
              ),
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(ErryRadius.m),
              child: _Vorschau(eintrag: _e),
            ),
          ),
          const SizedBox(height: ErrySpace.x2),
          Text(
            _titel(_e),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: ErryText.oberflaecheAktiv.copyWith(color: c.text1),
          ),
          if (zweite.isNotEmpty)
            Text(
              zweite,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: ErryText.klein.copyWith(color: c.text3),
            ),
          if (_e.notiz.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(top: 2),
              child: Text(
                _e.notiz,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: ErryText.klein.copyWith(color: c.text2),
              ),
            ),
        ],
      ),
    );
    final bedienbar = MouseRegion(
      onEnter: (_) => setState(() => _hover = true),
      onExit: (_) => setState(() => _hover = false),
      child: GestureDetector(
        onDoubleTap: _vorschau,
        onSecondaryTapDown: (d) => _menue(d.globalPosition),
        onLongPressStart: widget.ziehbar
            ? null
            : (d) => _menue(d.globalPosition),
        child: KeyedSubtree(
          key: ValueKey('eingang:${_e.inhalt}'),
          child: karte,
        ),
      ),
    );
    if (!widget.ziehbar) return bedienbar;
    return Draggable<EingangEintrag>(
      data: _e,
      dragAnchorStrategy: pointerDragAnchorStrategy,
      feedback: Opacity(
        opacity: ErrySize.ziehenDeckkraft,
        // Das gezogene Bild hängt im Overlay: Farben mitgeben.
        child: ErryTheme(
          colors: c,
          brightness: ErryTheme.brightnessOf(context),
          child: Transform.translate(
            offset: Offset(-b / 2, -hoehe / 2),
            child: karte,
          ),
        ),
      ),
      childWhenDragging: Opacity(opacity: 0.4, child: karte),
      child: bedienbar,
    );
  }
}

String _titel(EingangEintrag e) {
  if (e.art == EingangArt.link) {
    final t = (e.angaben[ElementStil.titel] as String? ?? '').trim();
    return t.isEmpty ? e.inhalt : t;
  }
  return e.inhalt.isEmpty ? 'Datei' : e.inhalt;
}

String _zweiteZeile(EingangEintrag e) {
  final alsElement = BoardElement(
    id: e.id,
    seiteId: '',
    art: e.art == EingangArt.link ? ElementArt.link : ElementArt.datei,
    x: 0,
    y: 0,
    breite: 0,
    hoehe: 0,
    reihenfolge: '',
    inhalt: e.inhalt,
    stil: e.angaben,
  );
  return e.art == EingangArt.link
      ? ElementStil.adresseVon(alsElement)
      : ElementStil.groesseVon(alsElement);
}

/// Vorschau: Bilder und Link-Bilder füllend, sonst Quick Look eingepasst,
/// sonst Formatkürzel bzw. Adresse.
class _Vorschau extends StatelessWidget {
  const _Vorschau({required this.eintrag});

  final EingangEintrag eintrag;

  /// Geladene Vorschauen (pro Datei), damit Karten beim Neuzeichnen nicht
  /// flackern.
  static final _cache = <String, Future<(Uint8List, bool)?>>{};

  static Future<(Uint8List, bool)?> _laden(ErryDaten daten, EingangEintrag e) {
    final d = e.datei!;
    if (_cache.length > 300) _cache.clear();
    return _cache[d] ??= () async {
      final bild =
          e.art == EingangArt.link || _bildEndungen.contains(endungVon(d));
      final bytes = bild
          ? await daten.dateiLesen(d)
          : await DateiDienst(daten).vorschau(d);
      return bytes == null ? null : (bytes, bild);
    }();
  }

  @override
  Widget build(BuildContext context) {
    final c = ErryTheme.of(context);
    final e = eintrag;
    final ersatz = Center(
      child: Padding(
        padding: const EdgeInsets.all(ErryBoard.dateiRand),
        child: Text(
          e.art == EingangArt.link
              ? _zweiteZeile(e)
              : (endungVon(e.inhalt).isEmpty
                    ? 'DATEI'
                    : endungVon(e.inhalt).toUpperCase()),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: ErryText.oberflaecheAktiv.copyWith(
            fontSize: e.art == EingangArt.link
                ? ErryBoard.linkAdresse
                : ErryBoard.dateiFormat,
            color: c.text3,
          ),
        ),
      ),
    );
    if (e.datei == null) return ersatz;
    final daten = Umgebung.daten(context);
    final pixel = (ErrySize.karte * MediaQuery.devicePixelRatioOf(context))
        .round();
    return FutureBuilder<(Uint8List, bool)?>(
      future: _laden(daten, e),
      builder: (context, s) {
        final v = s.data;
        if (v == null) return ersatz;
        final (bytes, fuellend) = v;
        final bild = Image.memory(
          bytes,
          cacheWidth: pixel,
          fit: fuellend ? BoxFit.cover : BoxFit.contain,
          width: double.infinity,
          height: double.infinity,
          gaplessPlayback: true,
          errorBuilder: (_, _, _) => ersatz,
        );
        return fuellend
            ? bild
            : Padding(
                padding: const EdgeInsets.all(ErryBoard.dateiRand),
                child: bild,
              );
      },
    );
  }
}

/// Notiz eines Eintrags bearbeiten (leer entfernt sie).
Future<void> notizBearbeiten(BuildContext context, EingangEintrag e) {
  final daten = Umgebung.daten(context);
  return erryDialogZeigen<void>(
    context,
    titel: 'Notiz',
    inhalt: (ctx, schliessen) => _Notiz(
      alt: e.notiz,
      speichern: (t) => daten.eingangAendern(e.id, {'notiz': t}),
      schliessen: schliessen,
    ),
  );
}

class _Notiz extends StatefulWidget {
  const _Notiz({
    required this.alt,
    required this.speichern,
    required this.schliessen,
  });

  final String alt;
  final Future<void> Function(String) speichern;
  final void Function([void]) schliessen;

  @override
  State<_Notiz> createState() => _NotizState();
}

class _NotizState extends State<_Notiz> {
  late final _c = TextEditingController(text: widget.alt);
  final _fokus = FocusNode();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _fokus.requestFocus());
  }

  @override
  void dispose() {
    _c.dispose();
    _fokus.dispose();
    super.dispose();
  }

  Future<void> _ok() async {
    final t = _c.text.trim();
    if (t != widget.alt) await widget.speichern(t);
    widget.schliessen();
  }

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      ErryEingabe(
        controller: _c,
        fokus: _fokus,
        platzhalter: 'Wofür? z. B. „Farbe für die Lobby“',
        onSubmitted: (_) => _ok(),
      ),
      ErryDialogKnoepfe(
        haupt: 'Sichern',
        onHaupt: _ok,
        onAbbrechen: widget.schliessen,
      ),
    ],
  );
}
