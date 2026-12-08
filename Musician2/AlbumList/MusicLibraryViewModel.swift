import Foundation
import Observation

/// Owns the album and favorite lists so a change to a track is visible on both screens.
@Observable
final class MusicLibraryViewModel {
    private(set) var albums: [Album] = []
    private(set) var favoriteTracks: [Track] = []
    private(set) var isLoading = false
    private(set) var error: Error?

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
        guard albums.isEmpty, !isLoading else { return }
        isLoading = true
        defer { isLoading = false }
        error = nil

        let loaded: [Album]
        do {
            let url = URL(string: "http://maksimn.github.io/albums.json")!
            let data = try await dataLoader.download(url)
            let feed = try JSONDecoder().decode([Album].self, from: data)
            try cache.saveAlbums(feed)
            loaded = (try? cache.loadAlbums()) ?? feed
        } catch {
            self.error = error
            loaded = (try? cache.loadAlbums()) ?? []
        }

        albums = loaded.sorted { $0.albumYear > $1.albumYear }
        loadFavorites()
        onAlbumsLoaded(albums)
    }

    func loadFavorites() {
        do {
            favoriteTracks = try cache.loadFavoriteTracks()
        } catch {
            logger.errorWithContext(error)
        }
    }

    func setFavorite(_ isFavorite: Bool, for track: Track) {
        var changed = track
        changed.isFavorite = isFavorite
        albums = albums.map { $0.replacing(changed) }
        favoriteTracks.removeAll { $0.id == changed.id }
        if isFavorite {
            favoriteTracks.insert(changed, at: 0)
        }

        do {
            try cache.saveTrack(changed)
        } catch {
            logger.errorWithContext(error)
        }
    }
}
