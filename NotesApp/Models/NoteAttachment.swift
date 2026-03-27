//
//  NoteAttachment.swift
//  NotesApp
//
//  Created by farhanmzr on 27/03/26.
//


import Foundation
import Combine

struct NoteAttachment: Identifiable, Codable, Hashable {
    let id: UUID
    let type: AttachmentType
    let fileName: String
    let filePath: String
    let mimeType: String?
    let createdAt: Date

    init(
        id: UUID = UUID(),
        type: AttachmentType,
        fileName: String,
        filePath: String,
        mimeType: String? = nil,
        createdAt: Date = Date()
    ) {
        self.id = id
        self.type = type
        self.fileName = fileName
        self.filePath = filePath
        self.mimeType = mimeType
        self.createdAt = createdAt
    }
}
