/// Creates the view models shared by the app's windows and tabs.
struct AppBuilder {
    let books: BooksViewModel
    let library: MusicLibraryViewModel
    let player: AudioPlayerViewModel

    init() {
        let loader = URLSessionNetworkDataLoader()
        let logger = LoggerImpl(category: "AudioPlayer")
        let player = AudioPlayerViewModel(
            api: LoggingAudioPlayerAPI(decorated: AVAudioPlayerAPI(), logger: logger),
            timer: LoggingTimerAPI(decorated: TimerAPIImpl(), logger: logger),
            dataLoader: loader
        )
        self.player = player
        library = MusicLibraryViewModel(
            dataLoader: loader,
            cache: SwiftDataAlbumCacheService(),
            logger: LoggerImpl(category: "MusicLibrary"),
            onAlbumsLoaded: player.prepareInitialTrack
        )
        books = BooksViewModelImpl(repository: RemoteBooksRepository(
            dataLoader: loader,
            fileCache: BooksFileCache()
        ))
    }
}
