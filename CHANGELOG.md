# Changelog

## Unreleased

## 0.1.0

- Initial public release of the VEXOR iOS playback package.
- AVFoundation HLS playback with proactive token refresh ahead of the five-minute expiry.
- Server-backed async refresh closure; the package never holds a VEXOR API key.
- Refresh preserves the playhead and play intent across manifest replacement, and refuses a renewed URL that identifies different media.
- Refresh interval clamped to 30–240 seconds, with a 30-second retry after a failed refresh.
- Refresh failures are rethrown to direct callers and retained in `lastRefreshError` instead of being dropped when no error callback is supplied.
- Manifest URLs must be HTTPS, with HTTP permitted only for `localhost` / `127.0.0.1`; embedded URL credentials are rejected.
- Added unit tests and a macOS CI job that builds for iOS and runs `swift test`.
