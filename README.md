# DevLint

DevLint is a native macOS workspace for formatting Swift source with [SwiftFormat](https://github.com/nicklockwood/SwiftFormat).

## Features

- Native AppKit text editors with syntax highlighting and synchronized line-number rulers.
- Side-by-side source and formatted output.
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

## Formatting behavior

DevLint uses the SwiftFormat library directly. The app configures four-space indentation, LF line endings, a 100-column target, and preservation of existing argument/parameter/return-type wrapping where possible. The `DevLint/DevLint/.swiftformat` file contains the corresponding command-line configuration for contributors.

SwiftFormat is a source formatter, not a compiler or a Swift type checker. It normalizes supported formatting patterns; it does not repair arbitrary syntax errors or guarantee that code compiles. Invalid source is reported as a formatting failure rather than presented as successful output.

## License

See [LICENSE](LICENSE).
