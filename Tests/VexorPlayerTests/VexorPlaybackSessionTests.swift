import XCTest
@testable import VexorPlayer

final class VexorPlaybackSessionTests: XCTestCase {
    private func url(_ value: String) throws -> URL {
        try XCTUnwrap(URL(string: value))
    }

    func testAcceptsHTTPSManifestWithoutCredentials() throws {
        let manifest = try url("https://playback.vexor.test/v1/playback/asset_1/master.m3u8?token=abc")
        let session = try VexorPlaybackSession(manifestURL: manifest)
        XCTAssertEqual(session.manifestURL, manifest)
        XCTAssertNil(session.manifestURL.user)
        XCTAssertNil(session.manifestURL.password)
    }

    func testAllowsPlainHTTPForLocalDevelopmentOnly() throws {
        for host in ["localhost", "127.0.0.1"] {
            let manifest = try url("http://\(host):8080/v1/playback/asset_1/master.m3u8?token=abc")
            XCTAssertNoThrow(try VexorPlaybackSession(manifestURL: manifest), "\(host) must be allowed for local development")
        }
    }

    func testRejectsPlainHTTPOnPublicHosts() throws {
        for value in [
            "http://playback.vexor.test/v1/playback/asset_1/master.m3u8",
            "http://192.168.1.20:8080/v1/playback/asset_1/master.m3u8",
        ] {
            let manifest = try url(value)
            XCTAssertThrowsError(try VexorPlaybackSession(manifestURL: manifest), value)
        }
    }

    func testRejectsNonHTTPSchemes() throws {
        for value in [
            "ftp://playback.vexor.test/master.m3u8",
            "file:///tmp/master.m3u8",
        ] {
            let manifest = try url(value)
            XCTAssertThrowsError(try VexorPlaybackSession(manifestURL: manifest), value)
        }
    }

    func testRejectsEmbeddedCredentials() throws {
        let manifest = try url("https://viewer:secret@playback.vexor.test/v1/playback/asset_1/master.m3u8")
        XCTAssertThrowsError(try VexorPlaybackSession(manifestURL: manifest))
    }

    func testDecodesServerResponse() throws {
        let payload = Data(#"{"manifest_url":"https://playback.vexor.test/v1/playback/asset_1/master.m3u8?token=abc"}"#.utf8)
        let session = try JSONDecoder().decode(VexorPlaybackSession.self, from: payload)
        XCTAssertEqual(session.manifestURL.host, "playback.vexor.test")
    }

    func testDecodingFailsForInsecureManifest() {
        let payload = Data(#"{"manifest_url":"http://playback.vexor.test/master.m3u8"}"#.utf8)
        XCTAssertThrowsError(try JSONDecoder().decode(VexorPlaybackSession.self, from: payload))
    }

    func testTreatsRotatedTokenAsTheSameMedia() throws {
        let original = try VexorPlaybackSession(
            manifestURL: try url("https://playback.vexor.test/v1/playback/asset_1/master.m3u8?token=first")
        )
        let renewed = try url("https://playback.vexor.test/v1/playback/asset_1/master.m3u8?token=second")
        XCTAssertTrue(original.identifiesSameMedia(as: renewed))
    }

    func testKeepsTracksOfDifferentAssetsApart() throws {
        let original = try VexorPlaybackSession(
            manifestURL: try url("https://playback.vexor.test/v1/playback/asset_1/master.m3u8?token=abc")
        )
        for value in [
            "https://playback.vexor.test/v1/playback/asset_2/master.m3u8?token=abc",
            "https://other.vexor.test/v1/playback/asset_1/master.m3u8?token=abc",
            "http://playback.vexor.test:80/v1/playback/asset_1/master.m3u8?token=abc",
        ] {
            let candidate = try url(value)
            XCTAssertFalse(original.identifiesSameMedia(as: candidate), value)
        }
    }
}
