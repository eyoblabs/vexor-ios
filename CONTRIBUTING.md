# Contributing

Thanks for helping improve the VEXOR iOS player.

## Before you start

- Open an issue for behavior changes or new public API so the design can be agreed first.
- Report vulnerabilities privately per [SECURITY.md](SECURITY.md), never in an issue.
- Never commit a playback URL, bearer token, API key, signing key, or `.env` file.

## Development

```bash
swift build
xcodebuild -scheme VexorPlayer -destination 'generic/platform=iOS' build
```

Run the tests on an iOS Simulator (the package targets iOS only):

```bash
xcodebuild test -scheme VexorPlayer -destination 'platform=iOS Simulator,name=iPhone 16'
```

CI runs the same build and asserts that at least 10 tests executed, so a green job cannot hide an empty suite.

## Pull requests

- Keep changes focused; unrelated refactors belong in a separate pull request.
- Add or update unit tests for URL validation, refresh policy, media identity, and error reporting.
- Update [CHANGELOG.md](CHANGELOG.md) under `Unreleased` for user-visible changes.
- Public API must stay source-compatible within `0.1.x`. Additive changes are preferred; explain any breaking change in the pull request.
- Do not weaken the HTTPS/localhost rule, token redaction, or the media-identity check.

## Releases

1. Update `CHANGELOG.md` and the version in the release notes.
2. Tag `main` with a bare semver tag, for example `0.1.1`.
3. Push the tag. Swift Package Manager resolves the tag directly; there is no package upload step.
4. Create a GitHub release from that tag with the changelog entry.

`0.1.x` remains a pre-release until device validation is complete. Do not advertise `1.0.0` before playback, token expiry, backgrounding, audio interruption, AirPlay, and accessibility have been validated on a physical device.
