import Foundation
import CoreGraphics
import CoreText
@testable import NextPageCore

enum TestPDF {
    static func data(pageCount: Int) -> Data {
        let data = NSMutableData()
        var mediaBox = CGRect(x: 0, y: 0, width: 200, height: 300)
        guard let consumer = CGDataConsumer(data: data as CFMutableData),
              let context = CGContext(consumer: consumer, mediaBox: &mediaBox, nil) else {
            return Data()
        }
        let font = CTFontCreateWithName("Helvetica" as CFString, 48, nil)
        let attrs: [NSAttributedString.Key: Any] = [NSAttributedString.Key(kCTFontAttributeName as String): font]
        for number in 1...max(pageCount, 1) {
            context.beginPDFPage(nil)
            let line = CTLineCreateWithAttributedString(NSAttributedString(string: "\(number)", attributes: attrs))
            context.textPosition = CGPoint(x: 60, y: 150)
            CTLineDraw(line, context)
            context.endPDFPage()
        }
        context.closePDF()
        return data as Data
    }
}

func makeTempDirectory() -> URL {
    let url = FileManager.default.temporaryDirectory.appendingPathComponent("nextpage-tests-\(UUID().uuidString)")
    try? FileManager.default.createDirectory(at: url, withIntermediateDirectories: true)
    return url
}

func writePDF(pages: Int, to directory: URL, name: String = "sample.pdf") -> URL {
    let url = directory.appendingPathComponent(name)
    try! TestPDF.data(pageCount: pages).write(to: url)
    return url
}

func makeIsolatedSettings() -> (store: SettingsStore, suiteName: String) {
    let suiteName = "nextpage-tests.\(UUID().uuidString)"
    let defaults = UserDefaults(suiteName: suiteName)!
    defaults.removePersistentDomain(forName: suiteName)
    return (SettingsStore(defaults: defaults), suiteName)
}
