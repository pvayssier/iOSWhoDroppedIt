import Foundation
import Factory
import Core
import FeatureRoom

@MainActor
@Observable
public final class GameViewModel {
    public let roomCode: String
    public let isHost: Bool

    public private(set) var remainingSec: Int = 30

    @ObservationIgnored @Injected(\.audioPlayer) private var audio
    @ObservationIgnored @Injected(\.roomRepository) private var repository
    @ObservationIgnored private var ticker: Task<Void, Never>?
    @ObservationIgnored private var lastPlayedTrackId: String?

    public init(roomCode: String, isHost: Bool) {
        self.roomCode = roomCode
        self.isHost = isHost
    }

    // MARK: - Read session

    public var session: RoomSession { repository.session }
    public var track: PlayingTrackInfo? { session.currentTrack }
    public var isDropper: Bool { session.isLocalDropper }
    public var votedPlayerId: String? { session.localVote }
    public var voteCount: Int { session.voteCount }
    public var expectedVotes: Int { session.expectedVoteCount }

    // The dropper stays in the list on purpose: hiding them would reveal who dropped the track.
    public var votableTargets: [Player] {
        guard let players = session.room?.players, let me = session.localNickname else {
            return session.room?.players ?? []
        }
        return players.filter { $0.nickname != me }
    }

    // MARK: - Lifecycle

    public func onAppear() {
        startTrackIfNeeded()
        startTimer()
    }

    public func onDisappear() {
        audio.stop()
        ticker?.cancel()
    }

    public func leaveRoom() async {
        audio.stop()
        ticker?.cancel()
        try? await repository.leaveRoom()
    }

    public func onTrackChanged() {
        startTrackIfNeeded()
        remainingSec = 30
        startTimer()
    }

    public var isPlaying: Bool {
        isHost ? audio.isPlaying : (remainingSec > 0 && remainingSec < 30)
    }

    public var elapsedSec: Int {
        isHost ? Int(audio.currentTime) : max(0, 30 - remainingSec)
    }

    public func togglePlay() {
        guard isHost else { return }
        if audio.isPlaying {
            audio.pause()
        } else {
            audio.resume()
        }
    }

    // MARK: - Vote

    public func vote(for socketId: String) {
        guard !isDropper else { return }
        guard session.localVote != socketId else { return }
        Task {
            do {
                try await repository.vote(code: roomCode, forSocketId: socketId)
            } catch {
            }
        }
    }

    // MARK: - Private

    private func startTrackIfNeeded() {
        guard isHost else { return }
        guard let track = session.currentTrack, track.trackId != lastPlayedTrackId else {
            return
        }
        lastPlayedTrackId = track.trackId
        audio.play(url: track.previewURL)
    }

    private func startTimer() {
        ticker?.cancel()
        ticker = Task { [weak self] in
            while !Task.isCancelled, let self, self.remainingSec > 0 {
                try? await Task.sleep(for: .seconds(1))
                guard !Task.isCancelled else { return }
                self.remainingSec -= 1
            }
        }
    }
}
