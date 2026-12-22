import Flutter
import UIKit

public class SwiftParsePlistPlugin: NSObject, FlutterPlugin {
  public static func register(with registrar: FlutterPluginRegistrar) {
    let channel = FlutterMethodChannel(name: "parse_plist", binaryMessenger: registrar.messenger())
    let instance = SwiftParsePlistPlugin()
    registrar.addMethodCallDelegate(instance, channel: channel)
  }

  public func handle(_ call: FlutterMethodCall, result: @escaping FlutterResult) {
    switch call.method {
    case "getPlatformVersion":
      result("iOS " + UIDevice.current.systemVersion)
    case "getDocumentPath":
      result(FileManager.default.urls(for: .documentDirectory, in: .userDomainMask).first?.path)
    default:
      result(FlutterMethodNotImplemented)
    }
  }
}
