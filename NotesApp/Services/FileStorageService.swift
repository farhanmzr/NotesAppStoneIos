//
//  FileStorageService.swift
//  NotesApp
//
//  Created by farhanmzr on 27/03/26.
//


import Foundation

final class FileStorageService {
    private let baseURL: URL

    init() {
        let appSupport = FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask).first!
        let attachments = appSupport.appendingPathComponent("Attachments", isDirectory: true)
        try? FileManager.default.createDirectory(at: attachments, withIntermediateDirectories: true)
        self.baseURL = attachments
    }

    func makeFolder(for noteID: UUID) -> URL {
        let folder = baseURL.appendingPathComponent(noteID.uuidString, isDirectory: true)
        try? FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
        return folder
    }

    func copyImportedFile(from sourceURL: URL, noteID: UUID, preferredName: String? = nil) throws -> URL {
        let folder = makeFolder(for: noteID)
        let ext = sourceURL.pathExtension
        let name = preferredName ?? UUID().uuidString
        let destination = folder.appendingPathComponent(ext.isEmpty ? name : "\(name).\(ext)")

        if FileManager.default.fileExists(atPath: destination.path) {
            try FileManager.default.removeItem(at: destination)
        }

        try FileManager.default.copyItem(at: sourceURL, to: destination)
        return destination
    }

    func writeData(_ data: Data, noteID: UUID, fileName: String) throws -> URL {
        let folder = makeFolder(for: noteID)
        let destination = folder.appendingPathComponent(fileName)
        try data.write(to: destination, options: .atomic)
        return destination
    }

    func removeFileIfExists(at path: String) {
        let url = URL(fileURLWithPath: path)
        try? FileManager.default.removeItem(at: url)
    }
}
