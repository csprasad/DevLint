import AppKit
import Combine
import Foundation
import UniformTypeIdentifiers

final class CodeEditorViewModel: ObservableObject {
    @Published var inputCode = """
    import Foundation

    struct Greeting {
        let name: String

        func message() -> String {
            "Hello, \\(name)!"
        }
    }
    """ {
        didSet {
            guard inputCode != oldValue else { return }
            formattedCode = ""
            formattingError = nil
            statusMessage = "Source changed — format to update output"
            if isFormatting {
                formatRequestID = UUID()
                isFormatting = false
            }
        }
    }

    @Published private(set) var formattedCode = ""
    @Published private(set) var isFormatting = false
    @Published private(set) var formattingError: String?
    @Published private(set) var statusMessage = "Ready"
    @Published private(set) var sourceFileName: String?

    private let formatter: FormatterManager
    private var formatRequestID = UUID()

    init(formatter: FormatterManager = FormatterManager()) {
        self.formatter = formatter
    }

    var sourceLineCount: Int {
        lineCount(for: inputCode)
    }

    var formattedLineCount: Int {
        lineCount(for: formattedCode)
    }

    func formatSwiftCode() {
        guard !isFormatting else { return }
        guard !inputCode.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else {
            formattedCode = ""
            formattingError = nil
            statusMessage = "Nothing to format"
            return
        }

        let source = inputCode
        let requestID = UUID()
        formatRequestID = requestID
        isFormatting = true
        formattingError = nil
        statusMessage = "Formatting…"

        let formatter = self.formatter
        DispatchQueue.global(qos: .userInitiated).async { [weak self] in
            let result: Result<String, Error>
            do {
                result = try .success(formatter.format(code: source))
            } catch {
                result = .failure(error)
            }

            DispatchQueue.main.async {
                guard let self, self.formatRequestID == requestID else { return }
                self.isFormatting = false
                guard self.inputCode == source else {
                    self.statusMessage = "Source changed — format again"
                    return
                }

                switch result {
                case let .success(output):
                    self.formattedCode = output
                    self.formattingError = nil
                    self.statusMessage = "Formatting complete"
                case let .failure(error):
                    self.formattedCode = ""
                    self.formattingError = error.localizedDescription
                    self.statusMessage = "Formatting failed"
                }
            }
        }
    }

    func openSourceFile() {
        let panel = NSOpenPanel()
        panel.title = "Open Swift Source"
        panel.message = "Choose a Swift source file to format."
        panel.allowedContentTypes = [.swiftSource, .plainText]
        panel.allowsMultipleSelection = false
        panel.canChooseDirectories = false

        guard panel.runModal() == .OK, let url = panel.url else { return }

        formatRequestID = UUID()
        isFormatting = false

        let didAccess = url.startAccessingSecurityScopedResource()
        defer {
            if didAccess {
                url.stopAccessingSecurityScopedResource()
            }
        }

        do {
            inputCode = try String(contentsOf: url, encoding: .utf8)
            formattedCode = ""
            formattingError = nil
            sourceFileName = url.lastPathComponent
            statusMessage = "Opened \(url.lastPathComponent)"
        } catch {
            formattingError = "Could not open file: \(error.localizedDescription)"
            statusMessage = "Open failed"
        }
    }

    func saveFormattedFile() {
        guard !formattedCode.isEmpty else {
            statusMessage = "There is no formatted output to save"
            return
        }

        let panel = NSSavePanel()
        panel.title = "Save Formatted Swift"
        panel.nameFieldStringValue = suggestedOutputFileName
        panel.allowedContentTypes = [.swiftSource]
        panel.canCreateDirectories = true

        guard panel.runModal() == .OK, let url = panel.url else { return }

        do {
            try formattedCode.write(to: url, atomically: true, encoding: .utf8)
            statusMessage = "Saved \(url.lastPathComponent)"
            formattingError = nil
        } catch {
            formattingError = "Could not save file: \(error.localizedDescription)"
            statusMessage = "Save failed"
        }
    }

    func copyToClipboard() {
        guard !formattedCode.isEmpty else {
            statusMessage = "There is no formatted output to copy"
            return
        }

        NSPasteboard.general.clearContents()
        NSPasteboard.general.setString(formattedCode, forType: .string)
        statusMessage = "Formatted code copied"
    }

    func clear() {
        formatRequestID = UUID()
        isFormatting = false
        inputCode = ""
        formattedCode = ""
        formattingError = nil
        sourceFileName = nil
        statusMessage = "Editor cleared"
    }

    private var suggestedOutputFileName: String {
        guard let sourceFileName else { return "Formatted.swift" }
        let baseName = URL(fileURLWithPath: sourceFileName).deletingPathExtension()
            .lastPathComponent
        return "\(baseName)-formatted.swift"
    }

    private func lineCount(for source: String) -> Int {
        guard !source.isEmpty else { return 1 }
        return source.reduce(into: 1) { count, character in
            if character == "\n" { count += 1 }
        }
    }
}
