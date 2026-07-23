import Factory

public extension Container {
    var audioPlayer: Factory<AudioPlayer> {
        self { @MainActor in AudioPlayer() }.singleton
    }
}
