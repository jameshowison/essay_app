import Foundation
import Speech
import AVFoundation

// On-device transcription with SpeechAnalyzer/SpeechTranscriber (macOS 26+).
@main struct T {
  static func main() async throws {
    let locale = Locale(identifier: "en-US")
    let tr = SpeechTranscriber(locale: locale, transcriptionOptions: [], reportingOptions: [], attributeOptions: [])
    if let req = try await AssetInventory.assetInstallationRequest(supporting: [tr]) {
      print("downloading speech model…"); try await req.downloadAndInstall()
    }
    for f in CommandLine.arguments.dropFirst() {
      let tr = SpeechTranscriber(locale: locale, transcriptionOptions: [], reportingOptions: [], attributeOptions: [])
      let analyzer = SpeechAnalyzer(modules: [tr])
      let file = try AVAudioFile(forReading: URL(fileURLWithPath: f))
      async let text: String = tr.results.reduce("") { $0 + String($1.text.characters) }
      if let last = try await analyzer.analyzeSequence(from: file) {
        try await analyzer.finalizeAndFinish(through: last)
      } else { await analyzer.cancelAndFinishNow() }
      print("=== \((f as NSString).lastPathComponent)\n\(try await text)\n")
    }
  }
}
