import XCTest
@testable import DevLint

final class DevLintTests: XCTestCase {
    func testFormatterNormalizesSwiftDeclarationsAndSpacing() throws {
        let source = """
        struct Greeting {
        let name:String
        func message() ->String {
        "Hello, \\(name)!"
        }
        }
        """

        let output = try SwiftFormatAdapter().format(code: source)

        XCTAssertTrue(output.contains("let name: String"))
        XCTAssertTrue(output.contains("func message() -> String"))
        XCTAssertTrue(output.contains("\"Hello, \\(name)!\""))
    }

    func testFormattingIsIdempotent() throws {
        let source = """
        struct Greeting {
        let name:String
        func message() ->String {
        "Hello, \\(name)!"
        }
        }
        """

        let formatter = SwiftFormatAdapter()
        let firstPass = try formatter.format(code: source)
        let secondPass = try formatter.format(code: firstPass)

        XCTAssertEqual(firstPass, secondPass)
    }

    func testFormatterManagerPropagatesFormattingErrors() {
        let manager = FormatterManager(formatter: FailingFormatter())

        XCTAssertThrowsError(try manager.format(code: "let value = 1"))
    }
}

private struct FailingFormatter: CodeFormatter {
    func format(code: String) throws -> String {
        throw FormatterError.formattingFailed("Expected test failure")
    }
}
