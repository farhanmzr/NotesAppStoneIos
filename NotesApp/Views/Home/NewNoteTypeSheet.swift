//
//  NewNoteTypeSheet.swift
//  NotesApp
//
//  Created by farhanmzr on 27/03/26.
//


import SwiftUI

struct NewNoteTypeSheet: View {
    let onSelect: (NoteType) -> Void

    var body: some View {
        NavigationStack {
            List(NoteType.allCases) { type in
                Button {
                    onSelect(type)
                } label: {
                    HStack {
                        Text(type.displayName)
                        Spacer()
                        Image(systemName: "chevron.right")
                            .foregroundStyle(.secondary)
                    }
                }
                .foregroundStyle(.primary)
            }
            .navigationTitle("New Note Type")
        }
    }
}