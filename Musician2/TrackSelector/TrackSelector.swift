/// The list the playing track has been picked from, which the track to play next is taken from: the
/// playback goes on through the very list the user has picked in, be it an album or the favorites.
///
/// The list is a copy taken at the moment of the pick, so the marks the user changes afterwards
/// neither reorder nor cut short the playback already running through it.
enum TrackQueue: Equatable {

    /// The tracks of an album, in the order the album lists them.
    case album(Album)

    /// The favorite tracks, as the favorites screen listed them: they belong to no single album
    /// the next track could be taken from, so the list itself is the queue.
    case favorites([Track])

    var tracks: [Track] {
        switch self {
        case .album(let album):
            return album.tracks

        case .favorites(let tracks):
            return tracks
        }
    }
}

/// Tracks the playback queue as it was when the user made a selection.
struct TrackSelector {
    private(set) var queue: TrackQueue?
    private(set) var selectedTrack: Track?

    mutating func initialTrack(from albums: [Album]) -> TrackData? {
        guard selectedTrack == nil,
              let album = albums.max(by: { $0.albumYear < $1.albumYear }),
              let track = album.tracks.first else { return nil }

        return select(track, from: .album(album), autoPlay: false)
    }

    mutating func nextTrack() -> TrackData? {
        guard let queue, let selectedTrack else { return nil }
        let tracks = queue.tracks
        guard let index = tracks.firstIndex(where: { $0.id == selectedTrack.id }) else { return nil }
        return select(tracks[(index + 1) % tracks.count], from: queue, autoPlay: true)
    }

    mutating func pick(_ track: Track, from queue: TrackQueue) -> TrackData? {
        guard self.queue != queue || selectedTrack != track else { return nil }
        return select(track, from: queue, autoPlay: true)
    }

    private mutating func select(_ track: Track, from queue: TrackQueue, autoPlay: Bool) -> TrackData {
        self.queue = queue
        selectedTrack = track
        return TrackData(track: track, autoPlay: autoPlay)
    }
}
