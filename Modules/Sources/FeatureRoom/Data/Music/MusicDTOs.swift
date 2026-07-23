import Foundation

/// Miroir Codable de `NormalizedTrackDto` côté backend NestJS.
struct NormalizedTrackDTO: Decodable, Sendable {
    let id: String
    let title: String
    let artist: String
    let albumCover: String
    let previewUrl: String
    let durationSec: Int
    let isrc: String?
    let provider: String
}
