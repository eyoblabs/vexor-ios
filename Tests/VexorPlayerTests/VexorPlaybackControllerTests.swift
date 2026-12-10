import XCTest
@testable import VexorPlayer

@MainActor
final class VexorPlaybackControllerTests: XCTestCase {
    private struct AuthorizationDenied: Error {}

    /// A refresh closure that fails must not fail silently: the error reaches the
    /// caller and is retained for owners that only poll `lastRefreshError`.
    func testRefreshFailureIsRethrownAndRecorded() async throws {
        let manifest = try XCTUnwrap(URL(string: "https://playback.vexor.test/v1/playback/asset_1/master.m3u8?token=abc"))
        let session = try VexorPlaybackSession(manifestURL: manifest)
        let controller = VexorPlaybackController(session: session) {
            throw AuthorizationDenied()
        }
        controller.stop()
        XCTAssertNil(controller.lastRefreshError)

        do {
            try await controller.refreshNow()
            XCTFail("Expected the refresh closure's error to be rethrown")
        } catch is AuthorizationDenied {
            // Expected.
        }

        XCTAssertNotNil(controller.lastRefreshError)
    }

    func testStopIsIdempotent() throws {
        let manifest = try XCTUnwrap(URL(string: "https://playback.vexor.test/v1/playback/asset_1/master.m3u8?token=abc"))
        let session = try VexorPlaybackSession(manifestURL: manifest)
        let controller = VexorPlaybackController(session: session) { session }

        controller.stop()
        controller.stop()
    }
}
