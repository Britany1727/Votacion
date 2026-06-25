import Flutter
import UIKit
import LocalAuthentication
import AVFoundation
import CommonCrypto

@main
@objc class AppDelegate: FlutterAppDelegate, FlutterImplicitEngineDelegate {
  override func application(
    _ application: UIApplication,
    didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
  ) -> Bool {
    return super.application(application, didFinishLaunchingWithOptions: launchOptions)
  }

  func didInitializeImplicitFlutterEngine(_ engineBridge: FlutterImplicitEngineBridge) {
    GeneratedPluginRegistrant.register(with: engineBridge.pluginRegistry)

    let registrar = engineBridge.pluginRegistry

    // Biometric Status Channel
    let biometricChannel = FlutterMethodChannel(
      name: "trep/biometric_status",
      binaryMessenger: registrar.messenger()
    )
    biometricChannel.setMethodCallHandler { [weak self] (call, result) in
      if call.method == "getBiometricStatus" {
        let context = LAContext()
        var error: NSError?
        let isAvailable = context.canEvaluatePolicy(.deviceOwnerAuthenticationWithBiometrics, error: &error)
        let isEnrolled = context.biometryType != .none
        let hasBackup = context.canEvaluatePolicy(.deviceOwnerAuthentication, error: nil)

        result([
          "isAvailable": isAvailable,
          "isEnrolled": isEnrolled,
          "hasBackup": hasBackup
        ])
      } else {
        result(FlutterMethodNotImplemented)
      }
    }

    // Flashlight Channel
    let flashlightChannel = FlutterMethodChannel(
      name: "trep/flashlight",
      binaryMessenger: registrar.messenger()
    )
    flashlightChannel.setMethodCallHandler { (call, result) in
      guard let device = AVCaptureDevice.default(for: .video), device.hasTorch else {
        result(false)
        return
      }

      do {
        try device.lockForConfiguration()
        switch call.method {
        case "turnOn":
          try device.setTorchModeOn(level: 1.0)
          result(true)
        case "turnOff":
          device.torchMode = .off
          result(true)
        default:
          result(FlutterMethodNotImplemented)
        }
        device.unlockForConfiguration()
      } catch {
        result(false)
      }
    }

    // Device Hash Channel
    let deviceHashChannel = FlutterMethodChannel(
      name: "trep/device_hash",
      binaryMessenger: registrar.messenger()
    )
    deviceHashChannel.setMethodCallHandler { (call, result) in
      if call.method == "getDeviceHash" {
        let identifier = UIDevice.current.identifierForVendor?.uuidString ?? "unknown"
        let hash = identifier.sha256()
        result(hash)
      } else {
        result(FlutterMethodNotImplemented)
      }
    }
  }
}

extension String {
  func sha256() -> String {
    let data = Data(self.utf8)
    var hash = [UInt8](repeating: 0, count: Int(CC_SHA256_DIGEST_LENGTH))
    data.withUnsafeBytes {
      _ = CC_SHA256($0.baseAddress, CC_LONG(data.count), &hash)
    }
    return hash.map { String(format: "%02x", $0) }.joined()
  }
}
