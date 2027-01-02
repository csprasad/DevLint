# DevLint Wiki and Guides

These guides are maintained in the repository so documentation changes can be reviewed alongside code changes.

## Guides

- [Project overview and validation pipeline](../README.md#validation-and-formatting)
- [Contributing](../CONTRIBUTING.md)
- [CI checks and release packaging](RELEASING.md)

## Project purpose

DevLint is a native macOS workspace for checking Swift syntax and formatting valid Swift source with SwiftFormat.

## Processing pipeline

1. SwiftParser parses the source and produces syntax diagnostics.
2. If syntax errors exist, formatting stops and diagnostics are shown.
3. Valid source is passed to SwiftFormat.
4. The formatted result is displayed separately from the source.

Syntax validation is parser-level validation. It is not a replacement for type checking or compiling the user's project.

## Project boundaries

- The app is a native macOS application.
- SwiftFormat performs the actual formatting.
- SwiftParser validates syntax before formatting.
- CI's SwiftFormat lint step checks the repository's own Swift source; it does not modify files.
- Changes to app behaviour should include appropriate tests and manual verification.
