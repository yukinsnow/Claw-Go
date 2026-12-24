// Portions adapted from DSH Go (https://github.com/ccch1mneyyy/dsh-Go),
// app/ios/Runner/DshPlugin.swift, AGPL-3.0.

import Flutter
import Photos
import QuickLook
import UIKit

/// `claw/files` and `claw/media`: open and save what a conversation delivered.
final class ClawFiles: NSObject, FlutterPlugin, QLPreviewControllerDataSource {
  private var previewing: URL?

  static func register(with registrar: any FlutterPluginRegistrar) {
    let plugin = ClawFiles()
    for name in ["claw/files", "claw/media"] {
      let channel = FlutterMethodChannel(name: name, binaryMessenger: registrar.messenger())
      registrar.addMethodCallDelegate(plugin, channel: channel)
    }
    registrar.publish(plugin)
  }

  func handle(_ call: FlutterMethodCall, result: @escaping FlutterResult) {
    let args = call.arguments as? [String: Any] ?? [:]
    let path = args["path"] as? String ?? ""
    let name = args["name"] as? String ?? ""
    switch call.method {
    case "open": open(path: path, name: name, result: result)
    case "save": save(path: path, name: name, result: result)
    case "saveImage":
      guard let bytes = args["bytes"] as? FlutterStandardTypedData, !name.isEmpty else {
        return result(FlutterError(code: "invalid", message: "no image", details: nil))
      }
      saveImage(bytes.data, name: name, result: result)
    case "openSettings":
      guard let url = URL(string: UIApplication.openSettingsURLString) else { return result(false) }
      UIApplication.shared.open(url) { result($0) }
    default: result(FlutterMethodNotImplemented)
    }
  }

  // MARK: Open

  private func open(path: String, name: String, result: FlutterResult) {
    guard FileManager.default.isReadableFile(atPath: path), let top = Self.topViewController() else {
      return result(FlutterError(code: "missing", message: "no such file", details: nil))
    }
    let url: URL
    do {
      url = try named(URL(fileURLWithPath: path), as: name)
    } catch {
      return result(FlutterError(code: "failed", message: error.localizedDescription, details: nil))
    }
    if QLPreviewController.canPreview(url as NSURL) {
      previewing = url
      let preview = QLPreviewController()
      preview.dataSource = self
      top.present(preview, animated: true)
    } else {
      let share = UIActivityViewController(activityItems: [url], applicationActivities: nil)
      if let popover = share.popoverPresentationController {
        popover.sourceView = top.view
        popover.sourceRect = CGRect(x: top.view.bounds.midX, y: top.view.bounds.midY, width: 0, height: 0)
        popover.permittedArrowDirections = []
      }
      top.present(share, animated: true)
    }
    result(nil)
  }

  /// Previews go by the file's extension, and the cache stores files under hashed names.
  private func named(_ url: URL, as name: String) throws -> URL {
    let shown = (name as NSString).lastPathComponent
    guard !shown.isEmpty, shown != url.lastPathComponent else { return url }
    let manager = FileManager.default
    let folder = manager.temporaryDirectory.appendingPathComponent("open/\(UUID().uuidString)", isDirectory: true)
    try manager.createDirectory(at: folder, withIntermediateDirectories: true)
    let copy = folder.appendingPathComponent(shown)
    try manager.copyItem(at: url, to: copy)
    return copy
  }

  func numberOfPreviewItems(in controller: QLPreviewController) -> Int { previewing == nil ? 0 : 1 }

  func previewController(_ controller: QLPreviewController, previewItemAt index: Int) -> any QLPreviewItem {
    (previewing ?? URL(fileURLWithPath: "/")) as NSURL
  }

  // MARK: Save

  /// Into the app's Documents, which Files shows under the app's name.
  private func save(path: String, name: String, result: @escaping FlutterResult) {
    DispatchQueue.global(qos: .userInitiated).async {
      let manager = FileManager.default
      let outcome: Any
      do {
        let documents = try manager.url(for: .documentDirectory, in: .userDomainMask, appropriateFor: nil, create: true)
        let source = URL(fileURLWithPath: path)
        let wanted = (name as NSString).lastPathComponent
        let target = Self.free(in: documents, name: wanted.isEmpty ? source.lastPathComponent : wanted)
        try manager.copyItem(at: source, to: target)
        outcome = "Claw-Go/\(target.lastPathComponent)"
      } catch {
        outcome = FlutterError(code: "failed", message: error.localizedDescription, details: nil)
      }
      DispatchQueue.main.async { result(outcome) }
    }
  }

  /// `report.pdf`, then `report (1).pdf`, the first name not taken.
  private static func free(in folder: URL, name: String) -> URL {
    let stem = (name as NSString).deletingPathExtension
    let ext = (name as NSString).pathExtension
    var candidate = folder.appendingPathComponent(name)
    var number = 1
    while FileManager.default.fileExists(atPath: candidate.path) {
      candidate = folder.appendingPathComponent(ext.isEmpty ? "\(stem) (\(number))" : "\(stem) (\(number)).\(ext)")
      number += 1
    }
    return candidate
  }

  /// Add-only access: saving doesn't need to read the rest of the library.
  private func saveImage(_ data: Data, name: String, result: @escaping FlutterResult) {
    PHPhotoLibrary.requestAuthorization(for: .addOnly) { status in
      guard status == .authorized || status == .limited else {
        return DispatchQueue.main.async {
          result(FlutterError(code: "permission", message: "photos refused", details: nil))
        }
      }
      PHPhotoLibrary.shared().performChanges({
        let options = PHAssetResourceCreationOptions()
        options.originalFilename = name
        PHAssetCreationRequest.forAsset().addResource(with: .photo, data: data, options: options)
      }) { saved, error in
        DispatchQueue.main.async {
          result(saved ? "Photos/\(name)" : FlutterError(code: "failed", message: error?.localizedDescription, details: nil))
        }
      }
    }
  }

  private static func topViewController() -> UIViewController? {
    let scenes = UIApplication.shared.connectedScenes.compactMap { $0 as? UIWindowScene }
    let scene = scenes.first { $0.activationState == .foregroundActive } ?? scenes.first
    var top = scene?.windows.first { $0.isKeyWindow }?.rootViewController
    while let presented = top?.presentedViewController { top = presented }
    return top
  }
}
