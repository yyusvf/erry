import 'package:erry_data/erry_data.dart';
import 'package:flutter/widgets.dart';

import 'dienste.dart';
import 'navigation.dart';

/// Stellt Dienste und Navigation im Widget-Baum bereit.
class Umgebung extends InheritedNotifier<Navigation> {
  const Umgebung({
    required this.dienste,
    required Navigation navigation,
    required super.child,
    super.key,
  }) : super(notifier: navigation);

  final Dienste dienste;

  static Umgebung _von(BuildContext c) =>
      c.dependOnInheritedWidgetOfExactType<Umgebung>()!;

  static Dienste dienste_(BuildContext c) => _von(c).dienste;
  static Navigation nav(BuildContext c) => _von(c).notifier!;
  static ErryDaten daten(BuildContext c) => _von(c).dienste.daten;
}
