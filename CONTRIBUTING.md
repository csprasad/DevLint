# Contributing to DevLint

Thanks for considering a contribution. DevLint is a native macOS Swift app; keep changes focused, readable, and consistent with the existing architecture.

## Before you start

- Check existing issues and pull requests to avoid duplicate work.
- For a substantial change, open an issue first to discuss the approach.
- Keep the app's current behaviour and scope intact unless the change explicitly proposes a product change.
- Do not add dependencies without explaining why they are needed.

## Development workflow

1. Fork the repository and clone your fork.
2. Create a branch from the latest `main`.
3. Make one focused change.
4. Add or update tests when behaviour changes.
5. Run the checks below.
6. Push your branch and open a pull request targeting `main`.
7. Describe the change, its motivation, and how you tested it. Include screenshots only for visual changes.

Suggested branch names:

- `feature/short-description`
- `fix/short-description`
- `docs/short-description`
- `chore/short-description`

## Local checks

Run these checks in order. Stop when a step fails and fix it before continuing.

### 1. Swift syntax

```sh
find DevLint -name '*.swift' -print0 | xargs -0 -n 1 swiftc -frontend -parse
```

### 2. SwiftFormat

Install SwiftFormat if needed, then check the repository's Swift files:

```sh
brew install swiftformat
swiftformat --lint --config DevLint/DevLint/.swiftformat DevLint
```

The lint command checks formatting without changing files. To apply formatting locally, run the command without `--lint` and review the resulting diff.

### 3. Tests

```sh
xcodebuild test \
  -project DevLint/DevLint.xcodeproj \
  -scheme DevLint \
  -destination 'platform=macOS' \
  CODE_SIGNING_ALLOWED=NO
```

### 4. Release build

```sh
xcodebuild build \
  -project DevLint/DevLint.xcodeproj \
  -scheme DevLint \
  -configuration Release \
  -destination 'platform=macOS' \
  CODE_SIGNING_ALLOWED=NO
```

## Pull request expectations

- Target `main`; there is no separate `dev` branch.
- Keep the pull request small and limited to one purpose.
- Explain user-visible changes and trade-offs.
- Include tests for bug fixes and new behaviour where practical.
- Update documentation when commands, supported behaviour, or workflows change.
- Make sure GitHub Actions checks pass.
- Do not merge while checks are queued, failing, or cancelled.

CI runs syntax validation first, then SwiftFormat lint, tests, and a Release build. A syntax failure prevents later checks from running.

## Commit messages

Use [Conventional Commits](https://www.conventionalcommits.org/):

- `feat:` new functionality
- `fix:` bug fix
- `docs:` documentation
- `test:` tests
- `refactor:` code restructuring
- `chore:` maintenance or tooling

Examples:

```text
fix: report parser errors with source locations
docs: clarify release installation steps
test: cover invalid Swift syntax
```

## Reporting issues

Include the macOS version, Xcode version when relevant, steps to reproduce, expected behaviour, actual behaviour, and relevant logs. Remove private information from logs before posting.

## Scope

DevLint is a Swift syntax validation and formatting app. Contributions should improve correctness, clarity, accessibility, reliability, or maintainability without adding unrelated features.
