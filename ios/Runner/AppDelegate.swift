import AudioToolbox
import Flutter
import ImageIO
import PhotosUI
import UIKit
import UniformTypeIdentifiers

@main
@objc class AppDelegate: FlutterAppDelegate, FlutterImplicitEngineDelegate,
  UIDocumentPickerDelegate, PHPickerViewControllerDelegate
{
  private var audio: FlutterMethodChannel?
  private var shared: URL?
  private var picking: FlutterResult?
  private var pickingPhoto: FlutterResult?

  func didInitializeImplicitFlutterEngine(_ engineBridge: FlutterImplicitEngineBridge) {
    GeneratedPluginRegistrant.register(with: engineBridge.pluginRegistry)
    setUpChannels(engineBridge.applicationRegistrar.messenger())
  }

  /// Takes audio opened in the app from another one. iOS has copied it for us.
  func receive(_ contexts: Set<UIOpenURLContext>) {
    guard let url = contexts.first(where: { $0.url.isFileURL })?.url else { return }
    shared = url
    audio?.invokeMethod("shared", arguments: nil)
  }

  private func setUpChannels(_ messenger: FlutterBinaryMessenger) {
    FlutterMethodChannel(name: "deng/screen", binaryMessenger: messenger)
      .setMethodCallHandler { call, result in
        guard call.method == "keepOn" else { return result(FlutterMethodNotImplemented) }
        UIApplication.shared.isIdleTimerDisabled = call.arguments as? Bool ?? false
        result(nil)
      }
    let audio = FlutterMethodChannel(name: "deng/audio", binaryMessenger: messenger)
    audio.setMethodCallHandler { [weak self] call, result in
      guard let self else { return result(nil) }
      switch call.method {
      case "takeShared":
        result(self.shared?.path)
        self.shared = nil
      case "pick":
        self.pick(result)
      case "decode":
        guard let paths = call.arguments as? [String: String],
          let source = paths["source"], let target = paths["path"]
        else { return result(FlutterError(code: "decode", message: "No file", details: nil)) }
        DispatchQueue.global(qos: .userInitiated).async {
          let source = URL(fileURLWithPath: source)
          let outcome = Result { try decodeAudio(source, to: URL(fileURLWithPath: target)) }
          // Both ways in hand us a copy of our own.
          try? FileManager.default.removeItem(at: source)
          DispatchQueue.main.async {
            switch outcome {
            case .success: result(nil)
            case .failure(let error):
              result(FlutterError(code: "decode", message: "\(error)", details: nil))
            }
          }
        }
      default:
        result(FlutterMethodNotImplemented)
      }
    }
    self.audio = audio
    FlutterMethodChannel(name: "deng/photo", binaryMessenger: messenger)
      .setMethodCallHandler { [weak self] call, result in
        guard call.method == "pick" else { return result(FlutterMethodNotImplemented) }
        guard let self else { return result(nil) }
        self.pickPhoto(result)
      }
    FlutterMethodChannel(name: "deng/assistant", binaryMessenger: messenger)
      .setMethodCallHandler { [weak self] call, result in
        guard call.method == "ask" else { return result(FlutterMethodNotImplemented) }
        guard let self, let ask = call.arguments as? [String: String],
          let link = ask["link"].flatMap(URL.init(string:)),
          let page = ask["page"].flatMap(URL.init(string:))
        else { return result(FlutterError(code: "ask", message: "No link", details: nil)) }
        self.ask(link, page, result)
      }
  }

  /// Goes straight into the other app by a link of its own, with no menu in between.
  /// Without the app its page opens in the browser.
  private func ask(_ link: URL, _ page: URL, _ result: @escaping FlutterResult) {
    UIApplication.shared.open(link, options: [.universalLinksOnly: true]) { opened in
      if opened { return result(nil) }
      UIApplication.shared.open(page) { opened in
        result(opened ? nil : FlutterError(code: "ask", message: "Cannot open", details: nil))
      }
    }
  }

  /// Opens the phone's own photo picker, which needs no permission.
  private func pickPhoto(_ result: @escaping FlutterResult) {
    let scene = UIApplication.shared.connectedScenes.compactMap { $0 as? UIWindowScene }.first
    guard let root = scene?.windows.first?.rootViewController else {
      return result(nil)
    }
    pickingPhoto?(nil)
    pickingPhoto = result
    var options = PHPickerConfiguration()
    options.filter = .images
    options.selectionLimit = 1
    let picker = PHPickerViewController(configuration: options)
    picker.delegate = self
    // A sheet that is swiped away says nothing, so it has to be closed by its button.
    picker.isModalInPresentation = true
    root.present(picker, animated: true)
  }

  func picker(_ picker: PHPickerViewController, didFinishPicking results: [PHPickerResult]) {
    picker.dismiss(animated: true)
    guard let result = pickingPhoto else { return }
    pickingPhoto = nil
    guard let provider = results.first?.itemProvider else { return result(nil) }
    // Called on a queue of its own; the file is gone once it returns.
    provider.loadFileRepresentation(forTypeIdentifier: UTType.image.identifier) { url, error in
      let outcome = Result { () throws -> String in
        guard let url else { throw error ?? CocoaError(.fileReadUnknown) }
        return try readPhoto(url)
      }
      DispatchQueue.main.async {
        switch outcome {
        case .success(let path): result(path)
        case .failure(let error):
          result(FlutterError(code: "photo", message: "\(error)", details: nil))
        }
      }
    }
  }

  private func pick(_ result: @escaping FlutterResult) {
    let scene = UIApplication.shared.connectedScenes.compactMap { $0 as? UIWindowScene }.first
    guard let root = scene?.windows.first?.rootViewController else {
      return result(nil)
    }
    picking?(nil)
    picking = result
    let types = [UTType.audio] + ["opus", "ogg", "oga"].compactMap { UTType(filenameExtension: $0) }
    let picker = UIDocumentPickerViewController(forOpeningContentTypes: types, asCopy: true)
    picker.delegate = self
    root.present(picker, animated: true)
  }

  func documentPicker(
    _ controller: UIDocumentPickerViewController, didPickDocumentsAt urls: [URL]
  ) {
    picking?(urls.first?.path)
    picking = nil
  }

  func documentPickerWasCancelled(_ controller: UIDocumentPickerViewController) {
    picking?(nil)
    picking = nil
  }
}

class SceneDelegate: FlutterSceneDelegate {
  override func scene(
    _ scene: UIScene, willConnectTo session: UISceneSession,
    options connectionOptions: UIScene.ConnectionOptions
  ) {
    super.scene(scene, willConnectTo: session, options: connectionOptions)
    receive(connectionOptions.urlContexts)
  }

  override func scene(_ scene: UIScene, openURLContexts URLContexts: Set<UIOpenURLContext>) {
    super.scene(scene, openURLContexts: URLContexts)
    receive(URLContexts)
  }

  private func receive(_ contexts: Set<UIOpenURLContext>) {
    (UIApplication.shared.delegate as? AppDelegate)?.receive(contexts)
  }
}

/// Writes an upright, not too large copy of a photo, without its metadata, and
/// returns its path.
private func readPhoto(_ source: URL) throws -> String {
  let options =
    [
      kCGImageSourceCreateThumbnailFromImageAlways: true,
      kCGImageSourceCreateThumbnailWithTransform: true,
      kCGImageSourceThumbnailMaxPixelSize: 2400,
    ] as [CFString: Any] as CFDictionary
  guard let file = CGImageSourceCreateWithURL(source as CFURL, nil),
    let image = CGImageSourceCreateThumbnailAtIndex(file, 0, options),
    // Only the pixels are written: no place, time or camera.
    let jpeg = UIImage(cgImage: image).jpegData(compressionQuality: 0.93)
  else { throw CocoaError(.fileReadCorruptFile) }
  let target = FileManager.default.temporaryDirectory
    .appendingPathComponent("photo_\(UUID().uuidString).jpg")
  try jpeg.write(to: target)
  return target.path
}

/// Turns any audio the phone can play into 16 kHz mono 16-bit samples.
private func decodeAudio(_ source: URL, to target: URL) throws {
  func check(_ status: OSStatus) throws {
    if status != noErr { throw NSError(domain: NSOSStatusErrorDomain, code: Int(status)) }
  }

  var opened: ExtAudioFileRef?
  try check(ExtAudioFileOpenURL(source as CFURL, &opened))
  guard let file = opened else { throw CocoaError(.fileReadUnknown) }
  defer { ExtAudioFileDispose(file) }

  var format = AudioStreamBasicDescription(
    mSampleRate: 16000, mFormatID: kAudioFormatLinearPCM,
    mFormatFlags: kAudioFormatFlagIsSignedInteger | kAudioFormatFlagIsPacked,
    mBytesPerPacket: 2, mFramesPerPacket: 1, mBytesPerFrame: 2,
    mChannelsPerFrame: 1, mBitsPerChannel: 16, mReserved: 0)
  try check(
    ExtAudioFileSetProperty(
      file, kExtAudioFileProperty_ClientDataFormat,
      UInt32(MemoryLayout.size(ofValue: format)), &format))

  FileManager.default.createFile(atPath: target.path, contents: nil)
  let output = try FileHandle(forWritingTo: target)
  defer { try? output.close() }
  let capacity: UInt32 = 1 << 15
  var samples = [Int16](repeating: 0, count: Int(capacity))
  while true {
    var frames = capacity
    try samples.withUnsafeMutableBytes { bytes in
      var list = AudioBufferList(
        mNumberBuffers: 1,
        mBuffers: AudioBuffer(
          mNumberChannels: 1, mDataByteSize: UInt32(bytes.count), mData: bytes.baseAddress))
      try check(ExtAudioFileRead(file, &frames, &list))
    }
    if frames == 0 { break }
    try samples.withUnsafeBytes { bytes in
      try output.write(contentsOf: Data(bytes.prefix(Int(frames) * 2)))
    }
  }
}
