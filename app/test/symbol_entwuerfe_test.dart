// Werkzeug, kein Test: rendert Entwürfe für das App-Symbol nach
// build/symbol/. Start: ERRY_SYMBOL=1 flutter test test/symbol_entwuerfe_test.dart
import 'dart:io';
import 'dart:ui' as ui;

import 'package:erry_ui/erry_ui.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

const _c = ErryColors.light;

/// macOS-Raster: 824er Fläche mittig in 1024, Ecken als Superellipse.
/// [voll]: randlos über die ganzen 1024 (iPhone rundet selbst ab).
Widget _kachel(
  Widget inhalt, {
  Color? farbe,
  Gradient? verlauf,
  bool voll = false,
}) => voll
    ? Container(
        width: 1024,
        height: 1024,
        decoration: BoxDecoration(color: farbe, gradient: verlauf),
        child: Center(child: SizedBox(width: 824, height: 824, child: inhalt)),
      )
    : Center(
        child: Container(
          width: 824,
          height: 824,
          decoration: ShapeDecoration(
            color: farbe,
            gradient: verlauf,
            shape: const RoundedSuperellipseBorder(
              borderRadius: BorderRadius.all(Radius.circular(185)),
            ),
            shadows: const [
              BoxShadow(
                color: Color(0x33000000),
                blurRadius: 24,
                offset: Offset(0, 10),
              ),
            ],
          ),
          child: ClipRSuperellipse(
            borderRadius: const BorderRadius.all(Radius.circular(185)),
            child: inhalt,
          ),
        ),
      );

Widget _karte({required double w, required double h, Widget? kind}) =>
    Container(
      width: w,
      height: h,
      decoration: BoxDecoration(
        color: _c.karte,
        borderRadius: BorderRadius.circular(56),
        border: Border.all(color: const Color(0x14000000), width: 2),
        boxShadow: const [
          BoxShadow(
            color: Color(0x1F000000),
            blurRadius: 40,
            offset: Offset(0, 16),
          ),
        ],
      ),
      child: kind,
    );

Widget _linie(double w) => Container(
  width: w,
  height: 26,
  decoration: BoxDecoration(
    color: _c.hover.withValues(alpha: 0.12),
    borderRadius: BorderRadius.circular(13),
  ),
);

Widget _karten({bool voll = false}) => _kachel(
  voll: voll,
  verlauf: const LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [Color(0xFFF4F4F6), Color(0xFFE4E4E8)],
  ),
  Stack(
    alignment: Alignment.center,
    children: [
      Transform.translate(
        offset: const Offset(70, -70),
        child: Transform.rotate(angle: 0.10, child: _karte(w: 430, h: 500)),
      ),
      Transform.translate(
        offset: const Offset(-40, 40),
        child: _karte(
          w: 430,
          h: 500,
          kind: Padding(
            padding: const EdgeInsets.all(64),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 64,
                  height: 64,
                  decoration: BoxDecoration(
                    color: ProjektFarbe.ton.farbe,
                    borderRadius: BorderRadius.circular(16),
                  ),
                ),
                const SizedBox(height: 56),
                _linie(300),
                const SizedBox(height: 32),
                _linie(240),
                const SizedBox(height: 32),
                _linie(270),
              ],
            ),
          ),
        ),
      ),
    ],
  ),
);

final _entwuerfe = <String, Widget>{
  // A: Karten wie auf dem Board, vorne eine Seite mit Projekt-Punkt.
  'A_karten': _karten(),
  'A_karten_voll': _karten(voll: true),
  // B: kleines „e“ in Inter, dunkel, mit Projekt-Punkt.
  'B_e': _kachel(
    farbe: _c.text1,
    Stack(
      children: [
        Center(
          child: Transform.translate(
            offset: const Offset(-10, -30),
            child: Text(
              'e',
              style: ErryText.projekttitel.copyWith(
                fontSize: 640,
                height: 1,
                color: const Color(0xFFFAFAF9),
                letterSpacing: 0,
              ),
            ),
          ),
        ),
        Positioned(
          right: 150,
          bottom: 190,
          child: Container(
            width: 92,
            height: 92,
            decoration: BoxDecoration(
              color: ProjektFarbe.ton.farbe,
              borderRadius: BorderRadius.circular(22),
            ),
          ),
        ),
      ],
    ),
  ),
  // C: vier Projekt-Punkte wie in der Seitenleiste.
  'C_punkte': _kachel(
    farbe: _c.flaeche,
    Center(
      child: SizedBox(
        width: 420,
        height: 420,
        child: GridView.count(
          crossAxisCount: 2,
          mainAxisSpacing: 60,
          crossAxisSpacing: 60,
          physics: const NeverScrollableScrollPhysics(),
          children: [
            for (final f in [
              ProjektFarbe.ton,
              ProjektFarbe.salbei,
              ProjektFarbe.petrol,
              ProjektFarbe.sand,
            ])
              Container(
                decoration: BoxDecoration(
                  color: f.farbe,
                  borderRadius: BorderRadius.circular(48),
                ),
              ),
          ],
        ),
      ),
    ),
  ),
};

void main() {
  for (final e in _entwuerfe.entries) {
    testWidgets(
      'Symbol ${e.key}',
      skip: !Platform.environment.containsKey('ERRY_SYMBOL'),
      (t) async {
        t.view.physicalSize = const Size(1024, 1024);
        t.view.devicePixelRatio = 1;
        addTearDown(t.view.reset);
        final k = GlobalKey();
        await t.pumpWidget(
          Directionality(
            textDirection: TextDirection.ltr,
            child: RepaintBoundary(key: k, child: e.value),
          ),
        );
        final rb =
            k.currentContext!.findRenderObject()! as RenderRepaintBoundary;
        final png = (await t.runAsync(() async {
          final img = await rb.toImage();
          final d = await img.toByteData(format: ui.ImageByteFormat.png);
          return d!.buffer.asUint8List();
        }))!;
        File('build/symbol/${e.key}.png')
          ..createSync(recursive: true)
          ..writeAsBytesSync(png);
      },
    );
  }
}
