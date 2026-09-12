import Testing
import Foundation
@testable import FeatureRoom

@MainActor
@Suite("SearchViewModel", .serialized)
struct SearchViewModelTests {

    private func track(_ id: String) -> Track {
        Track(
            id: id, title: "Title \(id)", artist: "Artist",
            albumCoverURL: URL(string: "https://cdn/\(id).jpg"),
            previewURL: URL(string: "https://cdn/\(id).m4a")!,
            durationSec: 30, isrc: "ISRC\(id)", provider: .deezer
        )
    }

    private func makeVM(music: MockMusicSearchRepository, room: MockRoomRepository) -> SearchViewModel {
        TestContainer.registerMusic(music)
        TestContainer.registerRoom(room)
        return SearchViewModel(roomCode: "ABC123")
    }

    // MARK: - Debounced search

    @Test("Une requête ≥ 2 caractères déclenche la recherche (debounce)")
    func searchPopulatesResults() async {
        let music = MockMusicSearchRepository()
        music.stubbedResults = [track("1"), track("2")]
        let vm = makeVM(music: music, room: MockRoomRepository())

        vm.query = "daft"
        await waitUntil { !vm.results.isEmpty }

        #expect(vm.results.count == 2)
        #expect(music.lastQuery == "daft")
        #expect(vm.isLoading == false)
    }

    @Test("Une requête trop courte vide les résultats sans appel réseau")
    func shortQueryClears() async {
        let music = MockMusicSearchRepository()
        music.stubbedResults = [track("1")]
        let vm = makeVM(music: music, room: MockRoomRepository())

        vm.query = "daft"
        await waitUntil { !vm.results.isEmpty }
        #expect(vm.results.count == 1)

        vm.query = "d"   // < 2 → reset synchrone
        #expect(vm.results.isEmpty)
        #expect(vm.isLoading == false)
    }

    // MARK: - Selection

    @Test("toggleSelection sélectionne puis désélectionne")
    func toggleSelection() {
        let vm = makeVM(music: MockMusicSearchRepository(), room: MockRoomRepository())

        vm.toggleSelection("t1")
        #expect(vm.selectedTrackId == "t1")

        vm.toggleSelection("t1")
        #expect(vm.selectedTrackId == nil)
    }

    @Test("selectedTrack résout la track sélectionnée dans les résultats")
    func selectedTrackResolves() async {
        let music = MockMusicSearchRepository()
        music.stubbedResults = [track("1"), track("2")]
        let vm = makeVM(music: music, room: MockRoomRepository())

        vm.query = "daft"
        await waitUntil { !vm.results.isEmpty }

        vm.toggleSelection("2")
        #expect(vm.selectedTrack?.id == "2")
    }

    // MARK: - Submit

    @Test("confirmSelection ajoute la track sélectionnée et renvoie true")
    func confirmSelectionSuccess() async {
        let music = MockMusicSearchRepository()
        music.stubbedResults = [track("1")]
        let room = MockRoomRepository()
        let vm = makeVM(music: music, room: room)

        vm.query = "daft"
        await waitUntil { !vm.results.isEmpty }
        vm.toggleSelection("1")

        let ok = await vm.confirmSelection()

        #expect(ok == true)
        #expect(room.addedTracks.count == 1)
        #expect(room.addedTracks.first?.code == "ABC123")
        #expect(room.addedTracks.first?.payload.title == "Title 1")
        #expect(room.addedTracks.first?.payload.isrc == "ISRC1")
    }

    @Test("confirmSelection sans sélection renvoie false")
    func confirmSelectionNoSelection() async {
        let room = MockRoomRepository()
        let vm = makeVM(music: MockMusicSearchRepository(), room: room)

        let ok = await vm.confirmSelection()
        #expect(ok == false)
        #expect(room.addedTracks.isEmpty)
    }

    @Test("confirmSelection envoie l'id provider ET l'ISRC comme identité")
    func confirmSelectionSendsIdentity() async {
        let music = MockMusicSearchRepository()
        music.stubbedResults = [track("1")]
        let room = MockRoomRepository()
        let vm = makeVM(music: music, room: room)

        vm.query = "daft"
        await waitUntil { !vm.results.isEmpty }
        vm.toggleSelection("1")
        _ = await vm.confirmSelection()

        #expect(room.addedTracks.first?.payload.providerTrackId == "1")
        #expect(room.addedTracks.first?.payload.isrc == "ISRC1")
    }

    // MARK: - Tracks déjà prises

    @Test("Une track prise par un autre joueur est signalée et non sélectionnable")
    func takenTrackIsNotSelectable() async {
        let music = MockMusicSearchRepository()
        music.stubbedResults = [track("1"), track("2")]
        let room = MockRoomRepository()
        room.session.setTakenTrackKeys(["1"])   // id provider de track("1")
        let vm = makeVM(music: music, room: room)

        vm.query = "daft"
        await waitUntil { !vm.results.isEmpty }

        #expect(vm.isTaken(vm.results[0]) == true)
        #expect(vm.isTaken(vm.results[1]) == false)

        vm.toggleSelection("1")
        #expect(vm.selectedTrackId == nil)      // refusée

        vm.toggleSelection("2")
        #expect(vm.selectedTrackId == "2")      // libre → OK
    }

    @Test("Le match se fait aussi par ISRC (même œuvre, autre provider)")
    func takenMatchesByIsrc() async {
        let music = MockMusicSearchRepository()
        music.stubbedResults = [track("1")]
        let room = MockRoomRepository()
        room.session.setTakenTrackKeys(["isrc1"])   // casse différente volontaire
        let vm = makeVM(music: music, room: room)

        vm.query = "daft"
        await waitUntil { !vm.results.isEmpty }

        #expect(vm.isTaken(vm.results[0]) == true)
    }

    @Test("confirmSelection refuse une track prise entre-temps")
    func confirmSelectionRejectsRaced() async {
        let music = MockMusicSearchRepository()
        music.stubbedResults = [track("1")]
        let room = MockRoomRepository()
        let vm = makeVM(music: music, room: room)

        vm.query = "daft"
        await waitUntil { !vm.results.isEmpty }
        vm.toggleSelection("1")

        // Un autre joueur prend le titre juste avant la validation.
        room.session.setTakenTrackKeys(["1"])
        let ok = await vm.confirmSelection()

        #expect(ok == false)
        #expect(room.addedTracks.isEmpty)
        #expect(vm.selectedTrackId == nil)
        #expect(vm.errorMessage != nil)
    }
}
