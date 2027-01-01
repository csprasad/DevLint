import Foundation

protocol CodeFormatter {
    func format(code: String) throws -> String
}

final class FormatterManager {
    private let formatter: CodeFormatter

    init(formatter: CodeFormatter = SwiftFormatAdapter()) {
        self.formatter = formatter
    }

    func format(code: String) throws -> String {
        try formatter.format(code: code)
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
