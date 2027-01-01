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
    @Published private(set) var statusMessage: String?
    @Published private(set) var hasCopiedOutput = false
    @Published private(set) var sourceFileURL: URL?

    init() {
        updateLineNumbers()
    }

    func openSourceFile() {
        let panel = NSOpenPanel()
        panel.allowedFileTypes = ["swift"]
        panel.allowsMultipleSelection = false
        panel.canChooseDirectories = false
        panel.prompt = "Open Swift File"

        guard panel.runModal() == .OK, let url = panel.url else { return }

        do {
            inputCode = try String(contentsOf: url, encoding: .utf8)
            sourceFileURL = url
            statusMessage = "Opened \(url.lastPathComponent)"
            formattingError = nil
            formattedCode = ""
            formattedLineNumbers = [1]
            updateLineNumbers()
        } catch {
            formattingError = "Could not open file: \(error.localizedDescription)"
            statusMessage = nil
        }
    }

    func saveFormattedOutput() {
        guard !formattedCode.isEmpty else {
            formattingError = "Format the source before saving output."
            return
        }

        let panel = NSSavePanel()
        panel.allowedFileTypes = ["swift"]
        panel.nameFieldStringValue = outputFileName
        panel.canCreateDirectories = true
        panel.prompt = "Save Formatted Swift"

        guard panel.runModal() == .OK, let url = panel.url else { return }

        do {
            try formattedCode.write(to: url, atomically: true, encoding: .utf8)
            statusMessage = "Saved \(url.lastPathComponent)"
            formattingError = nil
        } catch {
            formattingError = "Could not save file: \(error.localizedDescription)"
            statusMessage = nil
        }
    }

    func formatSwiftCode() {
        formattingError = nil
        statusMessage = nil
        hasCopiedOutput = false

        switch FormatterManager.shared.formatResult(code: inputCode) {
        case let .success(output):
            formattedCode = output
            formattedLineNumbers = Self.lineNumbers(for: output)
            statusMessage = "Formatting complete"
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
        statusMessage = hasCopiedOutput ? "Formatted code copied" : nil
    }

    func clear() {
        inputCode = ""
        formattedCode = ""
        formattingError = nil
        statusMessage = nil
        hasCopiedOutput = false
        updateLineNumbers()
        formattedLineNumbers = [1]
    }

    func updateLineNumbers() {
        lineNumbers = Self.lineNumbers(for: inputCode)
    }

    private var outputFileName: String {
        let baseName = sourceFileURL?.deletingPathExtension().lastPathComponent ?? "Formatted"
        return "\(baseName)-formatted.swift"
    }

    private static func lineNumbers(for source: String) -> [Int] {
        Array(1...max(source.components(separatedBy: .newlines).count, 1))
    }
}
