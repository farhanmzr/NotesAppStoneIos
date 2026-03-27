//
//  Note.swift
//  NotesApp
//
//  Created by farhanmzr on 27/03/26.
//


import Foundation

struct Note: Identifiable, Codable, Hashable {
    let id: UUID
    var title: String
    var description: String
    let type: NoteType
    var attachments: [NoteAttachment]
    let createdAt: Date
    var modifiedAt: Date

    init(
        id: UUID = UUID(),
        title: String,
        description: String,
        type: NoteType,
        attachments: [NoteAttachment] = [],
        createdAt: Date = Date(),
        modifiedAt: Date = Date()
    ) {
        self.id = id
        self.title = title
        self.description = description
        self.type = type
        self.attachments = attachments
        self.createdAt = createdAt
        self.modifiedAt = modifiedAt
    }
}