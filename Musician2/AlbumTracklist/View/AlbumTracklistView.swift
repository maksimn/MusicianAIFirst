//
//  AlbumTracklistView.swift
//  Musician2
//
//  Created by Maksim Ivanov on 01.09.2026.
//

import SwiftUI

struct AlbumTracklistView: View {
    let album: Album
    let library: MusicLibraryViewModel
    let player: AudioPlayerViewModel

    var body: some View {
        TracklistView(
            tracks: album.tracks,
            currentTrack: player.state.track,
            textColor: album.textColor
        ) { track in
            player.pick(track, from: .album(album))
        } onToggleIsFavorite: { track in
            library.setFavorite(!track.isFavorite, for: track)
        }
    }
}
