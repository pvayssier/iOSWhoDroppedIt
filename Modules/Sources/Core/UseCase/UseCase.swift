import Foundation

/// Contrat d'un Use Case — une opération métier atomique.
///
/// Pourquoi un protocole générique :
///   - Force la signature `(Input) async throws -> Output` partout
///   - Facilite le mocking en tests (TypeErased ou conformance directe)
///   - Lisibilité immédiate : on sait que c'est un UseCase, point.
///
/// Pour les UseCases sans input : utiliser `Void` ou créer une surcharge.
public protocol UseCase<Input, Output>: Sendable {
    associatedtype Input
    associatedtype Output

    func execute(_ input: Input) async throws -> Output
}

public extension UseCase where Input == Void {
    /// Sucre syntaxique : `useCase()` au lieu de `useCase.execute(())`.
    func callAsFunction() async throws -> Output {
        try await execute(())
    }
}

public extension UseCase {
    /// Sucre syntaxique : `useCase(input)` au lieu de `useCase.execute(input)`.
    func callAsFunction(_ input: Input) async throws -> Output {
        try await execute(input)
    }
}
