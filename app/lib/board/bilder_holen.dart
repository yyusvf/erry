import 'dart:async';
import 'dart:io' show Platform;
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:file_selector/file_selector.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:super_clipboard/super_clipboard.dart';

/// Ein Bild, wie es von außen kommt: Bytes und Dateiname.
@immutable
class RohDatei {
  const RohDatei(this.inhalt, this.name);

  final Uint8List inhalt;
  final String name;

  String get endung {
    final i = name.lastIndexOf('.');
    return i < 0 ? '' : name.substring(i + 1).toLowerCase();
  }
}

/// Ein Bild, bereit fürs Board: lesbares Format, Größe in Pixeln.
@immutable
class FertigesBild {
  const FertigesBild({
    required this.inhalt,
    required this.endung,
    required this.name,
    required this.breite,
    required this.hoehe,
    this.original,
  });

  final Uint8List inhalt;
  final String endung;

  /// Ursprünglicher Dateiname (für die Suche nach Dateinamen).
  final String name;
  final int breite;
  final int hoehe;

  /// HEIC/TIFF-Original, wenn [inhalt] eine JPEG-Kopie ist.
  final RohDatei? original;
}

/// Formate, in denen Bilder aus Zwischenablage oder Drag & Drop kommen, in
/// der bevorzugten Reihenfolge (PNG zuerst: Bildschirmfotos ohne Verlust).
const _formate = <(SimpleFileFormat, String)>[
  // PDF zuerst: Wer ein PDF kopiert, bekommt oft auch ein Vorschaubild mit.
  (Formats.pdf, 'pdf'),
  (Formats.png, 'png'),
  (Formats.jpeg, 'jpg'),
  (Formats.heic, 'heic'),
  (Formats.heif, 'heif'),
  (Formats.webp, 'webp'),
  (Formats.gif, 'gif'),
  (Formats.tiff, 'tiff'),
  (Formats.bmp, 'bmp'),
];

/// Was Drag & Drop annehmen soll (Bilder und PDFs).
final List<DataFormat> dateiFormate = [for (final (f, _) in _formate) f];

/// Liest das Bild oder PDF eines Eintrags der Zwischenablage oder eines
/// abgelegten Elements (Finder, Explorer, Browser).
Future<RohDatei?> dateiAus(DataReader leser) async {
  for (final (format, endung) in _formate) {
    if (!leser.canProvide(format)) continue;
    final fertig = Completer<RohDatei?>();
    final fortschritt = leser.getFile(
      format,
      (datei) async {
        try {
          final inhalt = await datei.readAll();
          var name = datei.fileName ?? await leser.getSuggestedName() ?? '';
          if (!name.contains('.')) {
            name = '${name.isEmpty ? 'Bild' : name}.$endung';
          }
          fertig.complete(RohDatei(inhalt, name));
        } on Object {
          fertig.complete(null);
        }
      },
      onError: (_) {
        if (!fertig.isCompleted) fertig.complete(null);
      },
    );
    if (fortschritt == null) continue;
    final b = await fertig.future;
    if (b != null) return b;
  }
  return null;
}

/// Bilder und PDFs aus der Zwischenablage des Systems (⌘V); leer, wenn
/// keine darin sind.
Future<List<RohDatei>> dateienAusZwischenablage() async {
  final ablage = SystemClipboard.instance;
  if (ablage == null) return const [];
  try {
    final leser = await ablage.read();
    return [for (final eintrag in leser.items) ?await dateiAus(eintrag)];
  } on Object {
    return const [];
  }
}

/// Auswahl-Dialog für Bilder und PDFs.
Future<List<RohDatei>> dateienAuswaehlen() async {
  const gruppe = XTypeGroup(
    label: 'Bilder und PDFs',
    extensions: [
      'pdf',
      'png',
      'jpg',
      'jpeg',
      'heic',
      'heif',
      'webp',
      'gif',
      'tif',
      'tiff',
      'bmp',
    ],
    uniformTypeIdentifiers: ['public.image', 'com.adobe.pdf'],
  );
  final dateien = await openFiles(acceptedTypeGroups: [gruppe]);
  return [for (final d in dateien) RohDatei(await d.readAsBytes(), d.name)];
}

const _bildwandler = MethodChannel('erry/bilder');

/// Macht ein Bild fürs Board fertig: HEIC und TIFF bekommen eine JPEG-Kopie
/// (Mac, iPhone; Windows kann sie nicht lesen), dann wird die Größe
/// bestimmt. Null, wenn es kein lesbares Bild ist.
Future<FertigesBild?> bildVorbereiten(RohDatei roh) async {
  var inhalt = roh.inhalt;
  var endung = roh.endung;
  RohDatei? original;
  const fremd = {'heic', 'heif', 'tif', 'tiff'};
  if (fremd.contains(endung) && (Platform.isMacOS || Platform.isIOS)) {
    try {
      final jpeg = await _bildwandler.invokeMethod<Uint8List>('jpeg', inhalt);
      if (jpeg != null) {
        original = roh;
        inhalt = jpeg;
        endung = 'jpg';
      }
    } on Object {
      // Ohne Umwandlung weiter; vielleicht kann Flutter es doch lesen.
    }
  }
  final masse = await _masse(inhalt);
  if (masse == null) return null;
  return FertigesBild(
    inhalt: inhalt,
    endung: endung.isEmpty ? 'png' : endung,
    name: roh.name,
    breite: masse.$1,
    hoehe: masse.$2,
    original: original,
  );
}

/// Pixelgröße wie angezeigt (mit eingerechneter Ausrichtung): klein
/// dekodieren und das Seitenverhältnis hochrechnen.
Future<(int, int)?> _masse(Uint8List inhalt) async {
  try {
    final puffer = await ui.ImmutableBuffer.fromUint8List(inhalt);
    final beschreibung = await ui.ImageDescriptor.encoded(puffer);
    final b = beschreibung.width;
    final h = beschreibung.height;
    beschreibung.dispose();
    final codec = await ui.instantiateImageCodecWithSize(
      await ui.ImmutableBuffer.fromUint8List(inhalt),
      getTargetSize: (bb, hh) =>
          ui.TargetImageSize(width: math.min(bb, 64), height: null),
    );
    final klein = (await codec.getNextFrame()).image;
    codec.dispose();
    final hochkant = klein.height > klein.width;
    klein.dispose();
    final lang = math.max(b, h);
    final kurz = math.min(b, h);
    return hochkant ? (kurz, lang) : (lang, kurz);
  } on Object {
    return null;
  }
}
