import Foundation
import Core

/// Contrat d'un client HTTP — abstraction qui permet de mocker en tests
/// sans tirer URLSession.
public protocol HTTPClient: Sendable {
    func send<Response: Decodable & Sendable>(
        _ endpoint: HTTPEndpoint,
        as: Response.Type
    ) async throws -> Response

    /// Variante pour les endpoints qui ne retournent pas de contenu typé.
    func send(_ endpoint: HTTPEndpoint) async throws
}

/// Implémentation URLSession + async/await — aucune dépendance externe.
public final class URLSessionHTTPClient: HTTPClient {
    private let baseURL: URL
    private let session: URLSession
    private let decoder: JSONDecoder

    public init(baseURL: URL, session: URLSession = .shared) {
        self.baseURL = baseURL
        self.session = session

        let decoder = JSONDecoder()
        // Le backend expose camelCase (NestJS + class-validator) → pas de conversion.
        // Si un jour un endpoint expose snake_case, on créera un decoder dédié.
        self.decoder = decoder
    }

    public func send<Response: Decodable & Sendable>(
        _ endpoint: HTTPEndpoint,
        as type: Response.Type
    ) async throws -> Response {
        let (data, response) = try await perform(endpoint)
        try validate(response)
        do {
            return try decoder.decode(Response.self, from: data)
        } catch {
            Log.network.error("Decoding failed for \(endpoint.path): \(error.localizedDescription)")
            throw AppError.decoding
        }
    }

    public func send(_ endpoint: HTTPEndpoint) async throws {
        let (_, response) = try await perform(endpoint)
        try validate(response)
    }

    // MARK: - Private

    private func perform(_ endpoint: HTTPEndpoint) async throws -> (Data, URLResponse) {
        let request = try buildRequest(endpoint)
        do {
            return try await session.data(for: request)
        } catch is CancellationError {
            throw CancellationError()
        } catch let urlError as URLError where urlError.code == .cancelled {
            // Annulation volontaire (debounce, vue quittée) : ce n'est PAS une
            // panne réseau. La confondre avec `.network` faisait remonter
            // "Connexion impossible" à chaque frappe pendant une recherche.
            throw CancellationError()
        } catch {
            Log.network.error("Request failed for \(endpoint.path): \(error.localizedDescription)")
            throw AppError.network
        }
    }

    private func buildRequest(_ endpoint: HTTPEndpoint) throws -> URLRequest {
        var components = URLComponents(
            url: baseURL.appendingPathComponent(endpoint.path),
            resolvingAgainstBaseURL: false
        )
        if !endpoint.queryItems.isEmpty {
            components?.queryItems = endpoint.queryItems
        }
        guard let url = components?.url else { throw AppError.unknown }

        var request = URLRequest(url: url)
        request.httpMethod = endpoint.method.rawValue
        request.httpBody = endpoint.body
        for (key, value) in endpoint.headers {
            request.setValue(value, forHTTPHeaderField: key)
        }
        if endpoint.body != nil, request.value(forHTTPHeaderField: "Content-Type") == nil {
            request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        }
        return request
    }

    private func validate(_ response: URLResponse) throws {
        guard let http = response as? HTTPURLResponse else { throw AppError.unknown }
        switch http.statusCode {
        case 200...299: return
        case 401, 403: throw AppError.unauthorized
        case 404: throw AppError.notFound
        case 400...599: throw AppError.server(statusCode: http.statusCode)
        default: throw AppError.unknown
        }
    }
}
