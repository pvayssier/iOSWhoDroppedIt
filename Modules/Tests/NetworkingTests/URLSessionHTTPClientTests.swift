import Testing
import Foundation
import Core
@testable import Networking

/// Vérifie la construction de requête (URL, query, méthode, headers) et le
/// mapping des status codes vers `AppError` — les deux responsabilités "métier"
/// de `URLSessionHTTPClient`, aujourd'hui privées, exercées via `send`.
@Suite("URLSessionHTTPClient", .serialized)
struct URLSessionHTTPClientTests {

    private struct Payload: Decodable, Sendable, Equatable {
        let id: String
    }

    private func makeClient(baseURL: String = "https://api.test") -> URLSessionHTTPClient {
        URLSessionHTTPClient(baseURL: URL(string: baseURL)!, session: URLProtocolStub.makeSession())
    }

    init() { URLProtocolStub.reset() }

    // MARK: - Construction de requête

    @Test("Compose l'URL avec le path et les query items")
    func buildsURLWithPathAndQuery() async throws {
        URLProtocolStub.stub = .init(data: Data(#"{"id":"r1"}"#.utf8), statusCode: 200)
        let client = makeClient()

        _ = try await client.send(
            HTTPEndpoint(path: "rooms", queryItems: [URLQueryItem(name: "q", value: "daft punk")]),
            as: Payload.self
        )

        let request = try #require(URLProtocolStub.lastRequest)
        #expect(request.url?.path == "/rooms")
        #expect(request.url?.query == "q=daft%20punk")
        #expect(request.httpMethod == "GET")
    }

    @Test("Un body implique un Content-Type JSON par défaut + la bonne méthode")
    func setsJSONContentTypeForBody() async throws {
        URLProtocolStub.stub = .init(data: Data(), statusCode: 204)
        let client = makeClient()

        try await client.send(
            HTTPEndpoint(path: "rooms", method: .post, body: Data(#"{"a":1}"#.utf8))
        )

        let request = try #require(URLProtocolStub.lastRequest)
        #expect(request.httpMethod == "POST")
        #expect(request.value(forHTTPHeaderField: "Content-Type") == "application/json")
    }

    // MARK: - Décodage

    @Test("Décode une réponse typée")
    func decodesTypedResponse() async throws {
        URLProtocolStub.stub = .init(data: Data(#"{"id":"abc"}"#.utf8), statusCode: 200)
        let client = makeClient()

        let payload = try await client.send(HTTPEndpoint(path: "rooms/abc"), as: Payload.self)
        #expect(payload == Payload(id: "abc"))
    }

    @Test("Un JSON non conforme lève AppError.decoding")
    func decodingFailureMapsToDecoding() async {
        URLProtocolStub.stub = .init(data: Data("{}".utf8), statusCode: 200)
        let client = makeClient()

        await #expect(throws: AppError.decoding) {
            _ = try await client.send(HTTPEndpoint(path: "rooms"), as: Payload.self)
        }
    }

    // MARK: - Mapping des status codes

    @Test("Status → AppError", arguments: [
        (401, AppError.unauthorized),
        (403, AppError.unauthorized),
        (404, AppError.notFound),
        (400, AppError.server(statusCode: 400)),
        (500, AppError.server(statusCode: 500)),
        (503, AppError.server(statusCode: 503)),
    ])
    func statusCodeMapping(code: Int, expected: AppError) async {
        URLProtocolStub.stub = .init(data: Data(), statusCode: code)
        let client = makeClient()

        await #expect(throws: expected) {
            try await client.send(HTTPEndpoint(path: "rooms"))
        }
    }

    @Test("2xx ne lève pas")
    func successDoesNotThrow() async throws {
        URLProtocolStub.stub = .init(data: Data(), statusCode: 299)
        let client = makeClient()
        try await client.send(HTTPEndpoint(path: "rooms"))
    }

    @Test("Une panne transport lève AppError.network")
    func transportFailureMapsToNetwork() async {
        URLProtocolStub.stub = .init(error: URLError(.notConnectedToInternet))
        let client = makeClient()

        await #expect(throws: AppError.network) {
            try await client.send(HTTPEndpoint(path: "rooms"))
        }
    }

    /// Régression : une requête annulée (debounce de recherche, vue quittée)
    /// était mappée sur `.network`, ce qui affichait "Connexion impossible"
    /// à l'utilisateur alors que rien n'était cassé.
    @Test("Une annulation lève CancellationError, pas AppError.network")
    func cancellationIsNotANetworkFailure() async {
        URLProtocolStub.stub = .init(error: URLError(.cancelled))
        let client = makeClient()

        await #expect(throws: CancellationError.self) {
            try await client.send(HTTPEndpoint(path: "rooms"))
        }
    }
}
