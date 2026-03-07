import Foundation
import SocketIO
import Core

/// Contrat d'un client temps-réel — pensé pour Socket.IO mais l'API ne fuit
/// pas les types de la lib. La couche Repository des features ne connaît que
/// ce protocole, jamais SocketIO directement → on peut switcher de transport
/// (URLSessionWebSocketTask + protocole maison) sans toucher au domain.
public protocol SocketClient: Sendable {
    /// Connecte au namespace fourni (ex. "/rooms").
    func connect(namespace: String) async

    func disconnect()

    /// Émet un événement avec un payload Encodable.
    func emit<Payload: Encodable & Sendable>(_ event: String, payload: Payload) async throws

    /// S'abonne à un événement et décode le payload.
    /// Le handler tourne sur le MainActor — safe pour mettre à jour des @Observable.
    func on<Payload: Decodable & Sendable>(
        _ event: String,
        as type: Payload.Type,
        handler: @escaping @MainActor (Payload) -> Void
    )
}

/// Implémentation Socket.IO.
///
/// Le nom évite la collision avec `SocketIO.SocketIOClient` (type de la lib
/// retourné par `manager.socket(forNamespace:)`).
public final class LiveSocketClient: SocketClient, @unchecked Sendable {
    private let manager: SocketManager
    private var socket: SocketIO.SocketIOClient?
    private let encoder: JSONEncoder
    private let decoder: JSONDecoder

    public init(baseURL: URL, log: Bool = false) {
        // log: true active le verbose Socket.IO (utile en dev, à éteindre en prod).
        self.manager = SocketManager(
            socketURL: baseURL,
            config: [.log(log), .compress, .reconnects(true)]
        )
        self.encoder = JSONEncoder()
        self.decoder = JSONDecoder()
    }

    public func connect(namespace: String) async {
        let raw = manager.socket(forNamespace: namespace)
        socket = raw
        await withCheckedContinuation { (continuation: CheckedContinuation<Void, Never>) in
            raw.once(clientEvent: .connect) { _, _ in
                Log.socket.info("Connected to namespace \(namespace)")
                continuation.resume()
            }
            raw.connect()
        }
    }

    public func disconnect() {
        socket?.disconnect()
        socket = nil
    }

    public func emit<Payload: Encodable & Sendable>(_ event: String, payload: Payload) async throws {
        guard let socket else { throw AppError.unknown }
        let data = try encoder.encode(payload)
        // Socket.IO accepte un dictionnaire JSON-compatible : on re-parse en [String: Any].
        // C'est le pont obligatoire entre Swift Codable et le format de la lib.
        guard let dict = try JSONSerialization.jsonObject(with: data) as? [String: Any] else {
            throw AppError.decoding
        }
        socket.emit(event, dict)
    }

    public func on<Payload: Decodable & Sendable>(
        _ event: String,
        as type: Payload.Type,
        handler: @escaping @MainActor (Payload) -> Void
    ) {
        socket?.on(event) { [decoder] data, _ in
            guard let first = data.first else { return }
            do {
                let json = try JSONSerialization.data(withJSONObject: first)
                let payload = try decoder.decode(Payload.self, from: json)
                Task { @MainActor in handler(payload) }
            } catch {
                Log.socket.error("Failed to decode payload for \(event): \(error.localizedDescription)")
            }
        }
    }
}
