//
//  NoteType.swift
//  NotesApp
//
//  Created by farhanmzr on 27/03/26.
//


import Foundation

enum NoteType: String, Codable, CaseIterable, Identifiable {
    case audio
    case video
    case photo
    case drawing

    var id: String { rawValue }

    var displayName: String {
        switch self {
        case .audio: return "Audio"
        case .video: return "Video"
        case .photo: return "Photo"
        case .drawing: return "Drawing"
        }
    }
}