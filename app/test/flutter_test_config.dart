import 'dart:async';
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

/// Lädt die echte Inter und die Lucide-Icons für alle Tests, damit
/// Textbreiten und Bilder wie in der App sind (statt der Test-Ersatzschrift).
Future<void> testExecutable(FutureOr<void> Function() testMain) async {
  TestWidgetsFlutterBinding.ensureInitialized();
  final inter = FontLoader('packages/erry_ui/Inter')
    ..addFont(
      File('../packages/erry_ui/fonts/InterVariable.ttf')
          .readAsBytes()
          .then((b) => ByteData.sublistView(b)),
    );
  final icons = FontLoader('packages/lucide_icons_flutter/Lucide300')
    ..addFont(
      rootBundle.load(
        'packages/lucide_icons_flutter/assets/build_font/LucideVariable-w300.ttf',
      ),
    );
  await Future.wait([inter.load(), icons.load()]);
  await testMain();
}
