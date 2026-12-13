import Cocoa
import EventKit
import FlutterMacOS
import ImageIO
import Quartz
import QuickLookThumbnailing

class MainFlutterWindow: NSWindow {
  /// Vergrößerung der ganzen Oberfläche (docs/STIL.md, „Skalierung“; in
  /// Dart `ErrySize.skalierung`). Beide Werte müssen gleich sein.
  private let skalierung: CGFloat = 1
  /// Höhe der Erry-Topbar (docs/STIL.md, 2). Die Ampel-Knöpfe sitzen
  /// senkrecht mittig darin.
  private var topbarHoehe: CGFloat { 46 * skalierung }
  private var ampelLinks: CGFloat { 16 * skalierung }
  private var kalender: ErryKalender?
  private var bilder: ErryBilder?

  override func awakeFromNib() {
    let flutterViewController = FlutterViewController()
    let windowFrame = self.frame
    self.contentViewController = flutterViewController
    self.setFrame(windowFrame, display: true)

    RegisterGeneratedPlugins(registry: flutterViewController)
    kalender = ErryKalender(messenger: flutterViewController.engine.binaryMessenger)
    bilder = ErryBilder(messenger: flutterViewController.engine.binaryMessenger)

    super.awakeFromNib()
    tastenBeobachten()

    for name in [
      NSWindow.didResizeNotification,
      NSWindow.didBecomeKeyNotification,
      NSWindow.didExitFullScreenNotification,
    ] {
      NotificationCenter.default.addObserver(
        forName: name, object: self, queue: .main
      ) { [weak self] _ in self?.ampelPositionieren() }
    }
    // Die Titelleiste wird erst nach dem Start aus Dart umgestellt.
    DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) { [weak self] in
      self?.ampelPositionieren()
    }
  }

  private var tastenMonitor: Any?

  /// Programme wie „Paste“ drücken ⌘V künstlich und melden dabei nur
  /// „⌘ gedrückt“, nicht welche ⌘-Taste (links/rechts). Flutter wertet aber
  /// nur Letzteres aus und hält es für ein „v“ (docs/PHASE-3.md,
  /// Feedback-Runde 1). Erry ergänzt dann die linke Taste und lässt sie
  /// nach dem Loslassen wieder los.
  private func tastenBeobachten() {
    tastenMonitor = NSEvent.addLocalMonitorForEvents(
      matching: [.keyDown, .keyUp]
    ) { [weak self] e in
      let roh = e.modifierFlags.rawValue
      var dazu: UInt = 0
      // Allgemeines Bit gesetzt, aber keine Seite: die linke Taste ergänzen.
      for (allgemein, links, rechts) in [
        (NSEvent.ModifierFlags.command.rawValue, UInt(0x8), UInt(0x10)),
        (NSEvent.ModifierFlags.shift.rawValue, UInt(0x2), UInt(0x4)),
        (NSEvent.ModifierFlags.option.rawValue, UInt(0x20), UInt(0x40)),
        (NSEvent.ModifierFlags.control.rawValue, UInt(0x1), UInt(0x2000)),
      ] where roh & allgemein != 0 && roh & (links | rechts) == 0 {
        dazu |= links
      }
      guard dazu != 0, let neu = NSEvent.keyEvent(
        with: e.type,
        location: e.locationInWindow,
        modifierFlags: NSEvent.ModifierFlags(rawValue: roh | dazu),
        timestamp: e.timestamp,
        windowNumber: e.windowNumber,
        context: nil,
        characters: e.characters ?? "",
        charactersIgnoringModifiers: e.charactersIgnoringModifiers ?? "",
        isARepeat: e.isARepeat,
        keyCode: e.keyCode
      ) else { return e }
      if e.type == .keyUp {
        // Danach wieder loslassen, sonst gälte der nächste Klick als ⌘-Klick.
        DispatchQueue.main.async { self?.sondertastenLoslassen(e) }
      }
      return neu
    }
  }

  private func sondertastenLoslassen(_ e: NSEvent) {
    let jetzt = NSEvent.ModifierFlags(
      rawValue: UInt(CGEventSource.flagsState(.combinedSessionState).rawValue)
    )
    guard let los = NSEvent.keyEvent(
      with: .flagsChanged,
      location: e.locationInWindow,
      modifierFlags: jetzt,
      timestamp: ProcessInfo.processInfo.systemUptime,
      windowNumber: e.windowNumber,
      context: nil,
      characters: "",
      charactersIgnoringModifiers: "",
      isARepeat: false,
      keyCode: 55
    ) else { return }
    sendEvent(los)
  }

  // MARK: Quick Look (Leertaste)

  private var quickLookDateien: [URL] = []

  func quickLook(_ dateien: [URL]) {
    guard let panel = QLPreviewPanel.shared() else { return }
    if panel.isVisible && dateien == quickLookDateien {
      panel.orderOut(nil)
      return
    }
    quickLookDateien = dateien
    makeKeyAndOrderFront(nil)
    panel.updateController()
    panel.reloadData()
    panel.makeKeyAndOrderFront(nil)
  }

  override func acceptsPreviewPanelControl(_ panel: QLPreviewPanel!) -> Bool {
    !quickLookDateien.isEmpty
  }

  override func beginPreviewPanelControl(_ panel: QLPreviewPanel!) {
    panel.dataSource = self
    panel.delegate = self
  }

  override func endPreviewPanelControl(_ panel: QLPreviewPanel!) {
    panel.dataSource = nil
    panel.delegate = nil
  }

  override func layoutIfNeeded() {
    super.layoutIfNeeded()
    ampelPositionieren()
  }

  /// Setzt Schließen, Minimieren und Zoomen mittig in die Topbar.
  private func ampelPositionieren() {
    if styleMask.contains(.fullScreen) { return }
    let knoepfe: [NSButton] = [.closeButton, .miniaturizeButton, .zoomButton]
      .compactMap { standardWindowButton($0) }
    guard let erster = knoepfe.first,
          let leiste = erster.superview?.superview else { return }
    var rahmen = leiste.frame
    rahmen.size.height = topbarHoehe
    rahmen.origin.y = frame.height - topbarHoehe
    leiste.frame = rahmen
    let abstand: CGFloat = 20
    for (i, knopf) in knoepfe.enumerated() {
      knopf.setFrameOrigin(NSPoint(
        x: ampelLinks + CGFloat(i) * abstand,
        y: (topbarHoehe - knopf.frame.height) / 2
      ))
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

/// Bilder und Dateien (Kanal „erry/bilder“):
/// - „jpeg“: Bilder, die Flutter nicht lesen kann (HEIC, TIFF), als JPEG
///   (PHASE-2.md, Schritt 5); Bytes rein, JPEG-Bytes raus, sonst nil.
/// - „vorschau“: Quick-Look-Vorschau einer Datei als PNG (PHASE-3.md,
///   Schritt 1); {pfad, groesse} rein, sonst nil.
/// - „oeffnen“: Datei im Standardprogramm öffnen; Pfad rein, Erfolg raus.
/// - „link“: Web-Link im Browser öffnen (nur http und https).
/// - „imFinderZeigen“: Datei im Finder auswählen; Pfad rein.
final class ErryBilder {
  private let kanal: FlutterMethodChannel

  init(messenger: FlutterBinaryMessenger) {
    kanal = FlutterMethodChannel(name: "erry/bilder", binaryMessenger: messenger)
    kanal.setMethodCallHandler { aufruf, antwort in
      switch aufruf.method {
      case "jpeg":
        guard let daten = aufruf.arguments as? FlutterStandardTypedData else {
          antwort(nil)
          return
        }
        DispatchQueue.global(qos: .userInitiated).async {
          let jpeg = ErryBilder.jpeg(daten.data)
          DispatchQueue.main.async {
            antwort(jpeg.map { FlutterStandardTypedData(bytes: $0) })
          }
        }
      case "vorschau":
        guard let a = aufruf.arguments as? [String: Any],
              let pfad = a["pfad"] as? String,
              let groesse = a["groesse"] as? Double else {
          antwort(nil)
          return
        }
        ErryBilder.vorschau(pfad, groesse) { png in
          DispatchQueue.main.async {
            antwort(png.map { FlutterStandardTypedData(bytes: $0) })
          }
        }
      case "oeffnen":
        guard let pfad = aufruf.arguments as? String else {
          antwort(false)
          return
        }
        antwort(NSWorkspace.shared.open(URL(fileURLWithPath: pfad)))
      case "imFinderZeigen":
        // Exportierte Datei im Finder zeigen (PHASE-4.md, Schritt 4).
        guard let pfad = aufruf.arguments as? String else {
          antwort(false)
          return
        }
        NSWorkspace.shared.activateFileViewerSelecting([URL(fileURLWithPath: pfad)])
        antwort(true)
      case "link":
        guard let text = aufruf.arguments as? String,
              let url = URL(string: text),
              url.scheme == "http" || url.scheme == "https" else {
          antwort(false)
          return
        }
        antwort(NSWorkspace.shared.open(url))
      case "driveOeffnen":
        // Verknüpfte Drive-Datei (PHASE-3.md, Schritt 5) über Google Drive
        // für Desktop öffnen: die echte Datei, damit Änderungen im Drive
        // ankommen. Pfad relativ zu „Meine Ablage“.
        guard let pfad = aufruf.arguments as? String, !pfad.contains("..") else {
          antwort(false)
          return
        }
        antwort(ErryBilder.driveOeffnen(pfad))
      case "quickLook":
        // Übersicht von macOS (Leertaste, Feedback-Runde 1). Nur Dateien
        // aus Errys eigenem Ordner, umgeschaltet wie im Finder.
        guard let pfade = aufruf.arguments as? [String],
              let fenster = NSApp.windows.compactMap({ $0 as? MainFlutterWindow }).first
        else {
          antwort(false)
          return
        }
        fenster.quickLook(pfade.map { URL(fileURLWithPath: $0) })
        antwort(true)
      default:
        antwort(FlutterMethodNotImplemented)
      }
    }
  }

  /// Nur echte Vorschauen (kein allgemeines Dokument-Symbol): ohne zeigt
  /// Erry das Formatkürzel, wie auf Windows.
  static func vorschau(
    _ pfad: String, _ groesse: Double, fertig: @escaping (Data?) -> Void
  ) {
    let anfrage = QLThumbnailGenerator.Request(
      fileAt: URL(fileURLWithPath: pfad),
      size: CGSize(width: groesse, height: groesse),
      scale: 1,
      representationTypes: .thumbnail
    )
    QLThumbnailGenerator.shared.generateBestRepresentation(for: anfrage) { bild, _ in
      guard let cg = bild?.cgImage else {
        fertig(nil)
        return
      }
      fertig(NSBitmapImageRep(cgImage: cg).representation(using: .png, properties: [:]))
    }
  }

  /// Sucht die Datei in den Ordnern von Google Drive für Desktop
  /// (`~/Library/CloudStorage/GoogleDrive-<Konto>/Meine Ablage`) und
  /// öffnet sie im Standardprogramm. Lesezugriff auf den Ordner gibt die
  /// Ausnahme in den Entitlements.
  static func driveOeffnen(_ pfad: String) -> Bool {
    // Im Sandbox zeigt das normale Home auf den App-Container.
    guard let pw = getpwuid(getuid()), let home = pw.pointee.pw_dir else {
      return false
    }
    let speicher = URL(fileURLWithPath: String(cString: home))
      .appendingPathComponent("Library/CloudStorage")
    let fm = FileManager.default
    guard let konten = try? fm.contentsOfDirectory(atPath: speicher.path) else {
      return false
    }
    for konto in konten where konto.hasPrefix("GoogleDrive-") {
      for ablage in ["Meine Ablage", "My Drive"] {
        let datei = speicher.appendingPathComponent(konto)
          .appendingPathComponent(ablage)
          .appendingPathComponent(pfad)
        if fm.fileExists(atPath: datei.path) {
          return NSWorkspace.shared.open(datei)
        }
      }
    }
    return false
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

extension MainFlutterWindow: QLPreviewPanelDataSource, QLPreviewPanelDelegate {
  func numberOfPreviewItems(in panel: QLPreviewPanel!) -> Int {
    quickLookDateien.count
  }

  func previewPanel(_ panel: QLPreviewPanel!, previewItemAt index: Int) -> QLPreviewItem! {
    quickLookDateien[index] as NSURL
  }

  /// Leertaste im offenen Panel schließt es wieder (wie im Finder).
  func previewPanel(_ panel: QLPreviewPanel!, handle event: NSEvent!) -> Bool {
    if event.type == .keyDown && event.keyCode == 49 {
      panel.orderOut(nil)
      return true
    }
    return false
  }
}
