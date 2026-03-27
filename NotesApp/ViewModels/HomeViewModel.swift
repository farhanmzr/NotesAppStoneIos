//
//  HomeViewModel.swift
//  NotesApp
//
//  Created by farhanmzr on 27/03/26.
//


import Foundation
import Combine

@MainActor
final class HomeViewModel: ObservableObject {
    @Published var query: String = ""
    @Published var selectedType: NoteType? = nil
    @Published var newestFirst: Bool = true

    private let repository: NotesRepository
    private var cancellables = Set<AnyCancellable>()

    init(repository: NotesRepository) {
        self.repository = repository
    }

    var notes: [Note] {
        var result = repository.notes

        if let selectedType {
            result = result.filter { $0.type == selectedType }
        }

        let q = query.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        if !q.isEmpty {
            result = result.filter {
                $0.title.lowercased().contains(q) ||
                $0.description.lowercased().contains(q) ||
                $0.attachments.contains(where: { $0.fileName.lowercased().contains(q) })
            }
        }

        result.sort {
            newestFirst ? $0.modifiedAt > $1.modifiedAt : $0.modifiedAt < $1.modifiedAt
        }

        return result
    }

    func delete(noteID: UUID) {
        repository.delete(noteID: noteID)
    }
}
