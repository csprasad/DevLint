import SwiftDiagnostics
import SwiftParser
import SwiftParserDiagnostics
import SwiftSyntax

protocol SwiftSyntaxValidating {
    func validate(_ source: String) throws
}

struct SwiftSyntaxValidator: SwiftSyntaxValidating {
    func validate(_ source: String) throws {
        let syntax = Parser.parse(source: source)
        let diagnostics = ParseDiagnosticsGenerator.diagnostics(for: syntax)
        let errors = diagnostics.filter { $0.diagMessage.severity == .error }

        guard !errors.isEmpty else { return }

        let converter = SourceLocationConverter(fileName: "<input>", tree: syntax)
        let messages = errors.map { diagnostic -> String in
            let location = diagnostic.location(converter: converter)
            return "Line \(location.line), column \(location.column): \(diagnostic.message)"
        }

        throw FormatterError.invalidSwiftSyntax(messages)
    }
}
