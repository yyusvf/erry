import 'dart:collection';
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:super_drag_and_drop/super_drag_and_drop.dart'
    show dragDropSkala;

/// Aktuelle Vergrößerung der Oberfläche (STIL.md, „Skalierung“); 1 ohne
/// [ErryBinding] (Tests, Prüffassung, iPhone).
double get errySkala => _skala;
double _skala = 1;

/// Vergrößert die ganze App um [errySkala], ohne dass ein einziges Widget
/// davon wissen muss: Flutter zeichnet mit einem größeren Pixelverhältnis,
/// Mauspositionen werden passend umgerechnet. So bleibt alles scharf, und
/// Menüs, Panels und Board stimmen weiter mit dem Zeiger überein.
class ErryBinding extends WidgetsFlutterBinding {
  ErryBinding._();

  /// Statt `WidgetsFlutterBinding.ensureInitialized()` ganz am Anfang.
  static void starten(double skala) {
    _skala = skala;
    dragDropSkala = skala;
    ErryBinding._();
  }

  @override
  void initInstances() {
    super.initInstances();
    // Eigene Umrechnung der Zeiger: Bildschirmpixel → Erry-Einheiten.
    platformDispatcher.onPointerDataPacket = _zeiger;
  }

  @override
  BinaryMessenger createBinaryMessenger() =>
      _TexteingabeUmrechnen(super.createBinaryMessenger());

  @override
  ViewConfiguration createViewConfigurationFor(RenderView renderView) {
    final view = renderView.flutterView;
    final dpr = view.devicePixelRatio * _skala;
    final physisch = BoxConstraints.fromViewConstraints(
      view.physicalConstraints,
    );
    return ViewConfiguration(
      physicalConstraints: physisch,
      logicalConstraints: physisch / dpr,
      devicePixelRatio: dpr,
    );
  }

  final _warten = Queue<PointerEvent>();

  void _zeiger(ui.PointerDataPacket paket) {
    try {
      _warten.addAll(
        PointerEventConverter.expand(paket.data, (id) {
          final v = platformDispatcher.view(id: id);
          return v == null ? null : v.devicePixelRatio * _skala;
        }),
      );
      if (!locked) _abarbeiten();
    } catch (fehler, stapel) {
      FlutterError.reportError(
        FlutterErrorDetails(
          exception: fehler,
          stack: stapel,
          library: 'Erry',
          context: ErrorDescription('beim Umrechnen der Zeiger'),
        ),
      );
    }
  }

  void _abarbeiten() {
    while (_warten.isNotEmpty) {
      handlePointerEvent(_warten.removeFirst());
    }
  }

  @override
  void unlocked() {
    super.unlocked();
    _abarbeiten();
  }
}

/// Die Texteingabe des Systems (Akzent-Auswahl, Emoji, Diktat) erwartet die
/// Lage des Textfelds in Bildschirmpunkten: vergrößert weitergeben.
class _TexteingabeUmrechnen implements BinaryMessenger {
  _TexteingabeUmrechnen(this._innen);

  final BinaryMessenger _innen;
  static const _codec = JSONMethodCodec();

  @override
  Future<ByteData?>? send(String channel, ByteData? message) {
    if (channel == 'flutter/textinput' && message != null && _skala != 1) {
      final call = _codec.decodeMethodCall(message);
      if (call.method == 'TextInput.setEditableSizeAndTransform') {
        final args = Map<String, Object?>.of(
          (call.arguments as Map).cast<String, Object?>(),
        );
        final t = [
          for (final x in args['transform']! as List) (x as num).toDouble(),
        ];
        // Matrix spaltenweise: Zeilen x und y mit der Vergrößerung malnehmen.
        for (final i in const [0, 1, 4, 5, 8, 9, 12, 13]) {
          t[i] *= _skala;
        }
        args['transform'] = t;
        message = _codec.encodeMethodCall(MethodCall(call.method, args));
      }
    }
    return _innen.send(channel, message);
  }

  @override
  void setMessageHandler(String channel, MessageHandler? handler) =>
      _innen.setMessageHandler(channel, handler);

  @override
  // ignore: deprecated_member_use
  Future<void> handlePlatformMessage(
    String channel,
    ByteData? data,
    ui.PlatformMessageResponseCallback? callback,
  ) =>
      // ignore: deprecated_member_use
      _innen.handlePlatformMessage(channel, data, callback);
}

/// Passt die MediaQuery an die Vergrößerung an (Fenstergröße in
/// Erry-Einheiten, Pixelverhältnis für scharfe Bilder).
class ErrySkaliert extends StatelessWidget {
  const ErrySkaliert({required this.child, super.key});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final s = _skala;
    if (s == 1) return child;
    final mq = MediaQuery.of(context);
    return MediaQuery(
      data: mq.copyWith(
        size: mq.size / s,
        devicePixelRatio: mq.devicePixelRatio * s,
        padding: mq.padding / s,
        viewPadding: mq.viewPadding / s,
        viewInsets: mq.viewInsets / s,
        systemGestureInsets: mq.systemGestureInsets / s,
      ),
      child: child,
    );
  }
}
