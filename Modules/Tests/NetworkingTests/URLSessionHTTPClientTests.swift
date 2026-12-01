import Testing
import Foundation
import Core
@testable import Networking

@Suite("URLSessionHTTPClient", .serialized)
struct URLSessionHTTPClientTests {

    private struct Payload: Decodable, Sendable, Equatable {
        let id: String
    }

    private func makeClient(baseURL: String = "https://api.test") -> URLSessionHTTPClient {
        URLSessionHTTPClient(baseURL: URL(string: baseURL)!, session: URLProtocolStub.makeSession())
    }

    init() { URLProtocolStub.reset() }

    // MARK: - Request building

    @Test("Builds the URL from the path and query items")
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

    @Test("A body sets a JSON Content-Type and the right method")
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

    // MARK: - Decoding

    @Test("Decodes a typed response")
    func decodesTypedResponse() async throws {
        URLProtocolStub.stub = .init(data: Data(#"{"id":"abc"}"#.utf8), statusCode: 200)
        let client = makeClient()

        let payload = try await client.send(HTTPEndpoint(path: "rooms/abc"), as: Payload.self)
        #expect(payload == Payload(id: "abc"))
    }

    @Test("Malformed JSON throws AppError.decoding")
    func decodingFailureMapsToDecoding() async {
        URLProtocolStub.stub = .init(data: Data("{}".utf8), statusCode: 200)
        let client = makeClient()

        await #expect(throws: AppError.decoding) {
            _ = try await client.send(HTTPEndpoint(path: "rooms"), as: Payload.self)
        }
    }

    // MARK: - Status code mapping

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

    @Test("2xx does not throw")
    func successDoesNotThrow() async throws {
        URLProtocolStub.stub = .init(data: Data(), statusCode: 299)
        let client = makeClient()
        try await client.send(HTTPEndpoint(path: "rooms"))
    }

    @Test("A transport failure throws AppError.network")
    func transportFailureMapsToNetwork() async {
        URLProtocolStub.stub = .init(error: URLError(.notConnectedToInternet))
        let client = makeClient()

        await #expect(throws: AppError.network) {
            try await client.send(HTTPEndpoint(path: "rooms"))
        }
    }

    @Test("A cancellation throws CancellationError, not AppError.network")
    func cancellationIsNotANetworkFailure() async {
        URLProtocolStub.stub = .init(error: URLError(.cancelled))
        let client = makeClient()

        await #expect(throws: CancellationError.self) {
            try await client.send(HTTPEndpoint(path: "rooms"))
        }
    }
}
