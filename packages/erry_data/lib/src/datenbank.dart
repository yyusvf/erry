import 'package:drift/drift.dart';
import 'package:erry_core/erry_core.dart';

import 'tabellen.dart';

part 'datenbank.g.dart';

/// Die lokale Datenbank auf jedem Gerät (KONZEPT.md, Abschnitt 9).
///
/// Wird mit einem [QueryExecutor] geöffnet: in der App über drift_flutter,
/// in Tests im Speicher. Jede Schema-Änderung erhöht [schemaVersion] und
/// bekommt einen geprüften Migrationsschritt (siehe test/drift).
@DriftDatabase(tables: [Bereiche, Projekte, Seiten, Aufgaben, KalenderRegeln])
class ErryDatenbank extends _$ErryDatenbank {
  ErryDatenbank(super.e);

  @override
  int get schemaVersion => 1;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (m) => m.createAll(),
    onUpgrade: (m, von, bis) async {
      // Noch keine Schritte. Beispiel für später:
      // await stepByStep(from1To2: (m, schema) async { ... })(m, von, bis);
      throw StateError('Unbekannte Migration $von → $bis');
    },
  );
}
