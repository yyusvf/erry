import EventKit
import Flutter
import ImageIO
import UIKit

@main
@objc class AppDelegate: FlutterAppDelegate, FlutterImplicitEngineDelegate {
  private var kalender: ErryKalender?
  private var bilder: ErryBilder?

  override func application(
    _ application: UIApplication,
    didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
  ) -> Bool {
    return super.application(application, didFinishLaunchingWithOptions: launchOptions)
  }

  func didInitializeImplicitFlutterEngine(_ engineBridge: FlutterImplicitEngineBridge) {
    GeneratedPluginRegistrant.register(with: engineBridge.pluginRegistry)
    if let registrar = engineBridge.pluginRegistry.registrar(forPlugin: "ErryKalender") {
      kalender = ErryKalender(messenger: registrar.messenger())
    }
    if let registrar = engineBridge.pluginRegistry.registrar(forPlugin: "ErryBilder") {
      bilder = ErryBilder(messenger: registrar.messenger())
    }
  }
}

/// Liest den Apple Kalender (EventKit) für Erry (KONZEPT.md, 8).
/// Dart spricht über den Kanal „erry/kalender“:
///   status   → "voll" | "verweigert" | "offen"
///   zugriff  → Bool (fragt einmal nach der Erlaubnis)
///   termine  → Liste von Terminen zwischen {von, bis} (Millisekunden)
/// Ändert sich der Kalender, ruft das Modul „geaendert“ in Dart auf.
final class ErryKalender {
  private let store = EKEventStore()
  private let kanal: FlutterMethodChannel

  init(messenger: FlutterBinaryMessenger) {
    kanal = FlutterMethodChannel(name: "erry/kalender", binaryMessenger: messenger)
    kanal.setMethodCallHandler { [weak self] aufruf, antwort in
      self?.behandeln(aufruf, antwort)
    }
    NotificationCenter.default.addObserver(
      forName: .EKEventStoreChanged, object: store, queue: .main
    ) { [weak self] _ in
      self?.kanal.invokeMethod("geaendert", arguments: nil)
    }
  }

  private func behandeln(_ aufruf: FlutterMethodCall, _ antwort: @escaping FlutterResult) {
    switch aufruf.method {
    case "status":
      let s = EKEventStore.authorizationStatus(for: .event)
      antwort(s == .fullAccess ? "voll" : (s == .notDetermined ? "offen" : "verweigert"))
    case "zugriff":
      store.requestFullAccessToEvents { ok, _ in
        DispatchQueue.main.async { antwort(ok) }
      }
    case "termine":
      guard let a = aufruf.arguments as? [String: Any],
            let von = a["von"] as? Int, let bis = a["bis"] as? Int else {
        antwort(FlutterError(code: "argumente", message: "von/bis fehlen", details: nil))
        return
      }
      let suche = store.predicateForEvents(
        withStart: Date(timeIntervalSince1970: Double(von) / 1000),
        end: Date(timeIntervalSince1970: Double(bis) / 1000),
        calendars: nil)
      antwort(store.events(matching: suche).map(Self.alsKarte))
    default:
      antwort(FlutterMethodNotImplemented)
    }
  }

  private static func alsKarte(_ e: EKEvent) -> [String: Any] {
    let anfang = Int(e.startDate.timeIntervalSince1970 * 1000)
    // Die externe Kennung ist auf Mac und iPhone gleich; der Beginn
    // unterscheidet die Vorkommen einer Serie.
    let basis = e.calendarItemExternalIdentifier ?? e.eventIdentifier ?? UUID().uuidString
    var farbe = ""
    if let c = e.calendar.cgColor?.converted(
         to: CGColorSpace(name: CGColorSpace.sRGB)!, intent: .defaultIntent, options: nil
       )?.components, c.count >= 3 {
      farbe = String(format: "#%02X%02X%02X",
                     Int(c[0] * 255), Int(c[1] * 255), Int(c[2] * 255))
    }
    return [
      "id": "\(basis)@\(anfang)",
      "titel": e.title ?? "",
      "start": anfang,
      "ende": Int(e.endDate.timeIntervalSince1970 * 1000),
      "ganztaegig": e.isAllDay,
      "ort": e.location ?? "",
      "kalender": e.calendar.title,
      "farbe": farbe,
    ]
  }
}

/// Wandelt Bilder, die Flutter nicht lesen kann (HEIC, TIFF), in JPEG um
/// (PHASE-2.md, Schritt 5). Kanal „erry/bilder“, Methode „jpeg“:
/// Bytes rein, JPEG-Bytes raus (Ausrichtung eingerechnet), sonst nil.
final class ErryBilder {
  private let kanal: FlutterMethodChannel

  init(messenger: FlutterBinaryMessenger) {
    kanal = FlutterMethodChannel(name: "erry/bilder", binaryMessenger: messenger)
    kanal.setMethodCallHandler { aufruf, antwort in
      guard aufruf.method == "jpeg",
            let daten = aufruf.arguments as? FlutterStandardTypedData else {
        antwort(FlutterMethodNotImplemented)
        return
      }
      DispatchQueue.global(qos: .userInitiated).async {
        let jpeg = ErryBilder.jpeg(daten.data)
        DispatchQueue.main.async {
          antwort(jpeg.map { FlutterStandardTypedData(bytes: $0) })
        }
      }
    }
  }

  static func jpeg(_ daten: Data) -> Data? {
    guard let quelle = CGImageSourceCreateWithData(daten as CFData, nil) else { return nil }
    let optionen: [CFString: Any] = [
      kCGImageSourceCreateThumbnailFromImageAlways: true,
      kCGImageSourceCreateThumbnailWithTransform: true,
      kCGImageSourceThumbnailMaxPixelSize: 8192,
    ]
    guard let bild = CGImageSourceCreateThumbnailAtIndex(quelle, 0, optionen as CFDictionary)
    else { return nil }
    let ausgabe = NSMutableData()
    guard let ziel = CGImageDestinationCreateWithData(
      ausgabe, "public.jpeg" as CFString, 1, nil
    ) else { return nil }
    CGImageDestinationAddImage(
      ziel, bild, [kCGImageDestinationLossyCompressionQuality: 0.9] as CFDictionary
    )
    guard CGImageDestinationFinalize(ziel) else { return nil }
    return ausgabe as Data
  }
}
