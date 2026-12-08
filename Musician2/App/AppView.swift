//
//  ContentView.swift
//  Musician2
//
//  Created by Maksim Ivanov on 30.06.2026.
//

import SwiftUI

struct AppView: View {

    let models: AppBuilder

    var body: some View {
        VStack(spacing: 2) {
            ViewPager(selectedIndex: 1) {
                ViewPagerPage("КНИГИ") {
                    BooksView(viewModel: models.books)
                }

                ViewPagerPage("АЛЬБОМЫ") {
                    AlbumListView(viewModel: models.library) { album in
                        AlbumDetailsView(album: album, library: models.library, player: models.player)
                    }
                }

                ViewPagerPage("ИЗБРАННОЕ") {
                    FavoritesView(library: models.library, player: models.player)
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)

            AudioPlayerView(viewModel: models.player)
        }
    }
}
