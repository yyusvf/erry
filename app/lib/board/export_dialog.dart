import 'dart:io';

import 'package:erry_board/erry_board.dart';
import 'package:erry_core/erry_core.dart';
import 'package:erry_ui/erry_ui.dart';
import 'package:file_selector/file_selector.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import 'export.dart';

/// Wahl beim Bild-Export: Format und Auflösung.
typedef BildWahl = ({bool jpg, double dpi});

/// Name eines Rahmens für Dateinamen und Anzeige.
String rahmenName(BoardElement r) {
  final n = r.inhalt.trim().isNotEmpty
      ? r.inhalt.trim()
      : (r.papierFormat ?? 'Rahmen');
  return n.replaceAll(RegExp(r'[/\\:*?"<>|]'), '-');
}

/// Fragt nach Format (PNG, JPG) und Auflösung für den Bild-Export.
Future<BildWahl?> bildExportFragen(BuildContext context, BoardElement r) =>
    erryDialogZeigen<BildWahl>(
      context,
      titel: '„${rahmenName(r)}“ als Bild',
      inhalt: (ctx, schliessen) => _BildWahl(rahmen: r, schliessen: schliessen),
    );

class _BildWahl extends StatefulWidget {
  const _BildWahl({required this.rahmen, required this.schliessen});

  final BoardElement rahmen;
  final void Function([BildWahl?]) schliessen;

  @override
  State<_BildWahl> createState() => _BildWahlState();
}

class _BildWahlState extends State<_BildWahl> {
  var _jpg = false;
  var _dpi = 150.0;

  @override
  Widget build(BuildContext context) {
    final c = ErryTheme.of(context);
    final px = RahmenExport.pixelFuer(widget.rahmen.rechteck.size, _dpi);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        ErryPanelZeile(
          'Format',
          ErryWahl<bool>(
            wert: _jpg,
            optionen: const [
              ErryOption(false, text: 'PNG', hinweis: 'png'),
              ErryOption(true, text: 'JPG', hinweis: 'jpg'),
            ],
            onWahl: (v) => setState(() => _jpg = v),
          ),
        ),
        const SizedBox(height: ErryPanel.zeilenAbstand),
        ErryPanelZeile(
          'Auflösung',
          ErryWahl<double>(
            wert: _dpi,
            optionen: const [
              ErryOption(72.0, text: '72 dpi', hinweis: 'dpi:72'),
              ErryOption(150.0, text: '150 dpi', hinweis: 'dpi:150'),
              ErryOption(300.0, text: '300 dpi', hinweis: 'dpi:300'),
            ],
            onWahl: (v) => setState(() => _dpi = v),
          ),
        ),
        Padding(
          padding: const EdgeInsets.only(
            left: ErryPanel.bezeichnung,
            top: ErrySpace.x2,
          ),
          child: Text(
            '${px.width.toInt()} × ${px.height.toInt()} Pixel',
            style: ErryText.beschriftung.copyWith(color: c.text3),
          ),
        ),
        Padding(
          padding: const EdgeInsets.only(top: ErrySpace.x6),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              ErryKnopf(label: 'Abbrechen', onTap: widget.schliessen),
              const SizedBox(width: ErrySpace.x2),
              ErryKnopf(
                label: 'Sichern …',
                aktiv: true,
                onTap: () => widget.schliessen((jpg: _jpg, dpi: _dpi)),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

/// Fragt nach dem Speicherort, schreibt [erzeugen] dorthin und bietet an,
/// die Datei im Finder (Windows: Explorer) zu zeigen. Gibt den Pfad zurück.
Future<String?> exportSichern(
  BuildContext context, {
  required String name,
  required String endung,
  required Future<Uint8List?> Function() erzeugen,
}) async {
  final ort = await getSaveLocation(
    suggestedName: '$name.$endung',
    acceptedTypeGroups: [
      XTypeGroup(
        label: endung.toUpperCase(),
        extensions: [endung],
        uniformTypeIdentifiers: [
          switch (endung) {
            'pdf' => 'com.adobe.pdf',
            'jpg' => 'public.jpeg',
            _ => 'public.png',
          },
        ],
      ),
    ],
  );
  if (ort == null) return null;
  final bytes = await erzeugen();
  if (bytes == null) return null;
  await File(ort.path).writeAsBytes(bytes, flush: true);
  if (!context.mounted) return ort.path;
  await erryDialogZeigen<void>(
    context,
    titel: 'Exportiert',
    inhalt: (ctx, schliessen) => Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          ort.path.split(Platform.pathSeparator).last,
          style: ErryText.oberflaeche.copyWith(color: ErryTheme.of(ctx).text1),
        ),
        Padding(
          padding: const EdgeInsets.only(top: ErrySpace.x6),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              ErryKnopf(
                label: Platform.isMacOS
                    ? 'Im Finder zeigen'
                    : 'Im Ordner zeigen',
                onTap: () {
                  imOrdnerZeigen(ort.path);
                  schliessen();
                },
              ),
              const SizedBox(width: ErrySpace.x2),
              ErryKnopf(label: 'Fertig', aktiv: true, onTap: schliessen),
            ],
          ),
        ),
      ],
    ),
  );
  return ort.path;
}

/// Datei im Finder oder Explorer auswählen.
void imOrdnerZeigen(String pfad) {
  if (Platform.isMacOS) {
    const MethodChannel('erry/bilder')
        .invokeMethod<bool>('imFinderZeigen', pfad);
  } else if (Platform.isWindows) {
    Process.run('explorer', ['/select,', pfad]);
  }
}
