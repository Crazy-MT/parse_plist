import Cocoa
import FlutterMacOS

public class ParsePlistPlugin: NSObject, FlutterPlugin {
  public static func register(with registrar: FlutterPluginRegistrar) {
    let channel = FlutterMethodChannel(name: "parse_plist", binaryMessenger: registrar.messenger)
    let instance = ParsePlistPlugin()
    registrar.addMethodCallDelegate(instance, channel: channel)
  }

  public func handle(_ call: FlutterMethodCall, result: @escaping FlutterResult) {
    switch call.method {
    case "getPlatformVersion":
      result("macOS " + ProcessInfo.processInfo.operatingSystemVersionString)
    case "getDocumentPath":
      result(FileManager.default.urls(for: .documentDirectory, in: .userDomainMask).first?.path)
    default:
      result(FlutterMethodNotImplemented)
    }
  }
}
