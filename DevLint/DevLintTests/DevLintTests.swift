import XCTest
@testable import DevLint

final class DevLintTests: XCTestCase {
    func testFormatterManagerReturnsFormattedOutput() {
        let formatter = StubFormatter { _ in "let value = 42" }
        let manager = FormatterManager(formatter: formatter)

        XCTAssertEqual(manager.format(code: "let value=42"), "let value = 42")
    }

    func testFormatterManagerReturnsOriginalInputWhenFormattingFails() {
        let input = "let value=42"
        let formatter = StubFormatter { _ in
            throw FormatterError.formattingFailed("Invalid source")
        }
        let manager = FormatterManager(formatter: formatter)

        XCTAssertEqual(manager.format(code: input), input)
    }

    func testFormatterManagerReturnsOriginalInputForUnexpectedErrors() {
        let input = "let value=42"
        let formatter = StubFormatter { _ in
            throw TestError.expectedFailure
        }
        let manager = FormatterManager(formatter: formatter)

        XCTAssertEqual(manager.format(code: input), input)
    }

    func testFormatResultReturnsFormattedOutput() {
        let manager = FormatterManager(formatter: StubFormatter { _ in "let value = 42" })

        XCTAssertEqual(try? manager.formatResult(code: "let value=42").get(), "let value = 42")
    }

    func testFormatResultPreservesFormatterError() {
        let manager = FormatterManager(formatter: StubFormatter { _ in
            throw FormatterError.formattingFailed("Invalid source")
        })

        guard case let .failure(error) = manager.formatResult(code: "invalid") else {
            return XCTFail("Expected formatting failure")
        }

        XCTAssertEqual(error.localizedDescription, "Formatting failed: Invalid source")
    }

    func testSwiftFormatAdapterFormatsSwiftSource() throws {
        let adapter = SwiftFormatAdapter()

        let result = try adapter.format(code: "let value=42")

        XCTAssertTrue(result.contains("let value = 42"))
    }

    func testSwiftFormatAdapterAcceptsValidMultilineString() throws {
        let adapter = SwiftFormatAdapter()
        let source = #"""
        func message() -> String {
            """
            Hello,
            \(name)!
            """
        }
        """#

        let result = try adapter.format(code: source)

        XCTAssertTrue(result.contains("Hello,"))
        XCTAssertTrue(result.contains("\\(name)!"))
    }
}

private struct StubFormatter: CodeFormatter {
    let handler: (String) throws -> String

    func format(code: String) throws -> String {
        try handler(code)
    }
}

private enum TestError: Error {
    case expectedFailure
}
