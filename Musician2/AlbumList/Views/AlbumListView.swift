//
//  AlbumListView.swift
//  Musician2
//
//  Created by Maksim Ivanov on 05.07.2026.
//

import SwiftUI

struct AlbumListView<Details: View>: View {

    let viewModel: MusicLibraryViewModel

    @ViewBuilder let details: (Album) -> Details

    @State private var path: [Album] = []

    var body: some View {
        NavigationStack(path: $path) {
            Group {
                if viewModel.state.isLoading {
                    ProgressView("Loading albums…")
                } else if let error = viewModel.state.error, viewModel.state.albums.isEmpty {
                    ContentUnavailableView(
                        "Failed to load albums",
                        systemImage: "exclamationmark.triangle",
                        description: Text(error.localizedDescription)
                    )
                } else if viewModel.state.albums.isEmpty {
                    ContentUnavailableView(
                        "No albums",
                        systemImage: "music.note.list",
                        description: Text("Pull to refresh or try again later.")
                    )
                } else {
                    listContent
                }
            }
            .toolbar(.hidden, for: .navigationBar)
            .navigationDestination(for: Album.self) { album in
                details(album)
            }
        }
        .task {
            await viewModel.loadAlbums()
        }
    }

    @ViewBuilder
    private var listContent: some View {
        List(viewModel.state.albums) { album in
            Button {
                path.append(album)
            } label: {
                AlbumRowView(album: album)
            }
            .buttonStyle(.plain)
            .listRowInsets(EdgeInsets())
            .listRowSeparator(.hidden)
        }
        .listStyle(.plain)
    }
}
