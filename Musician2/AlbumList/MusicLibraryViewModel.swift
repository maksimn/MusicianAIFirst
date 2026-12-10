import Foundation
import Observation

struct MusicLibraryState {
    var albums: [Album] = []
    var favoriteTracks: [Track] = []
    var isLoading = false
    var error: Error?
}

/// Owns the album and favorite lists so a change to a track is visible on both screens.
@Observable
final class MusicLibraryViewModel {
    private(set) var state = MusicLibraryState()

    private let dataLoader: NetworkDataLoader
    private let cache: AlbumCacheService
    private let logger: Logger
    private let onAlbumsLoaded: ([Album]) -> Void

    init(dataLoader: NetworkDataLoader, cache: AlbumCacheService, logger: Logger,
         onAlbumsLoaded: @escaping ([Album]) -> Void) {
        self.dataLoader = dataLoader
        self.cache = cache
        self.logger = logger
        self.onAlbumsLoaded = onAlbumsLoaded
    }

    func loadAlbums() async {
        guard state.albums.isEmpty, !state.isLoading else { return }
        state.isLoading = true
        defer { state.isLoading = false }
        state.error = nil

        let loaded: [Album]
        do {
            let url = URL(string: "http://maksimn.github.io/albums.json")!
            let data = try await dataLoader.download(url)
            let feed = try JSONDecoder().decode([Album].self, from: data)
            try cache.saveAlbums(feed)
            loaded = (try? cache.loadAlbums()) ?? feed
        } catch {
            state.error = error
            loaded = (try? cache.loadAlbums()) ?? []
        }

        state.albums = loaded.sorted { $0.albumYear > $1.albumYear }
        loadFavorites()
        onAlbumsLoaded(state.albums)
    }

    func loadFavorites() {
        do {
            state.favoriteTracks = try cache.loadFavoriteTracks()
        } catch {
            logger.errorWithContext(error)
        }
    }

    func setFavorite(_ isFavorite: Bool, for track: Track) {
        var changed = track
        changed.isFavorite = isFavorite
        state.albums = state.albums.map { $0.replacing(changed) }
        state.favoriteTracks.removeAll { $0.id == changed.id }
        if isFavorite {
            state.favoriteTracks.insert(changed, at: 0)
        }

        do {
            try cache.saveTrack(changed)
        } catch {
            logger.errorWithContext(error)
        }
    }
}
