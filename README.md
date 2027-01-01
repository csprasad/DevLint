# DevLint

DevLint is a native macOS editor for formatting and reviewing Swift source code. It combines a side-by-side source and formatted-output workflow with syntax highlighting, line numbers, and selectable editor themes.

> **Status:** Active development. The first release focuses on a reliable Swift formatting workflow; it is not a replacement for Xcode or a compiler-backed diagnostics tool.

## Features

- Native macOS interface built with SwiftUI and AppKit.
- Editable source editor and selectable formatted output.
- Swift syntax highlighting.
- Line numbers in the editor.
- SwiftFormat-powered formatting.
- Default, Dark, and Solarized editor themes.
- Persistent theme and appearance preferences.
- Copy formatted output and clear both panes.

## Requirements

- macOS 12.7 or later.
- Xcode with the macOS SDK.
- Swift Package Manager resolves the SwiftFormat dependency automatically.

## Build and run

1. Clone the repository.
2. Open `DevLint/DevLint.xcodeproj` in Xcode.
3. Wait for Swift Package Manager to resolve dependencies.
4. Select the `DevLint` scheme and run the macOS app.

To run the unit tests from Xcode, select **Product → Test** (`⌘U`).

## Formatting workflow

1. Paste or write Swift source in the left editor.
2. Choose an editor theme from the toolbar if desired.
3. Select **Format**.
4. Review the formatted source in the right editor.
5. Select **Copy** to copy the formatted output.

Formatting is performed by SwiftFormat. DevLint does not currently run the Swift compiler or SwiftLint, and it does not claim to provide semantic diagnostics or automatic code fixes beyond formatting.

## Project structure

- `App/` — application entry point.
- `Components/` — AppKit-backed code editor.
- `Core/` and `Models/` — theme state and theme model.
- `SyntaxHighlighting/` — Swift syntax highlighting.
- `Utilities/Formatters/` — formatter abstraction and SwiftFormat adapter.
- `ViewModels/` and `Views/` — editor state and interface.
- `DevLintTests/` — unit tests.

## Known limitations

- The editor is designed for individual Swift source files, not full Xcode projects.
- Syntax coloring is lightweight highlighting, not compiler parsing.
- Bracket matching, diagnostics, multi-tab editing, and SwiftLint integration are not included in this first-release scope.

## Contributing

Bug reports and focused pull requests are welcome. Please include reproduction steps and test any editor behavior changes on macOS.

## License

MIT. See [LICENSE](LICENSE).
