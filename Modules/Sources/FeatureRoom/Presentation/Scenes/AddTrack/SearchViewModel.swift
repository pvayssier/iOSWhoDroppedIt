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

    /// Erreur d'une action explicite de l'utilisateur (valider un son) —
    /// affichée en alerte, car il attend un retour sur son geste.
    public private(set) var errorMessage: String?

    /// Erreur de recherche — affichée **en ligne**, jamais en alerte : la
    /// recherche se déclenche toute seule en tapant, une pop-up par frappe
    /// ratée serait ingérable.
    public private(set) var searchErrorMessage: String?

    public private(set) var isSubmittingTrack: Bool = false

    public var selectedTrackId: String?

    public let roomCode: String

    @ObservationIgnored @Injected(\.musicSearchRepository) private var musicRepo
    @ObservationIgnored @Injected(\.roomRepository) private var roomRepo

    @ObservationIgnored private var searchTask: Task<Void, Never>?

    /// État partagé de la room (re-rendu auto via Observation) — porte
    /// notamment les tracks déjà prises par les autres joueurs.
    public var session: RoomSession { roomRepo.session }

    public init(roomCode: String) {
        self.roomCode = roomCode
    }

    // MARK: - Search

    /// Délai d'inactivité avant de lancer la requête. Assez long pour qu'une
    /// frappe normale ne parte pas en requête, assez court pour ne pas donner
    /// l'impression que l'écran est figé.
    private static let debounce: Duration = .milliseconds(300)

    private func scheduleSearch() {
        searchTask?.cancel()
        let q = query.trimmingCharacters(in: .whitespaces)
        guard q.count >= 2 else {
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
            await self.performSearch(query: q)
        }
    }

    private func performSearch(query: String) async {
        do {
            let tracks = try await musicRepo.search(query: query, provider: nil, limit: 20)
            guard !Task.isCancelled else { return }
            self.results = tracks
            self.isLoading = false
        } catch is CancellationError {
            // L'utilisateur a retapé : une recherche plus récente est déjà en
            // route et gère `isLoading`. Rien à signaler.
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

    /// Vrai si cette musique est déjà prise par un joueur de la room (n'importe
    /// lequel, moi compris). La source de vérité reste le serveur : ceci ne
    /// sert qu'à griser la ligne et éviter un aller-retour perdu.
    public func isTaken(_ track: Track) -> Bool {
        session.isTrackTaken(track)
    }

    public func toggleSelection(_ trackId: String) {
        // Une track déjà prise n'est pas sélectionnable — la ligne est grisée
        // et désactivée côté UI, ceci est le garde-fou logique.
        if let track = results.first(where: { $0.id == trackId }), isTaken(track) { return }
        selectedTrackId = (selectedTrackId == trackId) ? nil : trackId
    }

    // MARK: - Submit

    public func confirmSelection() async -> Bool {
        guard let track = selectedTrack, !isSubmittingTrack else { return false }

        // Course possible : un autre joueur a pu prendre ce titre entre la
        // sélection et la validation. Le serveur refuserait de toute façon ;
        // on évite l'aller-retour et on explique tout de suite.
        guard !isTaken(track) else {
            errorMessage = "Cette musique vient d'être choisie par un autre joueur."
            selectedTrackId = nil
            return false
        }

        isSubmittingTrack = true
        defer { isSubmittingTrack = false }

        let payload = TrackIngestionPayload(
            // L'id provider est notre identité fiable : le /search Deezer ne
            // renvoie pas d'ISRC, envoyer "" faisait rejeter tout l'ajout.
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
