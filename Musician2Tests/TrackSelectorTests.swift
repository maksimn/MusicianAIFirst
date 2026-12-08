@testable import Musician2
import Foundation
import Testing

@MainActor
struct TrackSelectorTests {

    private let tracks = [
        Track(trackId: 1, name: "First", url: "https://example.com/1.mp3", duration: "1:01",
              isFavorite: false, updatedAt: 0),
        Track(trackId: 2, name: "Second", url: "https://example.com/2.mp3", duration: "2:02",
              isFavorite: false, updatedAt: 0)
    ]

    // MARK: - The initial track

    @Test func theInitialTrackIsTheFirstTrackOfTheNewestAlbum() throws {
        var state = TrackSelector()

        let selection = state.initialTrack(from: [makeAlbum(), makeAlbum(id: 2)])

        #expect(state.selectedTrack == tracks[0])
        #expect(state.queue == .album(makeAlbum(id: 2)))

        let trackData = try #require(selection)

        #expect(trackData == TrackData(track: tracks[0], autoPlay: false))
    }

    @Test func anEmptyAlbumListSelectsNothing() {
        var state = TrackSelector()

        let selection = state.initialTrack(from: [])

        #expect(state.selectedTrack == nil)
        #expect(selection == nil)
    }

    @Test func anAlbumWithoutTracksSelectsNothing() {
        var state = TrackSelector()

        let selection = state.initialTrack(from: [makeAlbum(tracks: [])])

        #expect(state.selectedTrack == nil)
        #expect(selection == nil)
    }

    // MARK: - The next track

    @Test func theNextTrackFollowsTheSelectedOneAndPlaysAutomatically() throws {
        var state = makeSelectedState(track: tracks[0])

        let selection = state.nextTrack()

        #expect(state.selectedTrack == tracks[1])

        let trackData = try #require(selection)

        #expect(trackData == TrackData(track: tracks[1], autoPlay: true))
    }

    @Test func theTrackAfterTheLastOneIsTheFirstTrackOfTheAlbum() {
        var state = makeSelectedState(track: tracks[1])

        _ = state.nextTrack()

        #expect(state.selectedTrack == tracks[0])
    }

    @Test func theFinishedPlaybackWithoutASelectedTrackIsIgnored() {
        var state = TrackSelector()

        let selection = state.nextTrack()

        #expect(selection == nil)
    }

    @Test func aSelectedTrackThatIsNotFoundInItsAlbumIsIgnored() {
        var state = TrackSelector(
            queue: .album(makeAlbum(tracks: [tracks[0]])),
            selectedTrack: tracks[1]
        )

        let selection = state.nextTrack()

        #expect(selection == nil)
    }

    // MARK: - The track picked by the user

    @Test func theTrackPickedByTheUserIsSelectedAndPlaysAutomatically() throws {
        var state = makeSelectedState(track: tracks[0])

        let selection = state.pick(tracks[1], from: .album(makeAlbum()))

        #expect(state.selectedTrack == tracks[1])

        let trackData = try #require(selection)

        #expect(trackData == TrackData(track: tracks[1], autoPlay: true))
    }

    @Test func theSameTrackOfAnotherAlbumIsSelectedAgain() {
        var state = makeSelectedState(track: tracks[0])

        let selection = state.pick(tracks[0], from: .album(makeAlbum(id: 2)))

        #expect(state.queue == .album(makeAlbum(id: 2)))
        #expect(selection != nil)
    }

    // MARK: - Helpers

    private func makeSelectedState(track: Track) -> TrackSelector {
        TrackSelector(queue: .album(makeAlbum()), selectedTrack: track)
    }

    private func makeAlbum(id: Int = 1, tracks: [Track]? = nil) -> Album {
        Album(
            albumId: id,
            albumName: "Album \(id)",
            albumYear: 2000 + id,
            albumCover: "",
            albumMedianColor: "#2E4272",
            tracks: tracks ?? self.tracks
        )
    }
}
