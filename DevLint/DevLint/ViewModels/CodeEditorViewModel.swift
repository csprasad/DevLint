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
    @Published private(set) var lineNumbers: [Int] = [1]
    @Published var formattedCode = ""
    @Published private(set) var formattingError: String?
    @Published private(set) var hasCopiedOutput = false

    func formatSwiftCode() {
        formattingError = nil
        hasCopiedOutput = false

        switch FormatterManager.shared.formatResult(code: inputCode) {
        case let .success(output):
            formattedCode = output
        case let .failure(error):
            formattedCode = ""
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
    }

    func updateLineNumbers() {
        let lineCount = max(inputCode.components(separatedBy: .newlines).count, 1)
        lineNumbers = Array(1...lineCount)
    }
}
