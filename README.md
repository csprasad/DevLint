# DevLint

DevLint is a native macOS workspace for validating Swift syntax and formatting Swift source with [SwiftFormat](https://github.com/nicklockwood/SwiftFormat).

## Features

- Native AppKit text editors with syntax highlighting and synchronized line-number rulers.
- Side-by-side source and formatted output.
- Swift syntax validation before formatting.
- Invalid Swift syntax is rejected with line and column diagnostics; invalid source is never shown as successfully formatted.
- SwiftFormat integration with a predictable four-space indentation and 100-column style.
- Open `.swift` source files and save formatted output.
- Copy formatted output and clear the workspace.
- Dark, light, and Solarized editor themes.
- Formatting errors are reported; failed formatting never silently replaces the output with unformatted source.
- macOS-native window sizing, scrolling, text selection, undo, and find support.

## Requirements

- macOS 12.7 or later.
- Xcode 15 or later.

## Build

1. Clone the repository.
2. Open `DevLint/DevLint.xcodeproj` in Xcode.
3. Allow Xcode to resolve the Swift Package dependencies.
4. Select the `DevLint` scheme and run.

To run the unit tests from Terminal:

```sh
xcodebuild test \
  -project DevLint/DevLint.xcodeproj \
  -scheme DevLint \
  -destination 'platform=macOS' \
  CODE_SIGNING_ALLOWED=NO
```

## Validation and formatting behavior

DevLint uses SwiftParser from [swift-syntax](https://github.com/swiftlang/swift-syntax) to parse source and collect syntax diagnostics before invoking SwiftFormat. If the parser reports an error, formatting stops and the output pane remains empty while the error is shown to the user.

Syntax validation is not type checking or a complete build. It catches parser-level errors, but it does not prove that symbols exist, types match, modules are available, or the project compiles.

After validation succeeds, DevLint uses the SwiftFormat library directly. The app configures four-space indentation, LF line endings, a 100-column target, and preservation of existing argument/parameter/return-type wrapping where possible. The `DevLint/DevLint/.swiftformat` file contains the corresponding command-line configuration for contributors.

## License

See [LICENSE](LICENSE).
