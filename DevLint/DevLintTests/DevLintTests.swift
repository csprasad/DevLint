//
//  DevLintTests.swift
//  DevLintTests
//
//  Created by CS Prasad on 18/03/25.
//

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

    func testSwiftFormatAdapterFormatsSwiftSource() throws {
        let adapter = SwiftFormatAdapter()

        let result = try adapter.format(code: "let value=42")

        XCTAssertTrue(result.contains("let value = 42"))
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
