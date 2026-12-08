import 'dart:io' show Platform;

import 'package:cupertino_ui/cupertino_ui.dart'
    show DefaultCupertinoLocalizations;
import 'package:erry_ui/erry_ui.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:window_manager/window_manager.dart';

import 'dialoge/dialoge.dart';
import 'dienste.dart';
import 'mobil/mobil_rahmen.dart';
import 'navigation.dart';
import 'rahmen/fenster.dart';
import 'skalierung.dart';
import 'suche/schnellsuche.dart';
import 'umgebung.dart';

Future<void> main() => erryStarten();

/// Startet Erry. Die Prüffassung (main_pruefen.dart) nutzt eine eigene
/// Datenbank, kein Google und auf Wunsch den Dunkelmodus.
Future<void> erryStarten({
  String datenbank = 'erry',
  bool google = true,
  Brightness? modus,
}) async {
  // Am Rechner vergrößert (STIL.md, „Skalierung“); die Prüffassung hat
  // ihre eigene Steuerung und bleibt bei 1.
  if ((Platform.isMacOS || Platform.isWindows) && datenbank == 'erry') {
    ErryBinding.starten(ErrySize.skalierung);
  } else {
    WidgetsFlutterBinding.ensureInitialized();
  }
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
  runApp(
    ErryWurzel(
      datenbank: datenbank,
      google: google,
      modus: modus,
      // Gemerkt in der echten Datenbank (nur auf diesem Gerät).
      erstStart: datenbank == 'erry' ? await _beispielGemerkt() : false,
    ),
  );
}

Future<bool> _beispielGemerkt() async =>
    await Dienste.merkerLesen('beispielModus') == 'an';

/// Hält die laufenden Dienste und wechselt auf Wunsch zwischen deiner
/// echten Datenbank und dem Beispiel-Modus.
class ErryWurzel extends StatefulWidget {
  const ErryWurzel({
    required this.datenbank,
    required this.google,
    required this.erstStart,
    this.modus,
    super.key,
  });

  final String datenbank;
  final bool google;
  final Brightness? modus;

  /// Mit Beispieldaten starten.
  final bool erstStart;

  @override
  State<ErryWurzel> createState() => _ErryWurzelState();
}

class _ErryWurzelState extends State<ErryWurzel> {
  Dienste? _dienste;
  Navigation? _nav;
  bool _wechselt = false;

  bool get _umschaltbar => widget.datenbank == 'erry';

  @override
  void initState() {
    super.initState();
    _starten(beispiel: widget.erstStart);
  }

  Future<void> _starten({required bool beispiel}) async {
    final d = await Dienste.starten(
      datenbank: beispiel ? Dienste.beispielDatenbank : widget.datenbank,
      google: widget.google,
    );
    if (_umschaltbar) d.beispielUmschalten = _umschalten;
    final n = Navigation(d);
    await n.laden();
    if (!mounted) return;
    setState(() {
      _dienste = d;
      _nav = n;
    });
  }

  Future<void> _umschalten() async {
    final alt = _dienste;
    if (alt == null || _wechselt) return;
    _wechselt = true;
    final beispiel = !alt.beispiel;
    setState(() => _dienste = null);
    await alt.beenden();
    // Merken, damit Erry beim nächsten Start im selben Modus öffnet.
    await Dienste.merkerSchreiben('beispielModus', beispiel ? 'an' : null);
    await _starten(beispiel: beispiel);
    _wechselt = false;
  }

  @override
  Widget build(BuildContext context) {
    final d = _dienste;
    final n = _nav;
    if (d == null || n == null) {
      return ColoredBox(color: ErryColors.light.rahmen);
    }
    return ErryApp(
      key: ValueKey(d),
      dienste: d,
      navigation: n,
      modus: widget.modus,
    );
  }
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
      builder: (context, _) => ErrySkaliert(
        child: ErryThemeScope(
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
                      // iPhone: Tab-Leiste; Mac und Windows: Fenster mit
                      // Seitenleiste.
                      builder: (_) =>
                          defaultTargetPlatform == TargetPlatform.iOS
                          ? const MobilRahmen()
                          : const _Kuerzel(child: Fenster()),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
    if (Platform.isMacOS && defaultTargetPlatform == TargetPlatform.macOS) {
      app = _Menuebalken(navigation: navigation, dienste: dienste, child: app);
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
        if (mac) ...{
          const SingleActivator(LogicalKeyboardKey.arrowUp, meta: true):
              nav.nachOben,
          const SingleActivator(LogicalKeyboardKey.bracketLeft, meta: true):
              nav.zurueck,
          const SingleActivator(LogicalKeyboardKey.bracketRight, meta: true):
              nav.vor,
        } else ...{
          const SingleActivator(LogicalKeyboardKey.arrowUp, alt: true):
              nav.nachOben,
          const SingleActivator(LogicalKeyboardKey.arrowLeft, alt: true):
              nav.zurueck,
          const SingleActivator(LogicalKeyboardKey.arrowRight, alt: true):
              nav.vor,
        },
      },
      child: Focus(autofocus: true, child: _SucheOeffner(child: child)),
    );
  }
}

/// Öffnet die Schnellsuche, sobald sie angefragt wird (⌘K, Menü,
/// Seitenleiste).
class _SucheOeffner extends StatefulWidget {
  const _SucheOeffner({required this.child});

  final Widget child;

  @override
  State<_SucheOeffner> createState() => _SucheOeffnerState();
}

class _SucheOeffnerState extends State<_SucheOeffner> {
  ValueNotifier<int>? _anfrage;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final a = Umgebung.nav(context).sucheAngefragt;
    if (a != _anfrage) {
      _anfrage?.removeListener(_oeffnen);
      _anfrage = a..addListener(_oeffnen);
    }
  }

  @override
  void dispose() {
    _anfrage?.removeListener(_oeffnen);
    super.dispose();
  }

  void _oeffnen() => schnellsucheZeigen(context);

  @override
  Widget build(BuildContext context) => widget.child;
}

/// Nativer Menübalken auf dem Mac.
class _Menuebalken extends StatelessWidget {
  const _Menuebalken({
    required this.navigation,
    required this.dienste,
    required this.child,
  });

  final Navigation navigation;
  final Dienste dienste;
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
        PlatformMenu(
          label: 'Erry',
          menus: [
            const PlatformProvidedMenuItem(
              type: PlatformProvidedMenuItemType.about,
            ),
            if (dienste.beispielUmschalten case final umschalten?)
              PlatformMenuItemGroup(
                members: [
                  PlatformMenuItem(
                    label: dienste.beispiel
                        ? 'Beispieldaten ausblenden'
                        : 'Beispieldaten zeigen',
                    onSelected: umschalten,
                  ),
                ],
              ),
            const PlatformProvidedMenuItem(
              type: PlatformProvidedMenuItemType.hide,
            ),
            const PlatformProvidedMenuItem(
              type: PlatformProvidedMenuItemType.hideOtherApplications,
            ),
            const PlatformProvidedMenuItem(
              type: PlatformProvidedMenuItemType.quit,
            ),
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
                eintrag('Zurück', nav.zurueck, LogicalKeyboardKey.bracketLeft),
                eintrag('Vor', nav.vor, LogicalKeyboardKey.bracketRight),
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
