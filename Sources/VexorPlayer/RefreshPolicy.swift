import Foundation

/// Timing rules for keeping a short-lived playback token alive.
///
/// VEXOR playback tokens expire after five minutes. The four-minute default
/// refresh leaves a full minute of headroom, and caller-supplied intervals are
/// clamped to `minimumInterval...maximumInterval` so a mistaken value cannot
/// outlive the token or hammer the application server with renewals.
struct RefreshPolicy: Equatable {
    static let defaultInterval: TimeInterval = 240
    static let minimumInterval: TimeInterval = 30
    static let maximumInterval: TimeInterval = 240

    /// Delay applied after a failed refresh, before the token lifetime elapses.
    static let retryDelay: TimeInterval = 30

    let interval: TimeInterval

    init(interval: TimeInterval = RefreshPolicy.defaultInterval) {
        guard interval.isFinite else {
            self.interval = RefreshPolicy.defaultInterval
            return
        }
        self.interval = min(
            RefreshPolicy.maximumInterval,
            max(RefreshPolicy.minimumInterval, interval)
        )
    }

    var intervalNanoseconds: UInt64 {
        UInt64(interval * 1_000_000_000)
    }

    var retryDelayNanoseconds: UInt64 {
        UInt64(RefreshPolicy.retryDelay * 1_000_000_000)
    }
}
