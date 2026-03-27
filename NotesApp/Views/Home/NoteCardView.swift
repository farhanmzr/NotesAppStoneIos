//
//  NoteCardView.swift
//  NotesApp
//
//  Created by farhanmzr on 27/03/26.
//


import SwiftUI

struct NoteCardView: View {
    let note: Note

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text(note.title)
                .font(.headline)
                .lineLimit(1)

            Text(note.type.displayName)
                .font(.caption)
                .padding(.horizontal, 10)
                .padding(.vertical, 4)
                .background(Color.blue.opacity(0.12))
                .foregroundStyle(.blue)
                .clipShape(Capsule())

            Text(note.description.isEmpty ? "(No description)" : note.description)
                .font(.subheadline)
                .foregroundStyle(.secondary)
                .lineLimit(4)

            Spacer()

            Text("Attachments: \(note.attachments.count)")
                .font(.caption)

            Text("Modified: \(AppDateFormatter.noteDate.string(from: note.modifiedAt))")
                .font(.caption2)
                .foregroundStyle(.secondary)
        }
        .padding()
        .frame(maxWidth: .infinity, minHeight: 180, alignment: .topLeading)
        .background(Color(.secondarySystemBackground))
        .clipShape(RoundedRectangle(cornerRadius: 18))
    }
}