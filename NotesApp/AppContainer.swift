//
//  AppContainer.swift
//  NotesApp
//
//  Created by farhanmzr on 27/03/26.
//


import Foundation
import Combine

@MainActor
final class AppContainer: ObservableObject {
    let repository = NotesRepository()
    let fileStorage = FileStorageService()
    let audioRecorder = AudioRecordingService()
}
