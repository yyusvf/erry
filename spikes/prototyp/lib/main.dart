import 'dart:io' show Platform;

import 'package:cupertino_ui/cupertino_ui.dart'
    show DefaultCupertinoLocalizations;
import 'package:erry_ui/erry_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:super_clipboard/super_clipboard.dart';
import 'package:window_manager/window_manager.dart';

import 'board.dart';
import 'fenster.dart';
import 'model.dart';

/// Phase 0, Schritt 3: Prototyp für das Mac-Gefühl (docs/PHASE-0.md).
/// Dieser Code wird nicht in die eigentliche App übernommen.
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final fenster = WindowManager.instance.getCurrent();
  if (fenster != null) {
    fenster
      ..titleBarStyle = TitleBarStyle.hidden
      ..isWindowControlButtonsVisible = true
      ..title = 'Erry'
      ..minimumSize = const Size(960, 640).toNative();
    fenster.setSize(const Size(1320, 860).toNative(), false);
    fenster
      ..center()
      ..show();
  }
  runApp(const PrototypApp());
}

class PrototypApp extends StatefulWidget {
  const PrototypApp({super.key});

  @override
  State<PrototypApp> createState() => _PrototypAppState();
}

class _PrototypAppState extends State<PrototypApp> {
  final _zustand = AppZustand();
  // Ein Schlüssel pro Board-Seite: Beim Tab-Wechsel blendet der
  // AnimatedSwitcher altes und neues Board kurz gleichzeitig ein. Ein
  // gemeinsamer Schlüssel wäre dann doppelt im Baum.
  final _boards = <Object, GlobalKey<BoardAnsichtState>>{};

  GlobalKey<BoardAnsichtState> _schluesselFuer(Object seite) =>
      _boards.putIfAbsent(seite, GlobalKey<BoardAnsichtState>.new);

  bool get _mac => Platform.isMacOS;

  BoardAnsichtState? get _b {
    final seite = _zustand.seite;
    return seite == null ? null : _boards[seite]?.currentState;
  }

  Future<void> _einfuegen() async {
    final b = _b;
    final clipboard = SystemClipboard.instance;
    if (b == null || clipboard == null) return;
    final reader = await clipboard.read();
    for (final format in <FileFormat>[
      Formats.png,
      Formats.jpeg,
      Formats.tiff,
      Formats.heic,
      Formats.pdf,
    ]) {
      if (reader.canProvide(format)) {
        reader.getFile(format, (datei) async {
          final bytes = await datei.readAll();
          await b.dateiEinfuegen(
            bytes,
            datei.fileName ??
                (format == Formats.pdf ? 'Eingefügt.pdf' : 'Bild'),
            null,
          );
        });
        return;
      }
    }
  }

  /// Tastenkürzel für Mac (⌘) und Windows (Strg).
  Map<ShortcutActivator, VoidCallback> get _kuerzel {
    SingleActivator k(LogicalKeyboardKey key, {bool shift = false}) =>
        SingleActivator(key, meta: _mac, control: !_mac, shift: shift);
    final z = _zustand;
    return {
      k(LogicalKeyboardKey.keyN): () => z.umschalten('dialog'),
      k(LogicalKeyboardKey.backslash): () => z.umschalten('seitenleiste'),
      k(LogicalKeyboardKey.keyI): () => z.umschalten('einstellungen'),
      if (_mac)
        const SingleActivator(LogicalKeyboardKey.arrowUp, meta: true):
            z.zurUebersicht
      else
        const SingleActivator(LogicalKeyboardKey.arrowUp, alt: true):
            z.zurUebersicht,
      for (var i = 1; i <= 9; i++)
        k(LogicalKeyboardKey(LogicalKeyboardKey.digit1.keyId + i - 1)): () =>
            z.zeigeSeite(i - 1),
      k(LogicalKeyboardKey.equal): () => _b?.zoomRein(),
      k(LogicalKeyboardKey.minus): () => _b?.zoomRaus(),
      k(LogicalKeyboardKey.digit0): () => _b?.zoomZuruecksetzen(),
      k(LogicalKeyboardKey.keyD): () => _b?.duplizieren(),
      k(LogicalKeyboardKey.keyV): _einfuegen,
      const SingleActivator(LogicalKeyboardKey.backspace): () => _b?.loeschen(),
      const SingleActivator(LogicalKeyboardKey.delete): () => _b?.loeschen(),
      const SingleActivator(LogicalKeyboardKey.escape): () {
        if (z.dialogNeu) {
          z.umschalten('dialog');
        } else {
          _b?.auswahlAufheben();
        }
      },
    };
  }

  /// Nativer Menübalken auf dem Mac.
  List<PlatformMenuItem> get _menues {
    final z = _zustand;
    PlatformMenuItem eintrag(
      String t,
      VoidCallback f,
      LogicalKeyboardKey key, {
      bool shift = false,
    }) => PlatformMenuItem(
      label: t,
      onSelected: f,
      shortcut: SingleActivator(key, meta: true, shift: shift),
    );
    return [
      const PlatformMenu(
        label: 'Erry',
        menus: [
          PlatformProvidedMenuItem(type: PlatformProvidedMenuItemType.about),
          PlatformMenuItemGroup(
            members: [
              PlatformProvidedMenuItem(
                type: PlatformProvidedMenuItemType.servicesSubmenu,
              ),
            ],
          ),
          PlatformProvidedMenuItem(type: PlatformProvidedMenuItemType.hide),
          PlatformProvidedMenuItem(
            type: PlatformProvidedMenuItemType.hideOtherApplications,
          ),
          PlatformProvidedMenuItem(type: PlatformProvidedMenuItemType.quit),
        ],
      ),
      PlatformMenu(
        label: 'Ablage',
        menus: [
          eintrag(
            'Neues Projekt …',
            () => z.umschalten('dialog'),
            LogicalKeyboardKey.keyN,
          ),
        ],
      ),
      PlatformMenu(
        label: 'Bearbeiten',
        menus: [
          eintrag('Einfügen', _einfuegen, LogicalKeyboardKey.keyV),
          eintrag(
            'Duplizieren',
            () => _b?.duplizieren(),
            LogicalKeyboardKey.keyD,
          ),
        ],
      ),
      PlatformMenu(
        label: 'Darstellung',
        menus: [
          PlatformMenuItemGroup(
            members: [
              eintrag(
                'Seitenleiste ein/aus',
                () => z.umschalten('seitenleiste'),
                LogicalKeyboardKey.backslash,
              ),
              eintrag(
                'Einstellungen ein/aus',
                () => z.umschalten('einstellungen'),
                LogicalKeyboardKey.keyI,
              ),
              eintrag(
                'Zur Übersicht',
                z.zurUebersicht,
                LogicalKeyboardKey.arrowUp,
              ),
            ],
          ),
          PlatformMenuItemGroup(
            members: [
              eintrag(
                'Vergrößern',
                () => _b?.zoomRein(),
                LogicalKeyboardKey.equal,
              ),
              eintrag(
                'Verkleinern',
                () => _b?.zoomRaus(),
                LogicalKeyboardKey.minus,
              ),
              eintrag(
                'Originalgröße',
                () => _b?.zoomZuruecksetzen(),
                LogicalKeyboardKey.digit0,
              ),
            ],
          ),
          const PlatformProvidedMenuItem(
            type: PlatformProvidedMenuItemType.toggleFullScreen,
          ),
        ],
      ),
      const PlatformMenu(
        label: 'Fenster',
        menus: [
          PlatformProvidedMenuItem(
            type: PlatformProvidedMenuItemType.minimizeWindow,
          ),
          PlatformProvidedMenuItem(
            type: PlatformProvidedMenuItemType.zoomWindow,
          ),
        ],
      ),
    ];
  }

  @override
  Widget build(BuildContext context) {
    Widget app = WidgetsApp(
      title: 'Erry',
      color: ErryColors.light.text1,
      debugShowCheckedModeBanner: false,
      localizationsDelegates: const [
        DefaultWidgetsLocalizations.delegate,
        DefaultCupertinoLocalizations.delegate,
      ],
      builder: (context, _) => ErryThemeScope(
        child: Builder(
          builder: (context) => DefaultTextStyle(
            style: ErryText.oberflaeche.copyWith(
              color: ErryTheme.of(context).text1,
            ),
            child: Zustand(
              zustand: _zustand,
              child: CallbackShortcuts(
                bindings: _kuerzel,
                child: Focus(
                  autofocus: true,
                  // Textfelder brauchen ein Overlay (Markierung, Kontextmenü).
                  child: Overlay(
                    initialEntries: [
                      OverlayEntry(
                        builder: (_) =>
                            Fenster(schluesselFuer: _schluesselFuer),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
    if (_mac) {
      app = PlatformMenuBar(menus: _menues, child: app);
    }
    return app;
  }
}
