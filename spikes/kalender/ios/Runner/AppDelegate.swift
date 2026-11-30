import EventKit
import Flutter
import UIKit

@main
@objc class AppDelegate: FlutterAppDelegate, FlutterImplicitEngineDelegate {
  private let kalender = KalenderKanal()

  override func application(
    _ application: UIApplication,
    didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
  ) -> Bool {
    return super.application(application, didFinishLaunchingWithOptions: launchOptions)
  }

  func didInitializeImplicitFlutterEngine(_ engineBridge: FlutterImplicitEngineBridge) {
    GeneratedPluginRegistrant.register(with: engineBridge.pluginRegistry)
    if let registrar = engineBridge.pluginRegistry.registrar(forPlugin: "KalenderKanal") {
      let kanal = FlutterMethodChannel(
        name: "erry/kalender", binaryMessenger: registrar.messenger())
      kanal.setMethodCallHandler { [kalender] aufruf, antwort in
        kalender.behandeln(aufruf, antwort)
      }
    }
  }
}

/// Swift-Modul für den Apple Kalender (EventKit), Phase 0, Schritt 7.
/// Liest Termine aus allen Kalendern, die im Apple Kalender angebunden sind.
final class KalenderKanal {
  private let store = EKEventStore()

  func behandeln(_ aufruf: FlutterMethodCall, _ antwort: @escaping FlutterResult) {
    switch aufruf.method {
    case "status":
      let s = EKEventStore.authorizationStatus(for: .event)
      antwort(s == .fullAccess ? "voll" : (s == .denied || s == .restricted ? "verweigert" : "offen"))
    case "zugriff":
      store.requestFullAccessToEvents { ok, _ in
        DispatchQueue.main.async { antwort(ok) }
      }
    case "termine":
      let tage = (aufruf.arguments as? Int) ?? 56
      let start = Calendar.current.startOfDay(for: Date())
      guard let ende = Calendar.current.date(byAdding: .day, value: tage, to: start) else {
        antwort([]); return
      }
      let suche = store.predicateForEvents(withStart: start, end: ende, calendars: nil)
      let termine = store.events(matching: suche).map { e -> [String: Any] in
        let anfang = Int(e.startDate.timeIntervalSince1970 * 1000)
        let basis = e.calendarItemExternalIdentifier ?? e.eventIdentifier ?? UUID().uuidString
        var farbe = "#888888"
        if let c = e.calendar.cgColor?.components, c.count >= 3 {
          farbe = String(format: "#%02X%02X%02X", Int(c[0] * 255), Int(c[1] * 255), Int(c[2] * 255))
        }
        return [
          "id": "\(basis)@\(anfang)",
          "titel": e.title ?? "",
          "start": anfang,
          "ende": Int(e.endDate.timeIntervalSince1970 * 1000),
          "ganztaegig": e.isAllDay,
          "ort": e.location ?? "",
          "kalender": e.calendar.title,
          "quelle": e.calendar.source?.title ?? "",
          "farbe": farbe,
        ]
      }
      antwort(termine)
    default:
      antwort(FlutterMethodNotImplemented)
    }
  }
}
