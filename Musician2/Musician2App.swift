//
//  Musician2App.swift
//  Musician2
//
//  Created by Maksim Ivanov on 30.06.2026.
//

import SwiftUI

@main
struct Musician2App: App {

    private let models = AppBuilder()

    var body: some Scene {
        WindowGroup {
            AppView(models: models)
        }
    }
}
