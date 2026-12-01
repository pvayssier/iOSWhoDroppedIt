import Foundation
import Factory
import Core

@MainActor
@Observable
public final class SearchViewModel {
    public var query: String = "" {
        didSet { if oldValue != query { scheduleSearch() } }
    }

    public private(set) var results: [Track] = []
    public private(set) var isLoading: Bool = false

    public private(set) var errorMessage: String?

    public private(set) var searchErrorMessage: String?

    public private(set) var isSubmittingTrack: Bool = false

    public var selectedTrackId: String?

    public let roomCode: String

    @ObservationIgnored @Injected(\.musicSearchRepository) private var musicRepo
    @ObservationIgnored @Injected(\.roomRepository) private var roomRepo

    @ObservationIgnored private var searchTask: Task<Void, Never>?

    public var session: RoomSession { roomRepo.session }

    public init(roomCode: String) {
        self.roomCode = roomCode
    }

    // MARK: - Search

    private static let debounce: Duration = .milliseconds(300)

    private func scheduleSearch() {
        searchTask?.cancel()
        let trimmedQuery = query.trimmingCharacters(in: .whitespaces)
        guard trimmedQuery.count >= 2 else {
            results = []
            isLoading = false
            searchErrorMessage = nil
            return
        }
        isLoading = true
        searchErrorMessage = nil
        searchTask = Task { [weak self] in
            try? await Task.sleep(for: Self.debounce)
            guard let self, !Task.isCancelled else { return }
            await self.performSearch(query: trimmedQuery)
        }
    }

    private func performSearch(query: String) async {
        do {
            let tracks = try await musicRepo.search(query: query, provider: nil, limit: 20)
            guard !Task.isCancelled else { return }
            self.results = tracks
            self.isLoading = false
        } catch is CancellationError {
            return
        } catch {
            guard !Task.isCancelled else { return }
            Log.music.error("Search failed: \(error.localizedDescription)")
            self.searchErrorMessage = (error as? AppError)?.userMessage ?? "Recherche impossible."
            self.results = []
            self.isLoading = false
        }
    }

    // MARK: - Selection

    public var selectedTrack: Track? {
        results.first { $0.id == selectedTrackId }
    }

    public func isTaken(_ track: Track) -> Bool {
        session.isTrackTaken(track)
    }

    public func toggleSelection(_ trackId: String) {
        if let track = results.first(where: { $0.id == trackId }), isTaken(track) { return }
        selectedTrackId = (selectedTrackId == trackId) ? nil : trackId
    }

    // MARK: - Submit

    public func confirmSelection() async -> Bool {
        guard let track = selectedTrack, !isSubmittingTrack else { return false }

        guard !isTaken(track) else {
            errorMessage = "Cette musique vient d'être choisie par un autre joueur."
            selectedTrackId = nil
            return false
        }

        isSubmittingTrack = true
        defer { isSubmittingTrack = false }

        let payload = TrackIngestionPayload(
            providerTrackId: track.id,
            isrc: track.isrc,
            title: track.title,
            artist: track.artist,
            albumCoverURL: track.albumCoverURL,
            previewURL: track.previewURL,
            durationSec: track.durationSec,
            provider: track.provider
        )
        do {
            try await roomRepo.addTrack(payload, code: roomCode)
            return true
        } catch {
            errorMessage = (error as? AppError)?.userMessage ?? "Impossible d'ajouter ce son."
            return false
        }
    }

    public func clearError() { errorMessage = nil }
}
