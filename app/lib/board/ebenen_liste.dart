import 'package:erry_board/erry_board.dart';
import 'package:erry_core/erry_core.dart';
import 'package:erry_ui/erry_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:lucide_icons_flutter/lucide_icons_300.dart';

/// Ebenen-Liste im Einstellungs-Panel, solange nichts ausgewählt ist
/// (PHASE-4.md, Schritt 5): oberste Ebene oben, per Ziehen umsortieren,
/// ein-/ausblenden, sperren; darunter Name und Deckkraft der gewählten
/// Ebene, neue Ebene, Ebene löschen.
class EbenenListe extends StatelessWidget {
  const EbenenListe({
    required this.ebenen,
    required this.aktiv,
    required this.onWahl,
    required this.onAendern,
    required this.onNeu,
    required this.onLoeschen,
    required this.onSortieren,
    super.key,
  });

  /// Von unten nach oben.
  final List<BoardElement> ebenen;
  final String aktiv;
  final ValueChanged<String> onWahl;
  final void Function(String id, String name, Map<String, Object?> felder)
  onAendern;
  final VoidCallback onNeu;
  final ValueChanged<String> onLoeschen;

  /// Neue Reihenfolge von unten nach oben.
  final ValueChanged<List<String>> onSortieren;

  static bool sichtbar(BoardElement e) => e.stil['sichtbar'] != false;
  static bool gesperrt(BoardElement e) => e.stil['gesperrt'] == true;

  @override
  Widget build(BuildContext context) {
    final c = ErryTheme.of(context);
    final oben = ebenen.reversed.toList();
    final gewaehlt =
        ebenen.where((e) => e.id == aktiv).firstOrNull ?? ebenen.first;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ReorderableList(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: oben.length,
          onReorderItem: (alt, neu) {
            final liste = [...oben];
            final e = liste.removeAt(alt);
            liste.insert(neu, e);
            onSortieren([for (final x in liste.reversed) x.id]);
          },
          itemBuilder: (context, i) {
            final e = oben[i];
            return Padding(
              key: ValueKey(e.id),
              padding: const EdgeInsets.only(bottom: ErrySpace.x1),
              child: Row(
                children: [
                  ReorderableDragStartListener(
                    index: i,
                    child: SizedBox(
                      width: ErrySpace.x6,
                      height: ErryPanel.zeile,
                      child: Icon(
                        LucideIcons300.gripVertical,
                        size: 14,
                        color: c.text3,
                      ),
                    ),
                  ),
                  ErryKnopf(
                    icon: sichtbar(e)
                        ? LucideIcons300.eye
                        : LucideIcons300.eyeOff,
                    hoehe: ErryPanel.zeile,
                    hinweis: 'sichtbar:${e.inhalt}',
                    onTap: () => onAendern(
                      e.id,
                      sichtbar(e) ? 'Ebene ausblenden' : 'Ebene einblenden',
                      {'s.sichtbar': sichtbar(e) ? false : null},
                    ),
                  ),
                  ErryKnopf(
                    icon: gesperrt(e)
                        ? LucideIcons300.lock
                        : LucideIcons300.lockOpen,
                    hoehe: ErryPanel.zeile,
                    hinweis: 'gesperrt:${e.inhalt}',
                    onTap: () => onAendern(
                      e.id,
                      gesperrt(e) ? 'Ebene entsperren' : 'Ebene sperren',
                      {'s.gesperrt': gesperrt(e) ? null : true},
                    ),
                  ),
                  const SizedBox(width: ErrySpace.x1),
                  Expanded(
                    child: ErryKnopf(
                      label: e.inhalt.isEmpty ? 'Ebene' : e.inhalt,
                      aktiv: e.id == gewaehlt.id,
                      linksbuendig: true,
                      hoehe: ErryPanel.zeile,
                      hinweis: 'ebene:${e.inhalt}',
                      onTap: () => onWahl(e.id),
                    ),
                  ),
                ],
              ),
            );
          },
        ),
        const SizedBox(height: ErryPanel.zeilenAbstand),
        ErryPanelZeile(
          'Name',
          ErryTextFeld(
            key: ValueKey('name:${gewaehlt.id}'),
            wert: gewaehlt.inhalt,
            hinweis: 'ebenenname',
            onFertig: (t) => onAendern(gewaehlt.id, 'Ebene umbenennen', {
              'inhalt': t.isEmpty ? 'Ebene' : t,
            }),
          ),
        ),
        const SizedBox(height: ErryPanel.zeilenAbstand),
        ErryPanelZeile(
          'Deckkraft',
          ErryZahlFeld(
            key: ValueKey('deckkraft:${gewaehlt.id}'),
            wert: ((gewaehlt.stil['deckkraft'] as num?)?.toDouble() ?? 1) * 100,
            einheit: '%',
            min: 0,
            max: 100,
            hinweis: 'ebenendeckkraft',
            onFertig: (v) => onAendern(gewaehlt.id, 'Deckkraft der Ebene', {
              's.deckkraft': v >= 100 ? null : v / 100,
            }),
          ),
        ),
        const SizedBox(height: ErryPanel.zeilenAbstand),
        Row(
          children: [
            Expanded(
              child: ErryKnopf(
                icon: LucideIcons300.plus,
                label: 'Neue Ebene',
                hoehe: ErryPanel.zeile,
                hinweis: 'neue-ebene',
                onTap: onNeu,
              ),
            ),
            // Die Grundebene bleibt immer.
            if (ebenen.length > 1 &&
                gewaehlt.id != Szene.grundebene(gewaehlt.seiteId)) ...[
              const SizedBox(width: ErrySpace.x2),
              ErryKnopf(
                icon: LucideIcons300.trash2,
                hoehe: ErryPanel.zeile,
                hinweis: 'ebene-loeschen',
                onTap: () => onLoeschen(gewaehlt.id),
              ),
            ],
          ],
        ),
      ],
    );
  }
}
