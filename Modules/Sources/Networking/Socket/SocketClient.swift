import Foundation
import SocketIO
import Core

public protocol SocketClient: Sendable {
    func connect(namespace: String) async

    func disconnect()

    func emit<Payload: Encodable & Sendable>(_ event: String, payload: Payload) async throws

    func on<Payload: Decodable & Sendable>(
        _ event: String,
        as type: Payload.Type,
        handler: @escaping @MainActor (Payload) -> Void
    )
}

public final class LiveSocketClient: SocketClient, @unchecked Sendable {
    private let manager: SocketManager
    private var socket: SocketIO.SocketIOClient?
    private let encoder: JSONEncoder
    private let decoder: JSONDecoder

    public init(baseURL: URL, log: Bool = false) {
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
