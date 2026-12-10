import XCTest
@testable import VexorPlayer

final class RefreshPolicyTests: XCTestCase {
    func testDefaultsToFourMinutesAheadOfTheFiveMinuteToken() {
        XCTAssertEqual(RefreshPolicy().interval, 240)
        XCTAssertEqual(RefreshPolicy().intervalNanoseconds, 240_000_000_000)
    }

    func testClampsShortIntervalsToThirtySeconds() {
        XCTAssertEqual(RefreshPolicy(interval: 5).interval, 30)
        XCTAssertEqual(RefreshPolicy(interval: 0).interval, 30)
        XCTAssertEqual(RefreshPolicy(interval: -120).interval, 30)
    }

    func testClampsLongIntervalsToFourMinutes() {
        XCTAssertEqual(RefreshPolicy(interval: 900).interval, 240)
        XCTAssertEqual(RefreshPolicy(interval: .greatestFiniteMagnitude).interval, 240)
    }

    func testFallsBackToDefaultForNonFiniteIntervals() {
        XCTAssertEqual(RefreshPolicy(interval: .nan).interval, 240)
        XCTAssertEqual(RefreshPolicy(interval: .infinity).interval, 240)
    }

    func testRetriesBeforeTheTokenExpires() {
        XCTAssertEqual(RefreshPolicy().retryDelayNanoseconds, 30_000_000_000)
    }
}
