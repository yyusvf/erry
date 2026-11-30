import Cocoa
import FlutterMacOS

class MainFlutterWindow: NSWindow {
  override func awakeFromNib() {
    let flutterViewController = FlutterViewController()
    // Für realistische Messwerte ein großes Fenster wie im Alltag.
    var windowFrame = self.frame
    if let bildschirm = NSScreen.main?.visibleFrame {
      windowFrame = NSRect(
        x: bildschirm.minX + 40, y: bildschirm.minY + 40,
        width: min(1800, bildschirm.width - 80),
        height: min(1100, bildschirm.height - 80))
    }
    self.contentViewController = flutterViewController
    self.setFrame(windowFrame, display: true)

    RegisterGeneratedPlugins(registry: flutterViewController)

    super.awakeFromNib()
  }
}
