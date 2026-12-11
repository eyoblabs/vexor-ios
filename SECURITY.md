# Security policy

## Supported versions

| Version | Supported |
| --- | --- |
| `0.1.x` | Yes |
| `< 0.1` | No |

`0.1.x` is a pre-1.0 release. Security fixes are shipped as a new patch version on the latest `0.1.x` line.

## Reporting a vulnerability

Do not open a public issue for a vulnerability. Use GitHub's private reporting flow:

1. Open <https://github.com/eyoblabs/vexor-ios/security/advisories/new>.
2. Describe the impact, the affected version, and the smallest reproduction you can share.
3. Include the device/OS or simulator version, but never include a real playback URL, bearer token, or VEXOR API key.

We acknowledge reports within three business days and aim to publish a fix or mitigation within 30 days. We will credit reporters in the advisory unless you ask to stay anonymous.

## Scope

This package is a playback client. The following are in scope:

- Leaking a manifest URL, playback token, or refresh payload through APIs, logs, errors, or `description` output.
- Accepting an insecure manifest URL (non-HTTPS outside localhost) or a URL with embedded credentials.
- Continuing playback after authorization refresh has failed, or accepting a refreshed URL for different media.
- Crashes or memory-safety issues in the refresh and player-replacement path.

Out of scope:

- Weaknesses in HLS AES-128 itself, screen recording, or content capture on a compromised device.
- Vulnerabilities in AVFoundation, iOS, or the viewer's own application code.
- Missing controls that require Widevine or FairPlay DRM.

## Handling secrets

Playback URLs contain short-lived bearer tokens. Do not attach them to issues, pull requests, CI logs, or crash reports. Redact query strings when sharing diagnostics.
