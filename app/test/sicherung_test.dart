import 'dart:io';

import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:erry/dienste.dart';
import 'package:erry/main.dart';
import 'package:erry/navigation.dart';
import 'package:erry/sicherung.dart';
import 'package:erry_data/erry_data.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

import 'rahmen_test.dart' show warten;

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;

  testWidgets('Papierkorb: jetzt sichern und einspielen', (t) async {
    t.view.physicalSize = const Size(2800, 1800);
    t.view.devicePixelRatio = 2;
    addTearDown(t.view.reset);
    debugDefaultTargetPlatformOverride = TargetPlatform.macOS;
    final ordner = Directory.systemTemp.createTempSync('erry_sicherung');
    addTearDown(() => ordner.deleteSync(recursive: true));
    final daten = (await t.runAsync(
      () => ErryDaten.oeffnen(ErryDatenbank(NativeDatabase.memory())),
    ))!;
    final dienste = Dienste.ohneGoogle(daten)
      ..sicherung = Sicherung(daten, ordner: () async => ordner);
    final nav = Navigation(dienste);
    await t.runAsync(() async {
      final b = await daten.neuerBereich('Uni');
      await daten.neuesProjekt(b.id, 'Entwerfen 3');
    });
    await t.pumpWidget(
      ErryApp(dienste: dienste, navigation: nav, modus: Brightness.light),
    );
    nav.papierkorb();
    await warten(t);
    await warten(t);
    expect(find.text('Sicherungen'), findsOneWidget);

    await t.tap(find.byKey(const ValueKey('knopf:Jetzt sichern')));
    for (var i = 0; i < 4; i++) {
      await warten(t);
    }
    expect(find.text('Gesichert.'), findsOneWidget);
    final name = Sicherung.dateiname(DateTime.now());
    expect(File('${ordner.path}/$name').existsSync(), isTrue);
    expect(find.text(name), findsOneWidget);

    await t.tap(find.byKey(ValueKey('knopf:Einspielen $name')));
    await warten(t);
    await t.tap(find.byKey(const ValueKey('knopf:Einspielen')));
    for (var i = 0; i < 4; i++) {
      await warten(t);
    }
    expect(find.textContaining('Eingespielt'), findsOneWidget);
    expect((await t.runAsync(() => daten.projekte().first))!.length, 1);
    expect(t.takeException(), isNull);
    await t.pumpWidget(const SizedBox());
    await t.pump(const Duration(seconds: 1));
    debugDefaultTargetPlatformOverride = null;
  });
}
