import 'dart:io';

import 'package:_discoveryapis_commons/_discoveryapis_commons.dart'
    show ApiRequestErrorDetail;
import 'package:erry_data/erry_data.dart';
import 'package:erry_drive/erry_drive.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:googleapis/drive/v3.dart' as drive;

void main() {
  test('offline wird zu „Ablage nicht erreichbar“ – Änderungen warten', () {
    expect(
      () => driveAufruf<void>(() => throw const SocketException('weg')),
      throwsA(isA<AblageNichtErreichbar>()),
    );
  });

  test('401 heißt neu anmelden', () {
    expect(
      () => driveAufruf<void>(
        () => throw drive.DetailedApiRequestError(401, 'nope'),
      ),
      throwsA(isA<AnmeldungAbgelaufen>()),
    );
  });

  test('Drive voll wird erkannt', () {
    expect(
      () => driveAufruf<void>(
        () => throw drive.DetailedApiRequestError(
          403,
          'voll',
          errors: [ApiRequestErrorDetail(reason: 'storageQuotaExceeded')],
        ),
      ),
      throwsA(isA<DriveVoll>()),
    );
  });

  test('Serverfehler und Drosselung: später nochmal, wie offline', () {
    for (final e in [
      drive.DetailedApiRequestError(503, 'kaputt'),
      drive.DetailedApiRequestError(
        403,
        'zu schnell',
        errors: [ApiRequestErrorDetail(reason: 'userRateLimitExceeded')],
      ),
    ]) {
      expect(
        () => driveAufruf<void>(() => throw e),
        throwsA(isA<DriveOffline>()),
      );
    }
  });

  test('Meldungen sind verständlich', () {
    expect(const DriveVoll().meldung, contains('voll'));
    expect(const AnmeldungAbgelaufen().meldung, contains('neu an'));
  });
}
