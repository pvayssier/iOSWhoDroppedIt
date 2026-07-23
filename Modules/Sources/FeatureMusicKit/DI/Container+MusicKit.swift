import Factory

public extension Container {
    var appleMusicSearchService: Factory<AppleMusicSearchService> {
        self { MusicKitSearchService() }.singleton
    }
}
