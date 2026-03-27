//
//  NotesAppApp.swift
//  NotesApp
//
//  Created by farhanmzr on 27/03/26.
//
import SwiftUI
import Combine

@main
struct NotesTask2App: App {
    
    @StateObject private var container = AppContainer()

    var body: some Scene {
        WindowGroup {
            HomeView()
                .environmentObject(container)
        }
    }
}
