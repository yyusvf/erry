import 'dart:ui' show Rect;

import 'package:super_native_extensions/raw_clipboard.dart' as raw;
import 'package:super_native_extensions/raw_drag_drop.dart' as raw;
import 'package:super_clipboard/super_clipboard_internal.dart';

import 'drag_configuration.dart';
import 'skala.dart';

raw.TargetedWidgetSnapshot? _punkte(raw.TargetedWidgetSnapshot? b) {
  if (b == null || dragDropSkala == 1) return b;
  final r = b.rect;
  return raw.TargetedWidgetSnapshot(
    b.snapshot,
    Rect.fromLTWH(r.left * dragDropSkala, r.top * dragDropSkala,
        r.width * dragDropSkala, r.height * dragDropSkala),
  );
}

extension DragItemsIntoRaw on List<DragConfigurationItem> {
  Future<List<raw.DragItem>> intoRaw(double devicePixelRatio) async {
    final providers = <raw.DataProvider>[];
    for (final item in this) {
      providers.add(await item.item.asDataProvider());
    }
    final handles = <raw.DataProviderHandle>[];
    for (final (index, item) in indexed) {
      final handle = await item.item.registerWithDataProvider(providers[index]);
      handles.add(handle);
    }
    final items = <raw.DragItem>[];
    for (final (index, item) in indexed) {
      items.add(raw.DragItem(
        dataProvider: handles[index],
        image: _punkte(item.image)!,
        liftImage: _punkte(item.liftImage),
        localData: item.item.localData,
      ));
    }
    return items;
  }
}

extension DragConfigurationIntoRaw on DragConfiguration {
  Future<raw.DragConfiguration> intoRaw(double devicePixelRatio) async {
    return raw.DragConfiguration(
      allowedOperations: allowedOperations,
      items: await items.intoRaw(devicePixelRatio),
      animatesToStartingPositionOnCancelOrFail:
          options.animatesToStartingPositionOnCancelOrFail,
      prefersFullSizePreviews: options.prefersFullSizePreviews,
    );
  }
}
