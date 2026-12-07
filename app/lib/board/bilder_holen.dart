import 'dart:async';
import 'dart:io' show File, FileSystemEntity, Platform;
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:file_selector/file_selector.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:super_clipboard/super_clipboard.dart';

import 'link_angaben.dart';

/// Eine Datei, wie sie von außen kommt: Bytes und Dateiname.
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

/// Was Drag & Drop annehmen soll: Bilder, PDFs, beliebige Dateien
/// (PHASE-3.md, Schritt 1) und Links aus dem Browser (Schritt 2).
final List<DataFormat> dateiFormate = [
  for (final (f, _) in _formate) f,
  Formats.fileUri,
  Formats.uri,
];

/// Was ein abgelegtes Element bringt: ein Bild oder PDF ([RohDatei]),
/// sonst einen Web-Link ([Uri]), sonst eine andere Datei ([RohDatei]).
Future<Object?> ablageAus(DataReader leser) async {
  final bekannt = await _bekannteDateiAus(leser);
  if (bekannt != null) return bekannt;
  if (leser.canProvide(Formats.uri)) {
    final benannt = await _wert(leser, Formats.uri);
    final link = benannt == null
        ? null
        : LinkAngaben.linkAus(benannt.uri.toString());
    if (link != null) return link;
  }
  return dateiAus(leser);
}

/// Liest die Datei eines Eintrags der Zwischenablage oder eines abgelegten
/// Elements (Finder, Explorer, Browser): erst Bilder und PDFs, dann jede
/// andere Datei (ohne Ordner).
Future<RohDatei?> dateiAus(DataReader leser) async {
  final bekannt = await _bekannteDateiAus(leser);
  if (bekannt != null) return bekannt;
  if (!leser.canProvide(Formats.fileUri)) return null;
  final uri = await _wert(leser, Formats.fileUri);
  if (uri == null || !uri.isScheme('file')) return null;
  try {
    final pfad = uri.toFilePath();
    if (!FileSystemEntity.isFileSync(pfad)) return null;
    final name = uri.pathSegments.lastWhere(
      (s) => s.isNotEmpty,
      orElse: () => 'Datei',
    );
    return RohDatei(await File(pfad).readAsBytes(), name);
  } on Object {
    return null;
  }
}

Future<T?> _wert<T extends Object>(DataReader leser, ValueFormat<T> f) {
  final fertig = Completer<T?>();
  final fortschritt = leser.getValue<T>(
    f,
    (wert) {
      if (!fertig.isCompleted) fertig.complete(wert);
    },
    onError: (_) {
      if (!fertig.isCompleted) fertig.complete(null);
    },
  );
  if (fortschritt == null) return Future.value();
  return fertig.future;
}

Future<RohDatei?> _bekannteDateiAus(DataReader leser) async {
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

/// Dateien aus der Zwischenablage des Systems (⌘V); leer, wenn keine
/// darin sind. [textVorrang] (Text-Seiten): Liegt auch Text darin, gilt
/// der Text, außer es sind kopierte Dateien (Finder legt dazu den Namen als
/// Text ab). Word und Pages legen kopiertem Text nämlich ein Bild bei.
Future<List<RohDatei>> dateienAusZwischenablage({
  bool textVorrang = false,
}) async {
  try {
    final ablage = SystemClipboard.instance;
    if (ablage == null) return const [];
    final leser = await ablage.read();
    if (textVorrang &&
        leser.items.any((e) => e.canProvide(Formats.plainText)) &&
        !leser.items.any((e) => e.canProvide(Formats.fileUri))) {
      return const [];
    }
    return [for (final eintrag in leser.items) ?await dateiAus(eintrag)];
  } on Object {
    return const [];
  }
}

/// Auswahl-Dialog für Dateien jeder Art (Bilder, PDFs und alles andere).
Future<List<RohDatei>> dateienAuswaehlen() async {
  final dateien = await openFiles();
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

/// Endung eines Bildes nach seinen ersten Bytes (Vorschaubilder aus dem
/// Netz haben oft keine oder eine falsche); im Zweifel „jpg“.
String bildEndung(Uint8List b) {
  bool beginnt(List<int> k, [int ab = 0]) =>
      b.length >= ab + k.length &&
      [for (var i = 0; i < k.length; i++) b[ab + i] == k[i]].every((x) => x);
  if (beginnt(const [0x89, 0x50, 0x4E, 0x47])) return 'png';
  if (beginnt(const [0x47, 0x49, 0x46])) return 'gif';
  if (beginnt(const [0x52, 0x49, 0x46, 0x46]) &&
      beginnt(const [0x57, 0x45, 0x42, 0x50], 8)) {
    return 'webp';
  }
  return 'jpg';
}
