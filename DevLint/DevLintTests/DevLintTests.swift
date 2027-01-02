@testable import DevLint
import XCTest

final class DevLintTests: XCTestCase {
    func testFormatterNormalizesSwiftDeclarationsAndSpacing() throws {
        let source = """
        struct Greeting {
        let name:String
        func message() ->String {
        "Hello"
        }
        }
        """

        let output = try SwiftFormatAdapter().format(code: source)

        XCTAssertTrue(output.contains("let name: String"))
        XCTAssertTrue(output.contains("func message() -> String"))
        XCTAssertTrue(output.contains("\"Hello\""))
    }

    func testFormattingIsIdempotent() throws {
        let source = """
        struct Greeting {
        let name:String
        func message() ->String {
        "Hello"
        }
        }
        """

        let formatter = SwiftFormatAdapter()
        let firstPass = try formatter.format(code: source)
        let secondPass = try formatter.format(code: firstPass)

        XCTAssertEqual(firstPass, secondPass)
    }

    func testSyntaxValidatorAcceptsValidSwift() throws {
        XCTAssertNoThrow(try SwiftSyntaxValidator().validate("struct Greeting {}"))
    }

    func testSyntaxValidatorRejectsIdentifiersContainingSpaces() {
        XCTAssertThrowsError(
            try SwiftSyntaxValidator().validate("struct Gre eting {}")
        ) { error in
            guard let formatterError = error as? FormatterError,
                  case let .invalidSwiftSyntax(diagnostics) = formatterError
            else {
                return XCTFail("Expected invalidSwiftSyntax, got: \(error)")
            }
            XCTAssertFalse(diagnostics.isEmpty)
            XCTAssertTrue(diagnostics[0].contains("Line 1"))
        }
    }

    func testFormatterRejectsInvalidSyntaxBeforeFormatting() {
        XCTAssertThrowsError(
            try SwiftFormatAdapter().format(code: "struct Gre eting {}")
        ) { error in
            guard let formatterError = error as? FormatterError,
                  case .invalidSwiftSyntax = formatterError
            else {
                return XCTFail(
                    "Expected syntax validation to fail before formatting, got: \(error)"
                )
            }
        }
    }

    func testFormatterManagerPropagatesFormattingErrors() {
        let manager = FormatterManager(formatter: FailingFormatter())

        XCTAssertThrowsError(try manager.format(code: "let value = 1"))
    }
}

private struct FailingFormatter: CodeFormatter {
    func format(code _: String) throws -> String {
        throw FormatterError.formattingFailed("Expected test failure")
    }
}
