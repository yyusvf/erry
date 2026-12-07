import 'dart:async';

import 'package:erry_board/erry_board.dart';
import 'package:erry_drive/erry_drive.dart';
import 'package:erry_ui/erry_ui.dart';
import 'package:flutter/gestures.dart' show kDoubleTapTimeout;
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:lucide_icons_flutter/lucide_icons_300.dart';

import '../datum.dart';

/// Gesucht wird, sobald eine Weile nicht getippt wurde (Drive ist nicht
/// lokal, jede Suche ist eine Anfrage).
const _suchPause = Duration(milliseconds: 350);

/// Eine Datei aus dem Drive mit ihrem Inhalt; bei verknüpften auch der
/// Pfad in „Meine Ablage“ (zum Öffnen über Google Drive für Desktop).
class DriveDatei {
  const DriveDatei(this.eintrag, this.inhalt, {this.pfad});

  final DriveEintrag eintrag;
  final Uint8List inhalt;
  final String? pfad;
}

/// Was im Drive-Browser gewählt wurde.
class DriveErgebnis {
  const DriveErgebnis(this.dateien, {required this.verknuepft});

  final List<DriveDatei> dateien;

  /// Verknüpfen statt Importieren (PHASE-3.md, Schritt 5).
  final bool verknuepft;
}

/// Dialog „Aus Google Drive“ (PHASE-3.md, Schritt 5): Ordner durchblättern,
/// suchen, zuletzt geänderte zuerst. [verknuepfen]: ob der Knopf
/// „Verknüpfen“ angeboten wird (nur auf Boards).
Future<DriveErgebnis?> driveBrowserZeigen(
  BuildContext context,
  DriveBrowser browser, {
  bool verknuepfen = true,
}) => erryDialogZeigen<DriveErgebnis>(
  context,
  titel: 'Aus Google Drive',
  breite: ErrySize.driveBrowser,
  inhalt: (ctx, schliessen) => DriveBrowserInhalt(
    browser: browser,
    verknuepfen: verknuepfen,
    schliessen: schliessen,
  ),
);

class DriveBrowserInhalt extends StatefulWidget {
  const DriveBrowserInhalt({
    required this.browser,
    required this.verknuepfen,
    required this.schliessen,
    super.key,
  });

  final DriveBrowser browser;
  final bool verknuepfen;
  final void Function([DriveErgebnis?]) schliessen;

  @override
  State<DriveBrowserInhalt> createState() => _DriveBrowserInhaltState();
}

/// Wo man gerade ist: ein Ordner (Pfad ab „Meine Ablage“), „Zuletzt“ oder
/// eine Suche.
enum _Sicht { ordner, zuletzt, suche }

class _DriveBrowserInhaltState extends State<DriveBrowserInhalt> {
  final _suche = TextEditingController();
  Timer? _sucheTimer;
  var _sicht = _Sicht.ordner;

  /// Ordnerpfad: (ID, Name); leer = „Meine Ablage“.
  final _pfad = <(String, String)>[];
  late Future<List<DriveEintrag>> _liste;
  final _gewaehlt = <String, DriveEintrag>{};
  bool _laedt = false;
  String? _fehler;
  Duration? _letzterKlick;
  String? _letzteZeile;

  @override
  void initState() {
    super.initState();
    _liste = _holen();
  }

  @override
  void dispose() {
    _sucheTimer?.cancel();
    _suche.dispose();
    super.dispose();
  }

  Future<List<DriveEintrag>> _holen() {
    final b = widget.browser;
    return switch (_sicht) {
      _Sicht.ordner => b.ordner(_pfad.isEmpty ? null : _pfad.last.$1),
      _Sicht.zuletzt => b.zuletzt(),
      _Sicht.suche => b.suchen(_suche.text.trim()),
    };
  }

  void _neu() => setState(() {
    _gewaehlt.clear();
    _fehler = null;
    _liste = _holen();
  });

  void _ordnerOeffnen(DriveEintrag e) {
    _suche.clear();
    _sicht = _Sicht.ordner;
    _pfad.add((e.id, e.name));
    _neu();
  }

  void _gesucht(String _) {
    _sucheTimer?.cancel();
    _sucheTimer = Timer(_suchPause, () {
      if (!mounted) return;
      _sicht = _suche.text.trim().isEmpty ? _Sicht.ordner : _Sicht.suche;
      _neu();
    });
  }

  void _antippen(DriveEintrag e, Duration zeit) {
    final doppelt =
        _letzteZeile == e.id &&
        _letzterKlick != null &&
        zeit - _letzterKlick! < kDoubleTapTimeout;
    _letzteZeile = e.id;
    _letzterKlick = zeit;
    if (doppelt) {
      if (e.istOrdner) {
        _ordnerOeffnen(e);
      } else {
        unawaited(_fertig([e], verknuepft: false));
      }
      return;
    }
    if (e.istOrdner) {
      // Ordner wählt man nicht aus, man öffnet sie.
      _ordnerOeffnen(e);
      return;
    }
    final k = HardwareKeyboard.instance;
    setState(() {
      if (k.isMetaPressed || k.isControlPressed || k.isShiftPressed) {
        _gewaehlt.containsKey(e.id)
            ? _gewaehlt.remove(e.id)
            : _gewaehlt[e.id] = e;
      } else {
        _gewaehlt
          ..clear()
          ..[e.id] = e;
      }
    });
  }

  Future<void> _fertig(
    List<DriveEintrag> auswahl, {
    required bool verknuepft,
  }) async {
    if (auswahl.isEmpty || _laedt) return;
    setState(() {
      _laedt = true;
      _fehler = null;
    });
    try {
      final dateien = <DriveDatei>[];
      for (final e in auswahl) {
        final inhalt = await widget.browser.inhalt(e);
        // Google-Dokumente öffnet Drive für Desktop nicht als Datei: dort
        // immer der Browser.
        final pfad = verknuepft && !e.istGoogleDokument
            ? await widget.browser.pfad(e)
            : null;
        dateien.add(DriveDatei(e, inhalt, pfad: pfad));
      }
      widget.schliessen(DriveErgebnis(dateien, verknuepft: verknuepft));
    } on DriveFehler catch (f) {
      if (mounted) {
        setState(() {
          _laedt = false;
          _fehler = f.meldung;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = ErryTheme.of(context);
    final auswahl = _gewaehlt.values.toList();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          children: [
            Expanded(child: _ortZeile(c)),
            const SizedBox(width: ErrySpace.x2),
            SizedBox(
              width: ErrySize.aufgabenPanel,
              child: ErryEingabe(
                controller: _suche,
                platzhalter: 'Im Drive suchen',
                autofokus: true,
                onSubmitted: _gesucht,
              ),
            ),
          ],
        ),
        const SizedBox(height: ErrySpace.x3),
        SizedBox(
          height: ErrySize.driveListe,
          child: _ListenAbfrage(
            liste: _liste,
            sucheAendert: _suche,
            onSuche: _gesucht,
            builder: (eintraege) => eintraege.isEmpty
                ? Center(
                    child: Text(
                      _sicht == _Sicht.suche
                          ? 'Nichts gefunden'
                          : 'Dieser Ordner ist leer',
                      style: ErryText.oberflaeche.copyWith(color: c.text3),
                    ),
                  )
                : ListView(
                    children: [
                      for (final e in eintraege)
                        _Zeile(
                          eintrag: e,
                          browser: widget.browser,
                          gewaehlt: _gewaehlt.containsKey(e.id),
                          onTap: (zeit) => _antippen(e, zeit),
                        ),
                    ],
                  ),
          ),
        ),
        if (_fehler != null)
          Padding(
            padding: const EdgeInsets.only(top: ErrySpace.x2),
            child: Text(
              _fehler!,
              style: ErryText.klein.copyWith(color: c.ueberfaellig),
            ),
          ),
        Padding(
          padding: const EdgeInsets.only(top: ErrySpace.x4),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  _laedt
                      ? 'Wird geladen …'
                      : widget.verknuepfen
                      ? 'Verknüpft bleibt die Datei im Drive und aktuell.'
                      : '',
                  style: ErryText.klein.copyWith(color: c.text3),
                ),
              ),
              const SizedBox(width: ErrySpace.x3),
              ErryKnopf(label: 'Abbrechen', onTap: widget.schliessen),
              const SizedBox(width: ErrySpace.x2),
              ErryKnopf(
                label: 'Importieren',
                hinweis: 'Importieren',
                aktiv: auswahl.isNotEmpty && !_laedt,
                onTap: auswahl.isEmpty || _laedt
                    ? null
                    : () => unawaited(_fertig(auswahl, verknuepft: false)),
              ),
              if (widget.verknuepfen) ...[
                const SizedBox(width: ErrySpace.x2),
                ErryKnopf(
                  label: 'Verknüpfen',
                  hinweis: 'Verknüpfen',
                  aktiv: auswahl.isNotEmpty && !_laedt,
                  onTap: auswahl.isEmpty || _laedt
                      ? null
                      : () => unawaited(_fertig(auswahl, verknuepft: true)),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }

  /// „Zuletzt | Meine Ablage › Uni › Entwerfen 3“.
  Widget _ortZeile(ErryColors c) {
    Widget teil(String text, {required bool aktiv, VoidCallback? onTap}) =>
        GestureDetector(
          onTap: onTap,
          child: MouseRegion(
            cursor: onTap == null
                ? MouseCursor.defer
                : SystemMouseCursors.click,
            child: Text(
              text,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: (aktiv ? ErryText.oberflaecheAktiv : ErryText.oberflaeche)
                  .copyWith(color: aktiv ? c.text1 : c.text2),
            ),
          ),
        );
    Widget pfeil() => Padding(
      padding: const EdgeInsets.symmetric(horizontal: ErrySpace.x1),
      child: Icon(LucideIcons300.chevronRight, size: 12, color: c.text3),
    );
    final ordner = _sicht == _Sicht.ordner;
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [
          teil(
            'Zuletzt',
            aktiv: _sicht == _Sicht.zuletzt,
            onTap: () {
              _suche.clear();
              _sicht = _Sicht.zuletzt;
              _neu();
            },
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: ErrySpace.x2),
            child: Text(
              '|',
              style: ErryText.oberflaeche.copyWith(color: c.linie),
            ),
          ),
          teil(
            'Meine Ablage',
            aktiv: ordner && _pfad.isEmpty,
            onTap: () {
              _suche.clear();
              _sicht = _Sicht.ordner;
              _pfad.clear();
              _neu();
            },
          ),
          if (ordner)
            for (var i = 0; i < _pfad.length; i++) ...[
              pfeil(),
              teil(
                _pfad[i].$2,
                aktiv: i == _pfad.length - 1,
                onTap: () {
                  _pfad.removeRange(i + 1, _pfad.length);
                  _neu();
                },
              ),
            ],
          if (_sicht == _Sicht.suche) ...[pfeil(), teil('Suche', aktiv: true)],
        ],
      ),
    );
  }
}

/// Zeigt die Liste, lädt dabei und meldet Fehler (z. B. offline). Die
/// Suche läuft auch beim Tippen, nicht erst mit Return.
class _ListenAbfrage extends StatefulWidget {
  const _ListenAbfrage({
    required this.liste,
    required this.sucheAendert,
    required this.onSuche,
    required this.builder,
  });

  final Future<List<DriveEintrag>> liste;
  final TextEditingController sucheAendert;
  final ValueChanged<String> onSuche;
  final Widget Function(List<DriveEintrag>) builder;

  @override
  State<_ListenAbfrage> createState() => _ListenAbfrageState();
}

class _ListenAbfrageState extends State<_ListenAbfrage> {
  @override
  void initState() {
    super.initState();
    widget.sucheAendert.addListener(_getippt);
  }

  @override
  void dispose() {
    widget.sucheAendert.removeListener(_getippt);
    super.dispose();
  }

  String _zuletzt = '';

  void _getippt() {
    final t = widget.sucheAendert.text;
    if (t == _zuletzt) return;
    _zuletzt = t;
    widget.onSuche(t);
  }

  @override
  Widget build(BuildContext context) {
    final c = ErryTheme.of(context);
    return FutureBuilder<List<DriveEintrag>>(
      future: widget.liste,
      builder: (context, s) {
        if (s.hasError) {
          final f = s.error;
          return Center(
            child: Text(
              f is DriveFehler ? f.meldung : 'Google Drive antwortet nicht.',
              textAlign: TextAlign.center,
              style: ErryText.oberflaeche.copyWith(color: c.text3),
            ),
          );
        }
        final d = s.data;
        if (d == null) {
          return Center(
            child: Text(
              'Lädt …',
              style: ErryText.oberflaeche.copyWith(color: c.text3),
            ),
          );
        }
        return widget.builder(d);
      },
    );
  }
}

class _Zeile extends StatefulWidget {
  const _Zeile({
    required this.eintrag,
    required this.browser,
    required this.gewaehlt,
    required this.onTap,
  });

  final DriveEintrag eintrag;
  final DriveBrowser browser;
  final bool gewaehlt;
  final void Function(Duration zeit) onTap;

  @override
  State<_Zeile> createState() => _ZeileState();
}

class _ZeileState extends State<_Zeile> {
  bool _hover = false;

  /// Vorschaubilder von Google, pro Datei und Stand einmal.
  static final _vorschauen = <String, Future<Uint8List?>>{};

  @override
  Widget build(BuildContext context) {
    final c = ErryTheme.of(context);
    final e = widget.eintrag;
    final symbol = Icon(
      e.istOrdner
          ? LucideIcons300.folder
          : e.mime.startsWith('image/')
          ? LucideIcons300.image
          : e.mime == 'application/pdf'
          ? LucideIcons300.fileText
          : LucideIcons300.file,
      size: 16,
      color: c.text3,
    );
    Widget vorschau = Center(child: symbol);
    if (!e.istOrdner && e.vorschau != null) {
      if (_vorschauen.length > 500) _vorschauen.clear();
      final f = _vorschauen['${e.id}:${e.version}'] ??= widget.browser
          .vorschaubild(e);
      vorschau = FutureBuilder<Uint8List?>(
        future: f,
        builder: (context, s) {
          final b = s.data;
          if (b == null) return Center(child: symbol);
          return ClipRRect(
            borderRadius: BorderRadius.circular(ErryRadius.xs),
            child: Image.memory(
              b,
              fit: BoxFit.cover,
              width: ErrySize.driveVorschau,
              height: ErrySize.driveVorschau,
              errorBuilder: (_, _, _) => Center(child: symbol),
            ),
          );
        },
      );
    }
    final rechts = [
      if (e.bytes != null) ElementStil.groesseText(e.bytes!),
      if (e.geaendert != null) datumKurz(e.geaendert!),
    ].join('   ');
    return Listener(
      onPointerDown: (p) => widget.onTap(p.timeStamp),
      child: MouseRegion(
        onEnter: (_) => setState(() => _hover = true),
        onExit: (_) => setState(() => _hover = false),
        child: Container(
          key: ValueKey('drive:${e.name}'),
          height: ErrySize.driveZeile,
          padding: const EdgeInsets.symmetric(horizontal: ErrySpace.x2),
          decoration: BoxDecoration(
            color: widget.gewaehlt
                ? c.markierung
                : _hover
                ? c.hover
                : null,
            borderRadius: BorderRadius.circular(ErryRadius.s),
          ),
          child: Row(
            children: [
              SizedBox(
                width: ErrySize.driveVorschau,
                height: ErrySize.driveVorschau,
                child: vorschau,
              ),
              const SizedBox(width: ErrySpace.x3),
              Expanded(
                child: Text(
                  e.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: ErryText.oberflaeche.copyWith(color: c.text1),
                ),
              ),
              if (rechts.isNotEmpty) ...[
                const SizedBox(width: ErrySpace.x3),
                Text(rechts, style: ErryText.klein.copyWith(color: c.text3)),
              ],
              if (e.istOrdner)
                Icon(LucideIcons300.chevronRight, size: 14, color: c.text3),
            ],
          ),
        ),
      ),
    );
  }
}
