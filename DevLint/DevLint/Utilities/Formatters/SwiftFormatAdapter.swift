import SwiftFormat

final class SwiftFormatAdapter: CodeFormatter {
    private let syntaxValidator: SwiftSyntaxValidating

    init(syntaxValidator: SwiftSyntaxValidating = SwiftSyntaxValidator()) {
        self.syntaxValidator = syntaxValidator
    }

    func format(code: String) throws -> String {
        try syntaxValidator.validate(code)

        var options = FormatOptions()
        options.indent = "    "
        options.linebreak = "\n"
        options.maxWidth = 100
        options.swiftVersion = "5.0"
        options.wrapArguments = .preserve
        options.wrapParameters = .preserve
        options.wrapReturnType = .never
        options.wrapEffects = .never
        options.fragment = false

        do {
            return try SwiftFormat.format(code, options: options).output
        } catch {
            throw FormatterError.formattingFailed(error.localizedDescription)
        }
    }
}
