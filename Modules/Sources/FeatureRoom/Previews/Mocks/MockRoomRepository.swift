import Foundation
import Core
import FeatureRoom

@MainActor
public final class MockRoomRepository: RoomRepository {

    public enum InitialState: Sendable {
        case connecting
        case ready(room: Room)
        case failed(message: String)
        /// Phase préparation : myTracks + maxTracksPerPlayer + ready map optionnelle.
        case preparing(
            room: Room,
            myTracks: [Track],
            maxTracksPerPlayer: Int
        )
        /// Round de vote en cours.
        case voting(room: Room, track: PlayingTrackInfo, isLocalDropper: Bool, voteCount: Int, expectedVotes: Int)
        case revealing(room: Room, reveal: RoundReveal)
        case ended(room: Room, finalScores: [PlayerScore])
    }

    public let session: RoomSession

    public init(initialState: InitialState = .connecting) {
        self.session = RoomSession()
        applyInitial(initialState)
    }

    public func connect() async { /* noop */ }
    public func disconnect() { session.reset() }

    public func createRoom(nickname: String) async throws {
        session.setLocalNickname(nickname)
        try? await Task.sleep(for: .milliseconds(200))
        session.setRoom(RoomMocks.sampleRoom(players: [
            Player(socketId: "host-self", nickname: nickname)
        ]))
    }

    public func joinRoom(code: String, nickname: String) async throws {
        session.setLocalNickname(nickname)
        try? await Task.sleep(for: .milliseconds(200))
        var players = RoomMocks.samplePlayers
        players.append(Player(socketId: "joiner-self", nickname: nickname))
        session.setRoom(RoomMocks.sampleRoom(code: code, players: players))
    }

    public func leaveRoom() async throws { session.reset() }

    // MARK: - Preparation

    public func setMaxTracks(code: String, max: Int) async throws {
        session.setMaxTracksPerPlayer(max)
    }

    public func startPreparation(code: String) async throws {
        session.setGameState(.preparing)
    }

    public func addTrack(_ track: TrackIngestionPayload, code: String) async throws {
        session.incrementTrackCount()
        // Simule le room:myTracks : ajoute une entrée factice à myTracks
        var newList = session.myTracks
        let trackId = track.providerTrackId ?? track.isrc ?? UUID().uuidString
        // Simule aussi le snapshot serveur : la track devient indisponible
        // pour tout le monde dans la recherche.
        session.setTakenTrackKeys(
            Array(session.takenTrackKeys) + [trackId, track.isrc].compactMap { $0 }
        )
        if let preview = track.previewURL {
            newList.append(Track(
                id: trackId,
                title: track.title,
                artist: track.artist,
                albumCoverURL: track.albumCoverURL,
                previewURL: preview,
                durationSec: track.durationSec ?? 0,
                isrc: track.isrc,
                provider: track.provider
            ))
        }
        session.setMyTracks(newList)
    }

    public func removeTrack(code: String, trackId: String) async throws {
        session.decrementTrackCount()
        session.setMyTracks(session.myTracks.filter { $0.id != trackId })
    }

    public func setReady(code: String, isReady: Bool) async throws {
        guard let nick = session.localNickname,
              let me = session.room?.players.first(where: { $0.nickname == nick }) else { return }
        session.setPlayerReady(socketId: me.socketId, isReady: isReady)
    }

    // MARK: - Game

    public func startGame(code: String) async throws {
        session.setGameState(.voting)
    }

    public func vote(code: String, forSocketId: String) async throws {
        session.setLocalVote(forSocketId)
        session.setVoteProgress(count: session.voteCount + 1, expected: session.expectedVoteCount)
    }

    public func nextRound(code: String) async throws {
        session.setCurrentReveal(nil)
        session.setGameState(.voting)
    }

    public func requestReplay(oldCode: String) async throws {
        // No-op mock : à raffiner si on veut prévisualiser le replay.
    }

    // MARK: - Private

    private func applyInitial(_ state: InitialState) {
        switch state {
        case .connecting:
            session.setRoom(nil)
        case .ready(let room):
            session.setRoom(room)
            session.setGameState(.lobby)
            session.setMaxTracksPerPlayer(room.maxTracksPerPlayer)
        case .failed(let message):
            session.setLastError(message)
        case .preparing(let room, let myTracks, let maxTracks):
            session.setRoom(room)
            session.setMyTracks(myTracks)
            session.setMaxTracksPerPlayer(maxTracks)
            session.setGameState(.preparing)
            session.setTrackCount(room.players.reduce(0) { acc, _ in acc + myTracks.count })
        case .voting(let room, let track, let isLocalDropper, let voteCount, let expectedVotes):
            session.setRoom(room)
            session.setCurrentTrack(track)
            session.setIsLocalDropper(isLocalDropper)
            session.setVoteProgress(count: voteCount, expected: expectedVotes)
            session.setGameState(.voting)
        case .revealing(let room, let reveal):
            session.setRoom(room)
            session.setCurrentReveal(reveal)
            session.setGameState(.revealing)
        case .ended(let room, let scores):
            session.setRoom(room)
            session.setFinalScores(scores)
            session.setGameState(.ended)
        }
    }
}
