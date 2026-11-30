import 'dart:async';
import 'dart:io';

import 'package:flutter/services.dart';

/// Lädt die echte Inter für alle Tests, damit Textbreiten wie in der App sind
/// (statt der breiten Test-Ersatzschrift).
Future<void> testExecutable(FutureOr<void> Function() testMain) async {
  final loader = FontLoader('packages/erry_ui/Inter')
    ..addFont(
      File('../../packages/erry_ui/fonts/InterVariable.ttf')
          .readAsBytes()
          .then((b) => ByteData.sublistView(b)),
    );
  await loader.load();
  await testMain();
}
