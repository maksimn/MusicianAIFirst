//
//  AlbumDetailsView.swift
//  Musician2
//
//  Created by Maksim Ivanov on 23.08.2026.
//

import SwiftUI

struct AlbumDetailsView: View {

    let album: Album
    let library: MusicLibraryViewModel
    let player: AudioPlayerViewModel

    @Environment(\.dismiss) private var dismiss

    var body: some View {
        content(of: library.state.albums.first { $0.id == album.id } ?? album)
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .background(album.color)
            .navigationBarBackButtonHidden(true)
            .toolbar(.hidden, for: .navigationBar)
    }

    @ViewBuilder
    private func content(of album: Album) -> some View {
        VStack(spacing: 0) {
            AlbumRowView(album: album) {
                dismiss()
            }

            AlbumTracklistView(album: album, library: library, player: player)
        }
    }
}
