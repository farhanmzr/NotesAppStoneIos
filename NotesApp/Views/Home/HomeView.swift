//
//  HomeView.swift
//  NotesApp
//
//  Created by farhanmzr on 27/03/26.
//


import SwiftUI
import Combine

struct HomeView: View {
    @EnvironmentObject private var container: AppContainer
    @State private var query = ""
    @State private var selectedType: NoteType? = nil
    @State private var newestFirst = true
    @State private var showNewNoteSheet = false
    @State private var presentedType: NoteType?

    private var filteredNotes: [Note] {
        var result = container.repository.notes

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

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 16) {
                    controls

                    if filteredNotes.isEmpty {
                        ContentUnavailableView(
                            "No notes yet",
                            systemImage: "note.text.badge.plus",
                            description: Text("Create your first Task 2 note.")
                        )
                        .padding(.top, 50)
                    } else {
                        LazyVGrid(
                            columns: [
                                GridItem(.flexible(), spacing: 12),
                                GridItem(.flexible(), spacing: 12)
                            ],
                            spacing: 12
                        ) {
                            ForEach(filteredNotes) { note in
                                NavigationLink {
                                    MediaNoteEditorView(
                                        noteType: note.type,
                                        existingNoteID: note.id
                                    )
                                    .environmentObject(container)
                                } label: {
                                    NoteCardView(note: note)
                                }
                                .buttonStyle(.plain)
                                .contextMenu {
                                    Button(role: .destructive) {
                                        container.repository.delete(noteID: note.id)
                                    } label: {
                                        Label("Delete", systemImage: "trash")
                                    }
                                }
                            }
                        }
                    }
                }
                .padding()
            }
            .navigationTitle("Notes Task 2")
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        showNewNoteSheet = true
                    } label: {
                        Image(systemName: "plus")
                    }
                }
            }
            .sheet(isPresented: $showNewNoteSheet) {
                NewNoteTypeSheet { type in
                    presentedType = type
                    showNewNoteSheet = false
                }
            }
            .sheet(item: $presentedType) { type in
                NavigationStack {
                    MediaNoteEditorView(noteType: type, existingNoteID: nil)
                        .environmentObject(container)
                }
            }
        }
    }

    private var controls: some View {
        VStack(spacing: 12) {
            TextField("Search notes", text: $query)
                .textFieldStyle(.roundedBorder)

            HStack {
                Menu {
                    Button("All") { selectedType = nil }
                    ForEach(NoteType.allCases) { type in
                        Button(type.displayName) {
                            selectedType = type
                        }
                    }
                } label: {
                    Label(
                        selectedType?.displayName ?? "All Types",
                        systemImage: "line.3.horizontal.decrease.circle"
                    )
                    .frame(maxWidth: .infinity)
                }
                .buttonStyle(.bordered)

                Menu {
                    Button("Newest First") { newestFirst = true }
                    Button("Oldest First") { newestFirst = false }
                } label: {
                    Label(
                        newestFirst ? "Newest" : "Oldest",
                        systemImage: "arrow.up.arrow.down"
                    )
                    .frame(maxWidth: .infinity)
                }
                .buttonStyle(.bordered)
            }
        }
    }
}
