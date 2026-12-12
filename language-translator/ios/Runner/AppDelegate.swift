import Flutter
import UIKit
import AVFoundation
import PDFKit

@main
@objc class AppDelegate: FlutterAppDelegate, FlutterImplicitEngineDelegate {
  override func application(
    _ application: UIApplication,
    didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
  ) -> Bool {

    // Setting sound notice
    do {
      try AVAudioSession.sharedInstance().setCategory(.playback, mode: .default, options: [.mixWithOthers])
      try AVAudioSession.sharedInstance().setActive(true)
    } catch {
      print("Failed to set audio session category.")
    }

    return super.application(application, didFinishLaunchingWithOptions: launchOptions)
  }

  func didInitializeImplicitFlutterEngine(_ engineBridge: FlutterImplicitEngineBridge) {
    GeneratedPluginRegistrant.register(with: engineBridge.pluginRegistry)
    if let registrar = engineBridge.pluginRegistry.registrar(forPlugin: "TranslatorDocuments") {
      let channel = FlutterMethodChannel(name: "translator/documents", binaryMessenger: registrar.messenger())
      channel.setMethodCallHandler { call, result in
        guard call.method == "readPdf", let path = call.arguments as? String else {
          result(FlutterMethodNotImplemented)
          return
        }
        DispatchQueue.global(qos: .userInitiated).async {
          let document = PDFDocument(url: URL(fileURLWithPath: path))
          guard let document, !document.isLocked, document.allowsCopying, document.pageCount <= 200 else {
            DispatchQueue.main.async {
              result(FlutterError(code: "pdf_unreadable", message: "Could not read this PDF. Check whether it is damaged, protected, or over 200 pages.", details: nil))
            }
            return
          }
          let text = (0..<document.pageCount).compactMap { document.page(at: $0)?.string }.joined(separator: "\n")
          DispatchQueue.main.async { result(text) }
        }
      }
    }
  }
}
