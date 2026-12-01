import 'dart:io';
import 'dart:ui' as ui;

import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:erry/beispiel.dart';
import 'package:erry/dienste.dart';
import 'package:erry/main.dart';
import 'package:erry/navigation.dart';
import 'package:erry_data/erry_data.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

import 'rahmen_test.dart' show warten;

/// iPhone-Fassung (PHASE-1.md, Schritt 9) im Test, mit Bildern in
/// build/bilder/iphone_*.png.
void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;

  testWidgets('iPhone: Tabs, Projekt, Text-Seite, Suche', (t) async {
    // iPhone 16: 393 × 852 Punkte, Notch oben, Home-Leiste unten.
    t.view.physicalSize = const Size(1179, 2556);
    t.view.devicePixelRatio = 3;
    t.view.padding = const FakeViewPadding(top: 59 * 3, bottom: 34 * 3);
    addTearDown(t.view.reset);
    debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
    final daten = (await t.runAsync(
      () => ErryDaten.oeffnen(ErryDatenbank(NativeDatabase.memory())),
    ))!;
    await t.runAsync(() => beispielDatenAnlegen(daten, DateTime.now()));
    final dienste = Dienste.ohneGoogle(daten);
    final nav = Navigation(dienste);
    final k = GlobalKey();
    final ordner = Directory('build/bilder')..createSync(recursive: true);
    Future<void> bild(String name) async {
      final rb = k.currentContext!.findRenderObject()! as RenderRepaintBoundary;
      final png = (await t.runAsync(() async {
        final img = await rb.toImage(pixelRatio: 3);
        final d = await img.toByteData(format: ui.ImageByteFormat.png);
        return d!.buffer.asUint8List();
      }))!;
      File('${ordner.path}/iphone_$name.png').writeAsBytesSync(png);
    }

    await t.pumpWidget(
      RepaintBoundary(
        key: k,
        child: ErryApp(
          dienste: dienste,
          navigation: nav,
          modus: Brightness.light,
        ),
      ),
    );
    await warten(t);
    await warten(t);
    expect(find.byKey(const ValueKey('tab:Heute')), findsOneWidget);
    expect(find.text('Überfällig'), findsOneWidget);
    await bild('heute');

    await t.tap(find.byKey(const ValueKey('tab:Projekte')));
    await warten(t);
    await warten(t);
    expect(find.byKey(const ValueKey('projekt:Entwerfen 3')), findsOneWidget);
    await bild('projekte');

    await t.tap(find.byKey(const ValueKey('projekt:Entwerfen 3')));
    await warten(t);
    await warten(t);
    expect(find.byKey(const ValueKey('knopf:zurück')), findsOneWidget);
    await bild('projekt');

    await t.ensureVisible(find.byKey(const ValueKey('seite:Recherche')));
    await warten(t);
    await bild('projekt_unten');
    await t.tap(find.byKey(const ValueKey('seite:Recherche')));
    await warten(t);
    await warten(t);
    await warten(t);
    expect(find.byKey(const ValueKey('text-editor')), findsOneWidget);
    await bild('text');

    await t.tap(find.byKey(const ValueKey('knopf:zurück')));
    await warten(t);
    expect((nav.ziel as ZielProjekt).seiteId, isNull);

    await t.tap(find.byKey(const ValueKey('tab:Suche')));
    await warten(t);
    await t.enterText(find.byKey(const ValueKey('feld:Suche')), 'tauwasser');
    await warten(t);
    await warten(t);
    await warten(t);
    expect(find.byKey(const ValueKey('treffer:Vorlesung 3')), findsOneWidget);
    await bild('suche');

    await t.tap(find.byKey(const ValueKey('treffer:Vorlesung 3')));
    await warten(t);
    await warten(t);
    expect(nav.ziel, isA<ZielProjekt>());
    expect(find.byKey(const ValueKey('knopf:zurück')), findsOneWidget);

    expect(t.takeException(), isNull);
    await t.pumpWidget(const SizedBox());
    await t.pump(const Duration(seconds: 1));
    debugDefaultTargetPlatformOverride = null;
  });
}
