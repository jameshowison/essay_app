import Cocoa
import FlutterMacOS

class MainFlutterWindow: NSWindow {
  override func awakeFromNib() {
    let flutterViewController = FlutterViewController()
    self.contentViewController = flutterViewController
    // Open at 11-inch iPad Pro landscape (1194x834 logical), the primary
    // target, so day-to-day desktop work sees the tablet layout
    // (TECH_GUIDE.md §6.2). The window stays resizable.
    self.setContentSize(NSSize(width: 1194, height: 834))
    self.center()

    RegisterGeneratedPlugins(registry: flutterViewController)

    super.awakeFromNib()
  }
}
