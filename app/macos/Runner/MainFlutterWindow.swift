import Cocoa
import FlutterMacOS

class MainFlutterWindow: NSWindow {
  /// Höhe der Erry-Topbar (docs/STIL.md, 2). Die Ampel-Knöpfe sitzen
  /// senkrecht mittig darin.
  private let topbarHoehe: CGFloat = 46
  private let ampelLinks: CGFloat = 16

  override func awakeFromNib() {
    let flutterViewController = FlutterViewController()
    let windowFrame = self.frame
    self.contentViewController = flutterViewController
    self.setFrame(windowFrame, display: true)

    RegisterGeneratedPlugins(registry: flutterViewController)

    super.awakeFromNib()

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
