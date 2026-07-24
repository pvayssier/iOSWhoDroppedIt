import Testing
import Foundation
@testable import Networking

@Suite("HTTPEndpoint / HTTPMethod")
struct HTTPEndpointTests {

    @Test("Valeurs par défaut minimales")
    func defaults() {
        let endpoint = HTTPEndpoint(path: "rooms")
        #expect(endpoint.path == "rooms")
        #expect(endpoint.method == .get)
        #expect(endpoint.queryItems.isEmpty)
        #expect(endpoint.body == nil)
        #expect(endpoint.headers.isEmpty)
    }

    @Test("Les champs fournis sont conservés tels quels")
    func customValues() {
        let body = Data("{}".utf8)
        let endpoint = HTTPEndpoint(
            path: "rooms",
            method: .post,
            queryItems: [URLQueryItem(name: "q", value: "daft")],
            body: body,
            headers: ["X-Test": "1"]
        )
        #expect(endpoint.method == .post)
        #expect(endpoint.queryItems == [URLQueryItem(name: "q", value: "daft")])
        #expect(endpoint.body == body)
        #expect(endpoint.headers["X-Test"] == "1")
    }

    @Test("rawValue des méthodes HTTP")
    func methodRawValues() {
        #expect(HTTPMethod.get.rawValue == "GET")
        #expect(HTTPMethod.post.rawValue == "POST")
        #expect(HTTPMethod.put.rawValue == "PUT")
        #expect(HTTPMethod.delete.rawValue == "DELETE")
        #expect(HTTPMethod.patch.rawValue == "PATCH")
    }
}
