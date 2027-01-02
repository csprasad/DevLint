# DevLint

[![Tests](https://github.com/csprasad/DevLint/actions/workflows/macos.yml/badge.svg?branch=main)](https://github.com/csprasad/DevLint/actions/workflows/macos.yml)
[![Latest Release](https://img.shields.io/github/v/release/csprasad/DevLint?display_name=tag&sort=semver)](https://github.com/csprasad/DevLint/releases/latest)
[![License](https://img.shields.io/github/license/csprasad/DevLint)](LICENSE)
![Platform](https://img.shields.io/badge/platform-macOS-111111)
![Swift](https://img.shields.io/badge/Swift-5-orange)

## About

DevLint is a native macOS Swift editor that checks source syntax before formatting valid code with [SwiftFormat](https://github.com/nicklockwood/SwiftFormat). It provides a clear side-by-side workspace for reviewing source and formatted output.

## Features

- **Syntax validation first** — parser errors are reported with line and column information before formatting starts.
- **Side-by-side editing** — view source and formatted output together.
- **SwiftFormat integration** — consistent indentation, line endings, and line width.
- **Native file workflow** — open Swift files, save formatted output, copy results, and clear the workspace.
- **Readable source** — syntax highlighting and synchronized line numbers.
- **Editor themes** — dark, light, and Solarized.
- **Useful failure states** — invalid source and formatting failures are reported instead of being presented as successful output.

## Screenshot

![DevLint Formatter](.github/images/formatter.png)

## Download

Get the latest release from [GitHub Releases](https://github.com/csprasad/DevLint/releases/latest).

Each release provides a DMG disk image and a ZIP archive containing `DevLint.app`. Current release packages are unsigned and not notarized; macOS may show a security warning. See the [release guide](docs/RELEASING.md).

## Requirements

- macOS 12.7 or later.
- Xcode 15 or later to build from source.

## Build from source

1. Clone this repository.
2. Open `DevLint/DevLint.xcodeproj` in Xcode.
3. Allow Xcode to resolve the Swift Package dependencies.
4. Select the `DevLint` scheme and run.

To run the test suite:

```sh
xcodebuild test \
  -project DevLint/DevLint.xcodeproj \
  -scheme DevLint \
  -destination 'platform=macOS' \
  CODE_SIGNING_ALLOWED=NO
```

## Validation and formatting

DevLint uses SwiftParser from [swift-syntax](https://github.com/swiftlang/swift-syntax) to parse source and collect syntax diagnostics before invoking SwiftFormat.

The app's processing order is:

1. Parse the source and collect syntax diagnostics.
2. Stop if syntax errors are found. The output is not treated as formatted.
3. Format valid source with the SwiftFormat library.

Syntax validation is not type checking or a complete build. It does not prove that symbols exist, types match, modules are available, or the project compiles.

The formatter uses four-space indentation, LF line endings, a 100-column target, and preserves existing argument, parameter, and return-type wrapping where possible. The matching command-line configuration is in [`.swiftformat`](DevLint/DevLint/.swiftformat).

## CI

Pull requests targeting `main` run checks in this order:

1. **Swift syntax check** — parse every Swift source file. A syntax failure stops the workflow.
2. **Formatting check** — verify repository Swift files match the SwiftFormat configuration. CI checks formatting; it does not rewrite files.
3. **Tests** — resolve packages and run the unit test suite.
4. **Release build** — compile the app in Release configuration.

The same workflow runs after changes are merged into `main`. Release packaging runs separately when a version tag is pushed. See the [CI and release guide](docs/RELEASING.md).

## Wiki and project guide

The repository's [Wiki and Guides](docs/README.md) covers the project structure, validation pipeline, contribution workflow, and release process.

## Contributing

Read [CONTRIBUTING.md](CONTRIBUTING.md) before opening a pull request.

## License

See [LICENSE](LICENSE).
