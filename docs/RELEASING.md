# CI and Releases

## Pull request and main-branch checks

The `macos.yml` workflow runs for pull requests targeting `main`, pushes to `main`, and manual dispatches.

The workflow is sequential:

1. **Syntax validation** — `swiftc -frontend -parse` parses every Swift file under `DevLint`. If parsing fails, the job stops.
2. **Formatting validation** — SwiftFormat runs in lint mode with `DevLint/DevLint/.swiftformat`. This checks the repository's source without rewriting it.
3. **Tests** — Xcode resolves package dependencies and runs the `DevLint` test scheme.
4. **Release build** — Xcode builds the app using the Release configuration.

Feature-branch pushes do not trigger this workflow. Opening or updating a pull request does. A merge into `main` triggers a fresh run.

## Creating a release

Create and push a version tag in the form `vMAJOR.MINOR.PATCH`, for example `v1.0.0`:

```sh
git tag v1.0.0
git push origin v1.0.0
```

The release workflow runs syntax validation, formatting validation, and tests before creating a Release archive. It then produces:

- `DevLint-1.0.0.dmg` — a compressed disk image containing `DevLint.app`.
- `DevLint-1.0.0.zip` — a ZIP archive preserving the app bundle structure.
- `SHA256SUMS.txt` — checksums for the release packages.

The version in the archive is taken from the tag. The workflow creates a GitHub Release and attaches the packages and checksums.

## Signing and notarization

The current release workflow builds without Developer ID signing and notarization. The DMG and ZIP are therefore unsigned distribution packages. macOS may display a security warning when the app is first opened.

Do not describe a release as signed or notarized unless the workflow includes the required Apple Developer credentials and notarization steps, and the resulting artefacts have been verified.

## Release checklist

- [ ] Confirm the version tag follows semantic versioning.
- [ ] Confirm syntax validation, formatting validation, and tests pass.
- [ ] Confirm the Release archive succeeds.
- [ ] Confirm both DMG and ZIP are attached to the GitHub Release.
- [ ] Download and inspect both artefacts.
- [ ] Test installation and launch on a supported macOS version.
- [ ] Publish release notes describing changes and known limitations.
