import Foundation

/// Description déclarative d'un endpoint HTTP.
///
/// Pourquoi cette abstraction plutôt que construire des URLRequest à la main
/// dans chaque repository :
///   - Les query params, headers et bodies sont validés UNE fois (DRY).
///   - Les Repositories restent expressifs : `client.send(.searchTracks(q: ...))`.
///   - Mocking trivial en tests : il suffit de comparer des endpoints.
public struct HTTPEndpoint: Sendable {
    public let path: String
    public let method: HTTPMethod
    public let queryItems: [URLQueryItem]
    public let body: Data?
    public let headers: [String: String]

    public init(
        path: String,
        method: HTTPMethod = .get,
        queryItems: [URLQueryItem] = [],
        body: Data? = nil,
        headers: [String: String] = [:]
    ) {
        self.path = path
        self.method = method
        self.queryItems = queryItems
        self.body = body
        self.headers = headers
    }
}
