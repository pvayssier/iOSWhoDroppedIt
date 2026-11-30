import Foundation

@MainActor
public protocol Coordinator: AnyObject {
    associatedtype Route: Hashable

    func start()
}

public extension Coordinator {
    func start() {
    }
}
