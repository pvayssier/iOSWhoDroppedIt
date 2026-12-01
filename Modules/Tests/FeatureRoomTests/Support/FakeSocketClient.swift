import Foundation
import Networking

final class FakeSocketClient: SocketClient, @unchecked Sendable {
    private(set) var connectedNamespaces: [String] = []
    private(set) var disconnectCount = 0
    private(set) var emitted: [(event: String, json: [String: Any])] = []
    private var handlers: [String: @MainActor (Data) -> Void] = [:]

    func connect(namespace: String) async {
        connectedNamespaces.append(namespace)
    }

    func disconnect() {
        disconnectCount += 1
    }

    func emit<Payload: Encodable & Sendable>(_ event: String, payload: Payload) async throws {
        let data = try JSONEncoder().encode(payload)
        let json = try JSONSerialization.jsonObject(with: data) as? [String: Any] ?? [:]
        emitted.append((event, json))
    }

    func on<Payload: Decodable & Sendable>(
        _ event: String,
        as type: Payload.Type,
        handler: @escaping @MainActor (Payload) -> Void
    ) {
        handlers[event] = { data in
            guard let payload = try? JSONDecoder().decode(Payload.self, from: data) else { return }
            handler(payload)
        }
    }

    @MainActor
    func deliver(_ event: String, _ json: String) {
        handlers[event]?(Data(json.utf8))
    }

    var emittedEvents: [String] { emitted.map(\.event) }
}
