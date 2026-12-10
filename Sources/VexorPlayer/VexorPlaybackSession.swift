import Foundation

/// The playback URL returned by the developer's authorized application server.
/// Keep the bearer token inside this URL private to the playback layer.
public struct VexorPlaybackSession: Decodable, Sendable {
    public let manifestURL: URL

    private enum CodingKeys: String, CodingKey {
        case manifestURL = "manifest_url"
    }

    public init(manifestURL: URL) throws {
        guard Self.isSecurePlaybackURL(manifestURL), manifestURL.user == nil, manifestURL.password == nil, manifestURL.host != nil else {
            throw DecodingError.dataCorrupted(.init(codingPath: [], debugDescription: "VEXOR playback requires HTTPS; HTTP is allowed only for localhost development"))
        }
        self.manifestURL = manifestURL
    }

    public init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        try self.init(manifestURL: container.decode(URL.self, forKey: .manifestURL))
    }

    private static func isSecurePlaybackURL(_ url: URL) -> Bool {
        if url.scheme?.lowercased() == "https" { return true }
        guard url.scheme?.lowercased() == "http" else { return false }
        return ["localhost", "127.0.0.1"].contains(url.host?.lowercased() ?? "")
    }

    func identifiesSameMedia(as other: URL) -> Bool {
        manifestURL.scheme?.lowercased() == other.scheme?.lowercased()
            && manifestURL.host?.lowercased() == other.host?.lowercased()
            && manifestURL.port == other.port
            && manifestURL.path == other.path
    }
}
