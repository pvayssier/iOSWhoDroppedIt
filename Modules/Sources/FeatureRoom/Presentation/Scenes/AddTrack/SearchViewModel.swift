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
    public private(set) var isSubmittingTrack: Bool = false

    public var selectedTrackId: String?

    public let roomCode: String

    @ObservationIgnored @Injected(\.musicSearchRepository) private var musicRepo
    @ObservationIgnored @Injected(\.roomRepository) private var roomRepo

    @ObservationIgnored private var searchTask: Task<Void, Never>?

    public init(roomCode: String) {
        self.roomCode = roomCode
    }

    // MARK: - Search

    private func scheduleSearch() {
        searchTask?.cancel()
        let q = query.trimmingCharacters(in: .whitespaces)
        guard q.count >= 2 else {
            results = []
            isLoading = false
            return
        }
        isLoading = true
        searchTask = Task { [weak self] in
            try? await Task.sleep(for: .milliseconds(300))
            guard let self, !Task.isCancelled else { return }
            await self.performSearch(query: q)
        }
    }

    private func performSearch(query: String) async {
        do {
            let tracks = try await musicRepo.search(query: query, provider: nil, limit: 20)
            guard !Task.isCancelled else { return }
            self.results = tracks
            self.isLoading = false
        } catch {
            Log.music.error("Search failed: \(error.localizedDescription)")
            self.errorMessage = (error as? AppError)?.userMessage ?? "Recherche impossible."
            self.isLoading = false
        }
    }

    // MARK: - Selection

    public var selectedTrack: Track? {
        results.first { $0.id == selectedTrackId }
    }

    public func toggleSelection(_ trackId: String) {
        selectedTrackId = (selectedTrackId == trackId) ? nil : trackId
    }

    // MARK: - Submit

    public func confirmSelection() async -> Bool {
        guard let track = selectedTrack, !isSubmittingTrack else { return false }
        isSubmittingTrack = true
        defer { isSubmittingTrack = false }

        let payload = TrackIngestionPayload(
            isrc: track.isrc ?? "",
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
