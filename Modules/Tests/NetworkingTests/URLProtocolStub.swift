import Foundation

/// `URLProtocol` d'interception pour tester `URLSessionHTTPClient` sans réseau.
/// Enregistre la dernière requête émise et renvoie une réponse configurée.
///
/// Les suites qui l'utilisent tournent en `.serialized` : l'état statique
/// (stub / lastRequest) est partagé, donc pas d'exécution parallèle.
final class URLProtocolStub: URLProtocol {
    struct Stub {
        var data: Data = Data()
        var statusCode: Int = 200
        var error: Error?
    }

    static var stub = Stub()
    static var lastRequest: URLRequest?

    static func reset() {
        stub = Stub()
        lastRequest = nil
    }

    /// Fabrique une session isolée branchée sur ce protocole.
    static func makeSession() -> URLSession {
        let config = URLSessionConfiguration.ephemeral
        config.protocolClasses = [URLProtocolStub.self]
        return URLSession(configuration: config)
    }

    override class func canInit(with request: URLRequest) -> Bool { true }
    override class func canonicalRequest(for request: URLRequest) -> URLRequest { request }

    override func startLoading() {
        URLProtocolStub.lastRequest = request

        if let error = URLProtocolStub.stub.error {
            client?.urlProtocol(self, didFailWithError: error)
            return
        }

        let response = HTTPURLResponse(
            url: request.url!,
            statusCode: URLProtocolStub.stub.statusCode,
            httpVersion: "HTTP/1.1",
            headerFields: nil
        )!
        client?.urlProtocol(self, didReceive: response, cacheStoragePolicy: .notAllowed)
        client?.urlProtocol(self, didLoad: URLProtocolStub.stub.data)
        client?.urlProtocolDidFinishLoading(self)
    }

    override func stopLoading() {}
}
