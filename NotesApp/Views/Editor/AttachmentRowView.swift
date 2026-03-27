//
//  AttachmentRowView.swift
//  NotesApp
//
//  Created by farhanmzr on 27/03/26.
//


import SwiftUI
import AVFoundation

struct AttachmentRowView: View {
    let attachment: NoteAttachment
    let onTap: () -> Void
    let onDelete: () -> Void

    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: iconName)
                .font(.title3)

            VStack(alignment: .leading, spacing: 4) {
                Text(attachment.fileName)
                    .font(.subheadline)
                    .lineLimit(1)

                Text(AppDateFormatter.noteDate.string(from: attachment.createdAt))
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }

            Spacer()

            Button {
                onTap()
            } label: {
                Image(systemName: "square.and.arrow.down")
            }

            Button(role: .destructive) {
                onDelete()
            } label: {
                Image(systemName: "trash")
            }
        }
        .padding()
        .background(Color(.secondarySystemBackground))
        .clipShape(RoundedRectangle(cornerRadius: 14))
    }

    private var iconName: String {
        switch attachment.type {
        case .audio: return "waveform"
        case .video: return "video"
        case .photo: return "photo"
        case .drawing: return "pencil.and.outline"
        }
    }
}