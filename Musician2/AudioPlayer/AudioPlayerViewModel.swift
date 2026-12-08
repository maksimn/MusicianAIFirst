import Foundation
import Observation

@Observable
final class AudioPlayerViewModel: AudioPlayerDelegate {
    private(set) var state = AudioPlayerState()

    private var selector = TrackSelector()
    private var api: AudioPlayerAPI
    private let timer: TimerAPI
    private let dataLoader: NetworkDataLoader
    private var download: Task<Void, Never>?

    init(api: AudioPlayerAPI, timer: TimerAPI, dataLoader: NetworkDataLoader) {
        self.api = api
        self.timer = timer
        self.dataLoader = dataLoader
        self.api.delegate = self
    }

    func prepareInitialTrack(from albums: [Album]) {
        if let selection = selector.initialTrack(from: albums) {
            load(selection)
        }
    }

    func pick(_ track: Track, from queue: TrackQueue) {
        if let selection = selector.pick(track, from: queue) {
            load(selection)
        } else if state.condition == .paused || state.condition == .loaded {
            togglePlayback()
        }
    }

    func didFinishPlaying() {
        guard state.condition == .playing, let next = selector.nextTrack() else { return }
        load(next)
    }

    private func load(_ selection: TrackData) {
        download?.cancel()
        timer.stop()
        if state.condition == .playing {
            api.pause()
        }
        state.resetPlayback()
        state.track = selection.track
        guard let url = URL(string: selection.track.url) else {
            state.condition = .error(WithError(AudioPlayerError.invalidUrlFor(selection.track)))
            return
        }

        state.condition = .loading
        download = Task {
            do {
                let data = try await dataLoader.download(url)
                guard !Task.isCancelled else { return }
                state.data = data
                state.condition = .loaded
                if selection.autoPlay {
                    togglePlayback()
                }
            } catch {
                guard !Task.isCancelled else { return }
                state.condition = .error(WithError(error))
            }
        }
    }

    func togglePlayback() {
        switch state.condition {
        case .loaded, .paused:
            do {
                if state.condition == .loaded, let data = state.data {
                    try api.initialize(with: data)
                }
                api.play()
                state.condition = .playing
                timer.start { [weak self] in self?.updateProgress() }
            } catch {
                state.condition = .error(WithError(error))
            }
        case .playing:
            api.pause()
            timer.stop()
            state.condition = .paused
        default:
            break
        }
    }

    private func updateProgress() {
        guard state.condition == .playing, api.duration > 0 else { return }
        state.currentTime = api.currentTime
        state.progress = state.currentTime / api.duration
    }
}
