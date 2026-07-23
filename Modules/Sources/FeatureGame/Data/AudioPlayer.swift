import Foundation
import AVFoundation
import Core

/// Wrapper minimal autour d'AVPlayer pour la lecture d'extraits 30s.
///
/// `@Observable` → la View peut lire `currentTime` et `isPlaying` directement
/// et se re-rendre automatiquement.
@MainActor
@Observable
public final class AudioPlayer {
    public private(set) var isPlaying: Bool = false
    public private(set) var currentTime: TimeInterval = 0
    public private(set) var duration: TimeInterval = 30

    @ObservationIgnored private var player: AVPlayer?
    @ObservationIgnored private var timeObserver: Any?

    public init() {
        configureAudioSession()
    }

    public func play(url: URL) {
        stop()
        let item = AVPlayerItem(url: url)
        let player = AVPlayer(playerItem: item)
        self.player = player
        attachTimeObserver()
        player.play()
        isPlaying = true
    }

    public func pause() {
        player?.pause()
        isPlaying = false
    }

    public func resume() {
        player?.play()
        isPlaying = true
    }

    public func stop() {
        if let obs = timeObserver {
            player?.removeTimeObserver(obs)
            timeObserver = nil
        }
        player?.pause()
        player = nil
        isPlaying = false
        currentTime = 0
    }

    // MARK: - Private

    private func configureAudioSession() {
        // .playback : la track continue même si le device est en mode silencieux
        // (un party game musical n'a aucun intérêt à se taire en silent mode).
        do {
            try AVAudioSession.sharedInstance().setCategory(.playback, mode: .default, options: [])
            try AVAudioSession.sharedInstance().setActive(true)
        } catch {
            Log.game.error("AudioSession setup failed: \(error.localizedDescription)")
        }
    }

    private func attachTimeObserver() {
        let interval = CMTime(seconds: 0.2, preferredTimescale: 10)
        timeObserver = player?.addPeriodicTimeObserver(forInterval: interval, queue: .main) { [weak self] time in
            Task { @MainActor in
                self?.currentTime = time.seconds
            }
        }
    }

    deinit {
        if let obs = timeObserver { player?.removeTimeObserver(obs) }
    }
}
