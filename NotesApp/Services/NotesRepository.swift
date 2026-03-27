//
//  NotesRepository.swift
//  NotesApp
//
//  Created by farhanmzr on 27/03/26.
//


import Combine
import Foundation

@MainActor
final class NotesRepository: ObservableObject {
    @Published private(set) var notes: [Note] = []

    private let notesFileURL: URL
    private let encoder: JSONEncoder
    private let decoder: JSONDecoder

    init() {
        let base = FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask).first!
        try? FileManager.default.createDirectory(at: base, withIntermediateDirectories: true)

        self.notesFileURL = base.appendingPathComponent("notes.json")

        self.encoder = JSONEncoder()
        self.encoder.outputFormatting = [.prettyPrinted]

        self.decoder = JSONDecoder()

        load()
    }

    func load() {
        guard FileManager.default.fileExists(atPath: notesFileURL.path) else {
            notes = []
            return
        }

        do {
            let data = try Data(contentsOf: notesFileURL)
            notes = try decoder.decode([Note].self, from: data)
        } catch {
            print("Failed to load notes: \(error)")
            notes = []
        }
    }

    func save() {
        do {
            let data = try encoder.encode(notes)
            try data.write(to: notesFileURL, options: .atomic)
        } catch {
            print("Failed to save notes: \(error)")
        }
    }

    func add(_ note: Note) {
        notes.insert(note, at: 0)
        save()
    }

    func update(_ note: Note) {
        guard let index = notes.firstIndex(where: { $0.id == note.id }) else { return }
        notes[index] = note
        save()
    }

    func delete(noteID: UUID) {
        notes.removeAll { $0.id == noteID }
        save()
    }

    func note(id: UUID) -> Note? {
        notes.first(where: { $0.id == id })
    }
}
