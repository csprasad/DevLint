import Foundation

protocol CodeFormatter {
    func format(code: String) throws -> String
}

final class FormatterManager {
    static let shared = FormatterManager()

    private let formatter: CodeFormatter

    init(formatter: CodeFormatter = SwiftFormatAdapter()) {
        self.formatter = formatter
    }

    func formatResult(code: String) -> Result<String, FormatterError> {
        do {
            return .success(try formatter.format(code: code))
        } catch let error as FormatterError {
            return .failure(error)
        } catch {
            return .failure(.formattingFailed(error.localizedDescription))
        }
    }

    /// Compatibility helper for callers that intentionally keep the original text on failure.
    func format(code: String) -> String {
        (try? formatter.format(code: code)) ?? code
    }
}

enum FormatterError: LocalizedError {
    case formattingFailed(String)

    var errorDescription: String? {
        switch self {
        case let .formattingFailed(message):
            return "Formatting failed: \(message)"
        }
    }
}
