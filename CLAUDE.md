# Musician2

Musician2 is a SwiftUI iOS music player with album, favorite track, and book lists.

## Build and test

Open `Musician2.xcodeproj` in Xcode. The app uses Apple SDK frameworks and Swift Testing.

```bash
xcodebuild -project Musician2.xcodeproj -scheme Musician2 -destination 'platform=iOS Simulator,name=iPhone 17' build
xcodebuild -project Musician2.xcodeproj -scheme Musician2 -destination 'platform=iOS Simulator,name=iPhone 17' test
```

## Architecture

`Musician2App` owns the dependencies assembled by `AppBuilder`. SwiftUI views observe their view models using Swift Observation and call methods to perform user actions. Navigation paths belong to the views.

- `MusicLibraryViewModel` loads the album feed through `NetworkDataLoader`, merges it into the SwiftData album cache, and falls back to cached albums on failure. Album details and favorites share this model so a change to a favorite flag appears on both screens.
- `AudioPlayerViewModel` owns playback, track downloads, and progress updates. It uses `TrackSelector` to queue the first track of the newest album and advance through the selected album or favorites list. The audio and timer APIs are injected.
- `BooksViewModelImpl` loads books through `BooksRepository`. The remote repository uses a file cache for the books feed.
