import Cocoa
import FlutterMacOS
import ServiceManagement

class MainFlutterWindow: NSWindow {
  override func awakeFromNib() {
    // Stay transparent until Dart reports the first frame, so no blank window is
    // seen. Hiding the window instead would keep the Flutter engine from starting.
    self.alphaValue = 0
    #if !DEBUG
      // Never leave the window invisible if startup fails. Not in debug builds:
      // the IDE can hold Dart paused for longer than this, which would reveal a
      // black window, and startup errors are already shown in its console.
      DispatchQueue.main.asyncAfter(deadline: .now() + 5) { [weak self] in
        self?.alphaValue = 1
      }
    #endif

    let flutterViewController = FlutterViewController()
    let windowFrame = self.frame
    self.contentViewController = flutterViewController
    self.setFrame(windowFrame, display: true)

    RegisterGeneratedPlugins(registry: flutterViewController)

    registerLaunchAtStartupChannel(messenger: flutterViewController.engine.binaryMessenger)

    super.awakeFromNib()
  }

  /// Native side of the `launch_at_startup` plugin, which ships no macOS code.
  private func registerLaunchAtStartupChannel(messenger: FlutterBinaryMessenger) {
    let channel = FlutterMethodChannel(name: "launch_at_startup", binaryMessenger: messenger)
    channel.setMethodCallHandler { call, result in
      guard #available(macOS 13.0, *) else {
        result(FlutterError(
          code: "unsupported", message: "Launch at Startup requires macOS 13 or later.", details: nil))
        return
      }
      let service = SMAppService.mainApp
      switch call.method {
      case "launchAtStartupIsEnabled":
        result(service.status == .enabled)
      case "launchAtStartupSetEnabled":
        guard let arguments = call.arguments as? [String: Any],
          let enabled = arguments["setEnabledValue"] as? Bool
        else {
          result(FlutterError(
            code: "bad_arguments", message: "Missing setEnabledValue.", details: nil))
          return
        }
        do {
          if enabled {
            try service.register()
          } else {
            try service.unregister()
          }
          result(nil)
        } catch {
          result(FlutterError(
            code: "login_item_failed", message: error.localizedDescription, details: nil))
        }
      default:
        result(FlutterMethodNotImplemented)
      }
    }
  }
}
