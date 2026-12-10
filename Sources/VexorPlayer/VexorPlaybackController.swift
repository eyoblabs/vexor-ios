import AVFoundation
import Foundation

/// Plays a VEXOR HLS session and refreshes its short-lived playback URL.
/// The host application must authorize viewers and fetch sessions on its server.
@MainActor
public final class VexorPlaybackController {
    public let player: AVPlayer

    /// The last failure raised by the background refresh loop, or `nil` once a
    /// refresh succeeds. Background failures are otherwise invisible, so an
    /// owner that does not pass `onRefreshError` can still observe this value.
    public private(set) var lastRefreshError: Error?

    private let refreshSession: @MainActor () async throws -> VexorPlaybackSession
    private let refreshPolicy: RefreshPolicy
    private let onRefreshError: (@MainActor (Error) -> Void)?
    private var refreshLoop: Task<Void, Never>?
    private var isRefreshing = false

    public init(
        session: VexorPlaybackSession,
        refreshInterval: TimeInterval = 240,
        refreshSession: @escaping @MainActor () async throws -> VexorPlaybackSession,
        onRefreshError: (@MainActor (Error) -> Void)? = nil
    ) {
        self.player = AVPlayer(url: session.manifestURL)
        self.refreshSession = refreshSession
        self.refreshPolicy = RefreshPolicy(interval: refreshInterval)
        self.onRefreshError = onRefreshError
        startRefreshLoop()
    }

    /// Replaces the HLS item with a newly authorized manifest and restores playback position.
    ///
    /// Returns without renewing anything when a refresh is already in flight, so a
    /// caller cannot treat a normal return as proof that the manifest was replaced.
    /// A thrown error is also recorded in ``lastRefreshError``.
    public func refreshNow() async throws {
        guard !isRefreshing else { return }
        isRefreshing = true
        defer { isRefreshing = false }

        do {
            let session = try await refreshSession()
            if let currentURL = (player.currentItem?.asset as? AVURLAsset)?.url,
               !session.identifiesSameMedia(as: currentURL) {
                throw PlaybackRefreshError.sessionChangedMedia
            }
            let position = player.currentTime()
            let seconds = position.isNumeric ? max(0, CMTimeGetSeconds(position)) : 0
            let wasPlaying = player.timeControlStatus == .playing

            player.replaceCurrentItem(with: AVPlayerItem(url: session.manifestURL))

            if seconds > 0 {
                let target = CMTime(seconds: seconds, preferredTimescale: 600)
                await withCheckedContinuation { continuation in
                    player.seek(to: target, toleranceBefore: .zero, toleranceAfter: .zero) { _ in
                        continuation.resume()
                    }
                }
            }
            if wasPlaying { player.play() }
            lastRefreshError = nil
        } catch {
            lastRefreshError = error
            throw error
        }
    }

    /// Stops token refresh scheduling. The owner remains responsible for the AVPlayer lifecycle.
    public func stop() {
        refreshLoop?.cancel()
        refreshLoop = nil
    }

    private func startRefreshLoop() {
        refreshLoop?.cancel()
        let interval = refreshPolicy.intervalNanoseconds
        let retryDelay = refreshPolicy.retryDelayNanoseconds
        refreshLoop = Task { [weak self] in
            var nextDelay = interval
            while !Task.isCancelled {
                do {
                    try await Task.sleep(nanoseconds: nextDelay)
                } catch {
                    return
                }
                guard !Task.isCancelled else { return }
                guard let self else { return }
                do {
                    try await self.refreshNow()
                    nextDelay = interval
                } catch {
                    self.onRefreshError?(error)
                    // Retry before the five-minute token lifetime elapses.
                    nextDelay = retryDelay
                }
            }
        }
    }
}

public enum PlaybackRefreshError: Error {
    case sessionChangedMedia
}
