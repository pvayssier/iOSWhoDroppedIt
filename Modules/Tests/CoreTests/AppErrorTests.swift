import Testing
@testable import Core

@Suite("AppError")
struct AppErrorTests {
    @Test("userMessage non vide pour tous les cas")
    func userMessageIsNonEmpty() {
        let cases: [AppError] = [
            .network,
            .server(statusCode: 500),
            .decoding,
            .notFound,
            .unauthorized,
            .unknown,
        ]
        for error in cases {
            #expect(!error.userMessage.isEmpty)
        }
    }

    @Test("server cases différents selon statusCode")
    func serverEquatability() {
        #expect(AppError.server(statusCode: 500) != AppError.server(statusCode: 502))
        #expect(AppError.server(statusCode: 500) == AppError.server(statusCode: 500))
    }
}
