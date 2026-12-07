import 'dart:async';
import 'dart:io';
import 'dart:math' as math;

import 'package:erry_board/erry_board.dart';
import 'package:erry_core/erry_core.dart';
import 'package:erry_data/erry_data.dart';
import 'package:erry_ui/erry_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:lucide_icons_flutter/lucide_icons_300.dart';
import 'package:pdfrx/pdfrx.dart';

import '../board/datei_dienst.dart';
import '../board/pdf_quelle.dart';

/// Was die Vorschau zeigt.
enum AnsichtArt { bild, pdf, datei, link }

/// Ein Bild, PDF, eine Datei oder ein Link zum Ansehen in Erry
/// (Feedback-Runde 1): Doppelklick zeigt es groß, „Öffnen“ im eigenen
/// Programm, die Leertaste die Übersicht von macOS.
class Ansicht {
  const Ansicht({
    required this.art,
    required this.name,
    required this.oeffnen,
    this.datei,
    this.link,
    this.titel = '',
    this.beschreibung = '',
    this.oeffnenText = 'Öffnen',
  });

  /// Aus einer Karte auf dem Board.
  factory Ansicht.element(BoardElement e, {required VoidCallback oeffnen}) {
    final link = e.art == ElementArt.link;
    return Ansicht(
      art: switch (e.art) {
        ElementArt.bild => AnsichtArt.bild,
        ElementArt.pdf => AnsichtArt.pdf,
        ElementArt.link => AnsichtArt.link,
        _ => _artNachEndung(e.datei),
      },
      name: link ? e.inhalt : DateiDienst.anzeigeName(e),
      datei: e.datei,
      link: link ? Uri.tryParse(e.inhalt.trim()) : null,
      titel: ElementStil.titelVon(e),
      beschreibung: (e.stil[ElementStil.beschreibung] as String? ?? '').trim(),
      oeffnen: oeffnen,
      oeffnenText: link
          ? 'Im Browser öffnen'
          : ElementStil.verknuepft(e)
          ? 'Im Drive öffnen'
          : 'Öffnen',
    );
  }

  /// Aus einem Block einer Text-Seite.
  factory Ansicht.block(TextBlock b, {required VoidCallback oeffnen}) {
    final link = b.art == BlockArt.link;
    return Ansicht(
      art: switch (b.art) {
        BlockArt.bild => AnsichtArt.bild,
        BlockArt.link => AnsichtArt.link,
        _ => _artNachEndung(b.datei),
      },
      name: b.text,
      datei: b.datei,
      link: link ? Uri.tryParse(b.text.trim()) : null,
      titel: b.titel.trim(),
      beschreibung:
          (b.angaben[TextBlock.beschreibungSchluessel] as String? ?? '').trim(),
      oeffnen: oeffnen,
      oeffnenText: link ? 'Im Browser öffnen' : 'Öffnen',
    );
  }

  /// Aus einem Eintrag im Eingang.
  factory Ansicht.eingang(EingangEintrag e, {required VoidCallback oeffnen}) {
    final link = e.art == EingangArt.link;
    return Ansicht(
      art: link ? AnsichtArt.link : _artNachEndung(e.datei),
      name: e.inhalt,
      datei: e.datei,
      link: link ? Uri.tryParse(e.inhalt.trim()) : null,
      titel: (e.angaben[ElementStil.titel] as String? ?? '').trim(),
      beschreibung: (e.angaben[ElementStil.beschreibung] as String? ?? '')
          .trim(),
      oeffnen: oeffnen,
      oeffnenText: link ? 'Im Browser öffnen' : 'Öffnen',
    );
  }

  static AnsichtArt _artNachEndung(String? datei) {
    final endung = (datei ?? '').split('.').last.toLowerCase();
    if (endung == 'pdf') return AnsichtArt.pdf;
    if (_bildEndungen.contains(endung)) return AnsichtArt.bild;
    return AnsichtArt.datei;
  }

  final AnsichtArt art;
  final String name;

  /// Abgelegte Datei (bei Links das Vorschaubild).
  final String? datei;
  final Uri? link;
  final String titel;
  final String beschreibung;
  final VoidCallback oeffnen;
  final String oeffnenText;
}

const _bildEndungen = {'png', 'jpg', 'jpeg', 'gif', 'webp', 'bmp'};

/// Leertaste: Dateien in der Übersicht von macOS, sonst (Links, Windows)
/// die Vorschau in Erry.
Future<void> leertaste(BuildContext context, ErryDaten daten, Ansicht a) async {
  final d = a.datei;
  if (a.art != AnsichtArt.link &&
      d != null &&
      DateiDienst.hatQuickLook &&
      await DateiDienst(daten).quickLook(d, a.name)) {
    return;
  }
  if (context.mounted) vorschauZeigen(context, daten, a);
}

/// Zeigt [a] groß über der App: Escape, Leertaste oder Klick daneben
/// schließen, „Öffnen“ öffnet im eigenen Programm.
void vorschauZeigen(BuildContext context, ErryDaten daten, Ansicht a) {
  final overlay = Overlay.of(context);
  late final OverlayEntry eintrag;
  var offen = true;
  void schliessen() {
    if (!offen) return;
    offen = false;
    eintrag.remove();
  }

  eintrag = OverlayEntry(
    builder: (_) =>
        _Vorschau(daten: daten, ansicht: a, onSchliessen: schliessen),
  );
  overlay.insert(eintrag);
}

class _Vorschau extends StatefulWidget {
  const _Vorschau({
    required this.daten,
    required this.ansicht,
    required this.onSchliessen,
  });

  final ErryDaten daten;
  final Ansicht ansicht;
  final VoidCallback onSchliessen;

  @override
  State<_Vorschau> createState() => _VorschauState();
}

class _VorschauState extends State<_Vorschau> {
  final _fokus = FocusNode(debugLabel: 'Vorschau');

  @override
  void initState() {
    super.initState();
    // Nach dem Menü holt sich sonst das Board den Fokus zurück.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _fokus.requestFocus();
    });
  }

  @override
  void dispose() {
    _fokus.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = ErryTheme.of(context);
    final a = widget.ansicht;
    final onSchliessen = widget.onSchliessen;
    final daten = widget.daten;
    final groesse = MediaQuery.sizeOf(context);
    final kopf = Padding(
      padding: const EdgeInsets.fromLTRB(
        ErrySpace.x4,
        ErrySpace.x2,
        ErrySpace.x2,
        ErrySpace.x2,
      ),
      child: Row(
        children: [
          Expanded(
            child: Text(
              a.art == AnsichtArt.link
                  ? (a.link?.host.replaceFirst('www.', '') ?? a.name)
                  : (a.titel.isNotEmpty ? a.titel : a.name),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: ErryText.oberflaecheAktiv.copyWith(color: c.text1),
            ),
          ),
          const SizedBox(width: ErrySpace.x2),
          ErryKnopf(
            key: const ValueKey('vorschau:oeffnen'),
            icon: LucideIcons300.externalLink,
            label: a.oeffnenText,
            erhaben: true,
            onTap: () {
              onSchliessen();
              a.oeffnen();
            },
          ),
          const SizedBox(width: ErrySpace.x1),
          ErryKnopf(
            key: const ValueKey('vorschau:schliessen'),
            icon: LucideIcons300.x,
            hinweis: 'Schließen',
            onTap: onSchliessen,
          ),
        ],
      ),
    );
    return Focus(
      focusNode: _fokus,
      autofocus: true,
      onKeyEvent: (_, e) {
        if (e is KeyDownEvent &&
            (e.logicalKey == LogicalKeyboardKey.escape ||
                e.logicalKey == LogicalKeyboardKey.space)) {
          onSchliessen();
          return KeyEventResult.handled;
        }
        return KeyEventResult.ignored;
      },
      child: Stack(
        children: [
          Positioned.fill(
            child: GestureDetector(
              onTap: onSchliessen,
              child: ErrySchleier(farbe: c.schleier),
            ),
          ),
          Center(
            child: ErryAufgleiten(
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  maxWidth: a.art == AnsichtArt.link
                      ? math.min(
                          ErrySize.vorschauLink,
                          groesse.width * ErrySize.vorschauAnteil,
                        )
                      : groesse.width * ErrySize.vorschauAnteil,
                  maxHeight: groesse.height * ErrySize.vorschauAnteil,
                ),
                child: ErryGlass(
                  strength: GlassStrength.stark,
                  child: Column(
                    key: const ValueKey('vorschau'),
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      kopf,
                      const ErryHairline(),
                      Flexible(
                        child: _Inhalt(daten: daten, ansicht: a),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Inhalt extends StatelessWidget {
  const _Inhalt({required this.daten, required this.ansicht});

  final ErryDaten daten;
  final Ansicht ansicht;

  @override
  Widget build(BuildContext context) {
    final c = ErryTheme.of(context);
    final a = ansicht;
    final d = a.datei;
    Widget hinweis(String text) => Padding(
      padding: const EdgeInsets.all(ErrySpace.x6),
      child: Text(
        text,
        textAlign: TextAlign.center,
        style: ErryText.oberflaeche.copyWith(color: c.text3),
      ),
    );
    switch (a.art) {
      case AnsichtArt.bild:
        if (d == null) return hinweis('Kein Bild');
        return FutureBuilder<File?>(
          future: daten.dateiLokal(d),
          builder: (context, s) {
            final f = s.data;
            if (f == null) return const SizedBox(width: 320, height: 240);
            return InteractiveViewer(
              maxScale: 8,
              child: Image.file(f, fit: BoxFit.contain),
            );
          },
        );
      case AnsichtArt.pdf:
        if (d == null) return hinweis('Keine Datei');
        return FutureBuilder<(File?, bool)>(
          future: () async {
            final f = await daten.dateiLokal(d);
            return (f, await PdfQuelle.vorbereiten());
          }(),
          builder: (context, s) {
            final (f, bereit) = s.data ?? (null, false);
            if (f == null || !bereit) {
              return s.hasData
                  ? hinweis('PDF lässt sich hier nicht zeigen')
                  : const SizedBox(width: 320, height: 240);
            }
            return PdfDocumentViewBuilder.file(
              f.path,
              builder: (context, doc) {
                if (doc == null) return const SizedBox(width: 320, height: 240);
                return ListView.separated(
                  padding: const EdgeInsets.all(ErrySpace.x4),
                  itemCount: doc.pages.length,
                  separatorBuilder: (_, _) =>
                      const SizedBox(height: ErrySpace.x4),
                  itemBuilder: (context, i) => AspectRatio(
                    aspectRatio: doc.pages[i].width / doc.pages[i].height,
                    child: PdfPageView(
                      document: doc,
                      pageNumber: i + 1,
                      backgroundColor: const Color(0xFFFFFFFF),
                    ),
                  ),
                );
              },
            );
          },
        );
      case AnsichtArt.datei:
        if (d == null) return hinweis('Keine Datei');
        return FutureBuilder<Uint8List?>(
          future: DateiDienst(daten).vorschauGross(d),
          builder: (context, s) {
            final v = s.data;
            if (v == null) {
              return s.connectionState == ConnectionState.done
                  ? hinweis(
                      'Für diese Datei gibt es keine Vorschau.\n${a.name}',
                    )
                  : const SizedBox(width: 320, height: 240);
            }
            return Padding(
              padding: const EdgeInsets.all(ErrySpace.x4),
              child: Image.memory(v, fit: BoxFit.contain),
            );
          },
        );
      case AnsichtArt.link:
        return SingleChildScrollView(
          padding: const EdgeInsets.all(ErrySpace.x4),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              if (d != null)
                FutureBuilder<File?>(
                  future: daten.dateiLokal(d),
                  builder: (context, s) {
                    final f = s.data;
                    if (f == null) return const SizedBox();
                    return Padding(
                      padding: const EdgeInsets.only(bottom: ErrySpace.x4),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(ErryRadius.s),
                        child: Image.file(f, fit: BoxFit.contain),
                      ),
                    );
                  },
                ),
              if (a.titel.isNotEmpty)
                Text(
                  a.titel,
                  style: ErryText.oberflaecheAktiv.copyWith(color: c.text1),
                ),
              if (a.beschreibung.isNotEmpty) ...[
                const SizedBox(height: ErrySpace.x2),
                Text(
                  a.beschreibung,
                  style: ErryText.oberflaeche.copyWith(color: c.text2),
                ),
              ],
              const SizedBox(height: ErrySpace.x2),
              Text(
                a.link?.toString() ?? a.name,
                style: ErryText.klein.copyWith(color: c.text3),
              ),
            ],
          ),
        );
    }
  }
}
