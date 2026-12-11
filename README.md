# VEXOR Player for iOS

[![CI](https://github.com/eyoblabs/vexor-ios/actions/workflows/ci.yml/badge.svg)](https://github.com/eyoblabs/vexor-ios/actions/workflows/ci.yml)
[![Latest release](https://img.shields.io/github/v/release/eyoblabs/vexor-ios?sort=semver)](https://github.com/eyoblabs/vexor-ios/releases)
[![Platform](https://img.shields.io/badge/platform-iOS%2015%2B-blue)](https://github.com/eyoblabs/vexor-ios)
[![License: MIT](https://img.shields.io/badge/license-MIT-green)](LICENSE)

Native HLS playback using Apple's AVFoundation. The package accepts a short-lived `manifest_url` from your application server and refreshes it before VEXOR playback authorization expires.

- **Server-authorized.** The package never holds a VEXOR API key; your backend calls `POST /v1/tokens`.
- **Proactive refresh.** Renews the manifest four minutes into a five-minute token, clamped to 30-240 seconds.
- **Seamless swap.** Restores the playhead and play/pause state, and rejects a renewed URL that identifies different media.
- **Observable failures.** Refresh errors are rethrown and retained in `lastRefreshError`; URLs and tokens are never logged by the package.

## Status

`0.1.x` is a public pre-release. The build and the unit suite run on CI for every change, but playback has not yet been validated on physical devices. Pin an exact version if you need stability; `1.0.0` follows device validation of playback, token expiry, backgrounding, audio interruption, AirPlay, and accessibility.

## Requirements

- iOS 15 or later
- Xcode 15 or later
- Your application server must authorize the viewer and request playback sessions from VEXOR. Never put a VEXOR API key in an iOS app.

## Add the package

In Xcode, choose **File -> Add Package Dependencies...** and enter the package URL:

```
https://github.com/eyoblabs/vexor-ios
```

Or add it to your `Package.swift`:

```swift
dependencies: [
    .package(url: "https://github.com/eyoblabs/vexor-ios", from: "0.1.0"),
]
```

Releases are semver git tags; see [CHANGELOG.md](CHANGELOG.md). Swift Package Manager resolves the tag directly, so no registry account or access token is required.

## Create a playback session on your server

Your server calls `POST /v1/tokens` with its VEXOR API key and the authorized `asset_id`, `viewer_id`, and stable `session_id`. Return only the response's `manifest_url` to the app. The app must not call this endpoint with a VEXOR API key.

## Play and refresh

```swift
import AVKit
import VexorPlayer

let firstSession = try JSONDecoder().decode(VexorPlaybackSession.self, from: serverResponseData)
let controller = VexorPlaybackController(session: firstSession) {
    let renewedData = try await myAppBackend.refreshPlaybackSession(for: lessonID)
    return try JSONDecoder().decode(VexorPlaybackSession.self, from: renewedData)
}

let viewController = AVPlayerViewController()
viewController.player = controller.player
controller.player.play()
```

Keep `controller` alive for the playback session. Call `controller.stop()` when playback ends or the owning screen is permanently dismissed. The AVPlayer owner should pause and release playback according to the app's lifecycle. Mobile operating systems can suspend timers while the app is backgrounded; call `try await controller.refreshNow()` before resuming playback after a long background period.

The default refresh interval is four minutes, ahead of VEXOR's five-minute token lifetime. The interval is clamped to 30-240 seconds. Refresh verifies that the new URL identifies the same media resource, restores the prior playhead and play/pause state, and may briefly buffer while the new playlist is loaded. The callback should return an authorized session for the same asset and viewer, and should surface authentication failures to the app rather than retrying indefinitely. Avoid logging playback URLs or raw refresh errors because URLs contain bearer tokens.

Pass `onRefreshError:` to react to background refresh failures. They are also retained in `controller.lastRefreshError`, which is cleared by the next successful refresh, so an app without a callback can still detect that authorization stopped being renewed.

## Development

```bash
swift test
xcodebuild -scheme VexorPlayer -destination 'generic/platform=iOS' build
```

Unit tests cover manifest URL validation, media-identity comparison, refresh clamping, and refresh failure reporting. They do not exercise real playback; that requires a device or simulator run against live VEXOR tokens. See [CONTRIBUTING.md](CONTRIBUTING.md) before opening a pull request.

## Security and protection limits

VEXOR's current playback encryption is HLS AES-128. AVFoundation handles the playlist and key requests; this package does not expose decryption keys to app code and does not make authenticated API calls itself. AES-128 HLS is not Widevine/FairPlay DRM and cannot prevent screen recording.

Do not paste manifest URLs, playback tokens, or API keys into issues. See [SECURITY.md](SECURITY.md) for private reporting.

## License

MIT - see [LICENSE](LICENSE).
