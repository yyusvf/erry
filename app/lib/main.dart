import 'dart:io' show Platform;

import 'package:cupertino_ui/cupertino_ui.dart'
    show DefaultCupertinoLocalizations;
import 'package:erry_ui/erry_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:window_manager/window_manager.dart';

import 'dialoge/dialoge.dart';
import 'dienste.dart';
import 'navigation.dart';
import 'rahmen/fenster.dart';
import 'umgebung.dart';

Future<void> main() => erryStarten();

/// Startet Erry. Die Prüffassung (main_pruefen.dart) nutzt eine eigene
/// Datenbank, kein Google und auf Wunsch den Dunkelmodus.
Future<void> erryStarten({
  String datenbank = 'erry',
  bool google = true,
  Brightness? modus,
}) async {
  WidgetsFlutterBinding.ensureInitialized();
  if (Platform.isMacOS || Platform.isWindows) {
    final f = WindowManager.instance.getCurrent();
    if (f != null) {
      f
        ..titleBarStyle = TitleBarStyle.hidden
        ..isWindowControlButtonsVisible = Platform.isMacOS
        ..title = 'Erry'
        ..minimumSize = const Size(900, 600).toNative();
    }
  }
  final dienste = await Dienste.starten(datenbank: datenbank, google: google);
  final navigation = Navigation(dienste);
  await navigation.laden();
  runApp(ErryApp(dienste: dienste, navigation: navigation, modus: modus));
}

class ErryApp extends StatelessWidget {
  const ErryApp({
    required this.dienste,
    required this.navigation,
    this.modus,
    super.key,
  });

  final Dienste dienste;
  final Navigation navigation;

  /// Fester Hell- oder Dunkelmodus; sonst wie das System.
  final Brightness? modus;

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
        brightnessOverride: modus,
        child: Builder(
          builder: (context) => DefaultTextStyle(
            style: ErryText.oberflaeche.copyWith(
              color: ErryTheme.of(context).text1,
            ),
            child: Umgebung(
              dienste: dienste,
              navigation: navigation,
              // Textfelder, Menüs und Dialoge brauchen ein Overlay.
              child: Overlay(
                initialEntries: [
                  OverlayEntry(
                    builder: (_) => const _Kuerzel(child: Fenster()),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
    if (Platform.isMacOS) {
      app = _Menuebalken(navigation: navigation, child: app);
    }
    return app;
  }
}

/// Tastenkürzel für Mac (⌘) und Windows (Strg).
class _Kuerzel extends StatelessWidget {
  const _Kuerzel({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final nav = Umgebung.nav(context);
    final mac = Platform.isMacOS;
    SingleActivator k(LogicalKeyboardKey key) =>
        SingleActivator(key, meta: mac, control: !mac);
    return CallbackShortcuts(
      bindings: {
        k(LogicalKeyboardKey.keyN): () => neuesProjektDialog(context),
        k(LogicalKeyboardKey.backslash): nav.seitenleisteUmschalten,
        k(LogicalKeyboardKey.keyK): nav.suche,
        if (mac)
          const SingleActivator(LogicalKeyboardKey.arrowUp, meta: true):
              nav.nachOben
        else
          const SingleActivator(LogicalKeyboardKey.arrowUp, alt: true):
              nav.nachOben,
      },
      child: Focus(autofocus: true, child: child),
    );
  }
}

/// Nativer Menübalken auf dem Mac.
class _Menuebalken extends StatelessWidget {
  const _Menuebalken({required this.navigation, required this.child});

  final Navigation navigation;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    PlatformMenuItem eintrag(
      String t,
      VoidCallback f,
      LogicalKeyboardKey key,
    ) => PlatformMenuItem(
      label: t,
      onSelected: f,
      shortcut: SingleActivator(key, meta: true),
    );
    final nav = navigation;
    return PlatformMenuBar(
      menus: [
        const PlatformMenu(
          label: 'Erry',
          menus: [
            PlatformProvidedMenuItem(type: PlatformProvidedMenuItemType.about),
            PlatformProvidedMenuItem(type: PlatformProvidedMenuItemType.hide),
            PlatformProvidedMenuItem(
              type: PlatformProvidedMenuItemType.hideOtherApplications,
            ),
            PlatformProvidedMenuItem(type: PlatformProvidedMenuItemType.quit),
          ],
        ),
        PlatformMenu(
          label: 'Darstellung',
          menus: [
            PlatformMenuItemGroup(
              members: [
                eintrag('Heute', nav.heute, LogicalKeyboardKey.digit0),
                eintrag(
                  'Seitenleiste ein/aus',
                  nav.seitenleisteUmschalten,
                  LogicalKeyboardKey.backslash,
                ),
                eintrag(
                  'Zur Übersicht',
                  nav.nachOben,
                  LogicalKeyboardKey.arrowUp,
                ),
                eintrag('Suchen', nav.suche, LogicalKeyboardKey.keyK),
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
      ],
      child: child,
    );
  }
}
