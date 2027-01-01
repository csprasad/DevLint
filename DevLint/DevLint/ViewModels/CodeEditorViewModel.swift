import AppKit
import Foundation

@MainActor
final class CodeEditorViewModel: ObservableObject {
    @Published var inputCode = """
    import Foundation

    struct Greeting {
        let name: String

        func message() -> String {
            "Hello, \\(name)!"
        }
    }
    """
    @Published var lineNumbers: [Int] = [1]
    @Published var formattedLineNumbers: [Int] = [1]
    @Published var formattedCode = ""
    @Published private(set) var formattingError: String?
    @Published private(set) var hasCopiedOutput = false

    func formatSwiftCode() {
        formattingError = nil
        hasCopiedOutput = false

        switch FormatterManager.shared.formatResult(code: inputCode) {
        case let .success(output):
            formattedCode = output
            formattedLineNumbers = Self.lineNumbers(for: output)
        case let .failure(error):
            formattedCode = ""
            formattedLineNumbers = [1]
            formattingError = error.localizedDescription
        }
    }

    func copyToClipboard() {
        guard !formattedCode.isEmpty else { return }
        NSPasteboard.general.clearContents()
        hasCopiedOutput = NSPasteboard.general.setString(formattedCode, forType: .string)
    }

    func clear() {
        inputCode = ""
        formattedCode = ""
        formattingError = nil
        hasCopiedOutput = false
        updateLineNumbers()
        formattedLineNumbers = [1]
    }

    func updateLineNumbers() {
        lineNumbers = Self.lineNumbers(for: inputCode)
    }

    private static func lineNumbers(for source: String) -> [Int] {
        Array(1...max(source.components(separatedBy: .newlines).count, 1))
    }
}
