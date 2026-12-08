@testable import Musician2
import Foundation
import Testing

@MainActor
struct AudioPlayerViewModelTests {
    @Test(.timeLimit(.minutes(1)))
    func playbackResumesAndAdvancesThroughFavorites() async {
        let api = AudioPlayerAPIMock()
        let timer = TimerAPIMock()
        let model = AudioPlayerViewModel(api: api, timer: timer, dataLoader: NetworkDataLoaderMock {
            Data($0.lastPathComponent.utf8)
        })
        let first = Track(trackId: 1, name: "First", url: "https://example.com/1", duration: "1:01",
                          isFavorite: true, updatedAt: 0)
        let second = Track(trackId: 2, name: "Second", url: "https://example.com/2", duration: "2:02",
                           isFavorite: true, updatedAt: 0)
        let (plays, continuation) = AsyncStream<Void>.makeStream()
        var iterator = plays.makeAsyncIterator()
        api.onPlay = { continuation.yield(()) }

        model.pick(first, from: .favorites([first, second]))
        _ = await iterator.next()
        #expect(model.state.condition == .playing)
        api.currentTime = 25
        timer.fire()
        #expect(model.state.progressValue == 0.25)

        model.togglePlayback()
        #expect(model.state.condition == .paused)
        model.togglePlayback()
        _ = await iterator.next()
        #expect(api.initializeCallCount == 1)

        api.simulateFinishPlaying()
        _ = await iterator.next()
        #expect(model.state.track == second)
        #expect(api.lastInitializedData == Data("2".utf8))
        continuation.finish()
    }
}
