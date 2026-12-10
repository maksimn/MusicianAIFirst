@testable import Musician2
import Foundation
import SwiftData
import Testing

@MainActor
struct MusicLibraryViewModelTests {
    @Test func cachedFavoritesStayInSyncWithAlbumDetailsWhenOffline() async throws {
        let cache = SwiftDataAlbumCacheService(configuration: ModelConfiguration(isStoredInMemoryOnly: true))
        let track = Track(trackId: 1, name: "First", url: "first.mp3", duration: "1:01",
                          isFavorite: true, updatedAt: 1)
        let album = Album(albumId: 1, albumName: "Album", albumYear: 2001, albumCover: "",
                          albumMedianColor: "#000000", tracks: [track])
        try cache.saveAlbums([album])
        try cache.saveTrack(track)
        var initialAlbums: [Album] = []
        let model = MusicLibraryViewModel(
            dataLoader: NetworkDataLoaderMock { _ in throw URLError(.notConnectedToInternet) },
            cache: cache,
            logger: LoggerImpl(category: "Tests"),
            onAlbumsLoaded: { initialAlbums = $0 }
        )

        await model.loadAlbums()
        #expect(initialAlbums == [album])
        #expect(model.state.favoriteTracks == [track])
        model.setFavorite(false, for: track)
        #expect(model.state.favoriteTracks.isEmpty)
        #expect(model.state.albums.first?.tracks.first?.isFavorite == false)
        #expect(try cache.loadFavoriteTracks().isEmpty)
    }
}
