//
//  MediaNoteEditorView.swift
//  NotesApp
//
//  Created by farhanmzr on 27/03/26.
//


import SwiftUI
import UniformTypeIdentifiers
import Combine

struct MediaNoteEditorView: View {
    @EnvironmentObject private var container: AppContainer
    @Environment(\.dismiss) private var dismiss

    let noteType: NoteType
    let existingNoteID: UUID?

    @State private var title = ""
    @State private var descriptionText = ""
    @State private var attachments: [NoteAttachment] = []
    @State private var errorMessage: String?

    @State private var showFileImporter = false
    @State private var showAttachmentChooser = false
    @State private var pickerMode: ImageVideoPicker.PickerMode?
    @State private var showDrawing = false
    @State private var sharedURL: SharedURLItem?
    @State private var showDeleteNoteAlert = false
    @State private var isRecordingAudio = false

    private var workingNoteID: UUID {
        existingNoteID ?? temporaryNewNoteID
    }

    @State private var temporaryNewNoteID = UUID()

    var body: some View {
        Form {
            Section("Details") {
                TextField("Title", text: $title)

                TextField("Description", text: $descriptionText, axis: .vertical)
                    .lineLimit(4...8)
            }

            Section("Attachments") {
                if attachments.isEmpty {
                    Text("No attachments yet")
                        .foregroundStyle(.secondary)
                } else {
                    ForEach(attachments) { attachment in
                        AttachmentRowView(
                            attachment: attachment,
                            onTap: {
                                sharedURL = SharedURLItem(url: URL(fileURLWithPath: attachment.filePath))
                            },
                            onDelete: {
                                deleteAttachment(attachment)
                            }
                        )
                        .listRowInsets(EdgeInsets())
                        .listRowBackground(Color.clear)
                    }
                }

                Button {
                    showAttachmentChooser = true
                } label: {
                    Label("Add Attachment", systemImage: "plus.circle.fill")
                }
            }

            if noteType == .audio {
                Section("Audio Recording") {
                    if isRecordingAudio {
                        Button("Stop Recording") {
                            container.audioRecorder.stopRecording()
                            isRecordingAudio = false
                            refreshRecordedAudioAttachments()
                        }
                        .foregroundStyle(.red)
                    } else {
                        Button("Start Recording") {
                            Task {
                                let granted = await container.audioRecorder.requestPermission()
                                guard granted else {
                                    errorMessage = "Microphone permission denied."
                                    return
                                }

                                let fileName = "\(UUID().uuidString).m4a"
                                let url = container.fileStorage
                                    .makeFolder(for: workingNoteID)
                                    .appendingPathComponent(fileName)

                                do {
                                    try container.audioRecorder.startRecording(to: url)
                                    isRecordingAudio = true
                                } catch {
                                    errorMessage = error.localizedDescription
                                }
                            }
                        }
                    }
                }
            }

            Section("Metadata") {
                Text("Type: \(noteType.displayName)")
                Text("Created / modified dates are stored locally")
            }

            if existingNoteID != nil {
                Section {
                    Button("Delete Note", role: .destructive) {
                        showDeleteNoteAlert = true
                    }
                }
            }
        }
        .navigationTitle(existingNoteID == nil ? "New \(noteType.displayName)" : "Edit \(noteType.displayName)")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Button("Save") {
                    saveNote()
                }
            }
        }
        .confirmationDialog(
            "Choose Attachment Source",
            isPresented: $showAttachmentChooser,
            titleVisibility: .visible
        ) {
            switch noteType {
            case .audio:
                Button("Upload Audio File") {
                    showFileImporter = true
                }
                Button("Record with Microphone") {
                    Task {
                        let granted = await container.audioRecorder.requestPermission()
                        guard granted else {
                            errorMessage = "Microphone permission denied."
                            return
                        }

                        let fileName = "\(UUID().uuidString).m4a"
                        let url = container.fileStorage
                            .makeFolder(for: workingNoteID)
                            .appendingPathComponent(fileName)

                        do {
                            try container.audioRecorder.startRecording(to: url)
                            isRecordingAudio = true
                        } catch {
                            errorMessage = error.localizedDescription
                        }
                    }
                }

            case .video:
                Button("Upload Video File") {
                    showFileImporter = true
                }
                Button("Record Video") {
                    pickerMode = .videoCamera
                }

            case .photo:
                Button("Upload Photo File") {
                    showFileImporter = true
                }
                Button("Capture Photo") {
                    pickerMode = .photoCamera
                }

            case .drawing:
                Button("Create Drawing") {
                    showDrawing = true
                }
            }
        }
        .fileImporter(
            isPresented: $showFileImporter,
            allowedContentTypes: allowedTypes,
            allowsMultipleSelection: true
        ) { result in
            switch result {
            case .success(let urls):
                appendImportedFiles(urls)
            case .failure(let error):
                errorMessage = error.localizedDescription
            }
        }
        .sheet(item: $pickerMode) { mode in
            ImageVideoPicker(
                mode: mode,
                onPickedFileURL: { url, mimeType in
                    appendCapturedMedia(url: url, mimeType: mimeType)
                    pickerMode = nil
                },
                onCancel: {
                    pickerMode = nil
                }
            )
        }
        .sheet(isPresented: $showDrawing) {
            DrawingCanvasView { data in
                appendDrawingData(data)
            }
        }
        .sheet(item: $sharedURL) { item in
            ShareSheet(items: [item.url])
        }
        .alert("Error", isPresented: Binding(
            get: { errorMessage != nil },
            set: { if !$0 { errorMessage = nil } }
        )) {
            Button("OK", role: .cancel) {
                errorMessage = nil
            }
        } message: {
            Text(errorMessage ?? "")
        }
        .alert("Delete this note?", isPresented: $showDeleteNoteAlert) {
            Button("Delete", role: .destructive) {
                if let id = existingNoteID {
                    container.repository.delete(noteID: id)
                }
                dismiss()
            }
            Button("Cancel", role: .cancel) {}
        } message: {
            Text("This action cannot be undone.")
        }
        .onAppear {
            loadIfEditing()
        }
    }

    private var allowedTypes: [UTType] {
        switch noteType {
        case .audio:
            return [.audio]
        case .video:
            return [.movie]
        case .photo:
            return [.image]
        case .drawing:
            return [.png, .jpeg]
        }
    }

    private func loadIfEditing() {
        guard let id = existingNoteID, let note = container.repository.note(id: id) else { return }
        title = note.title
        descriptionText = note.description
        attachments = note.attachments
    }

    private func saveNote() {
        let cleanTitle = title.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ? "Untitled" : title

        if let id = existingNoteID, var note = container.repository.note(id: id) {
            note.title = cleanTitle
            note.description = descriptionText
            note.attachments = attachments
            note.modifiedAt = Date()
            container.repository.update(note)
        } else {
            let note = Note(
                id: workingNoteID,
                title: cleanTitle,
                description: descriptionText,
                type: noteType,
                attachments: attachments,
                createdAt: Date(),
                modifiedAt: Date()
            )
            container.repository.add(note)
        }

        dismiss()
    }

    private func deleteAttachment(_ attachment: NoteAttachment) {
        attachments.removeAll { $0.id == attachment.id }
        container.fileStorage.removeFileIfExists(at: attachment.filePath)
    }

    private func appendImportedFiles(_ urls: [URL]) {
        for url in urls {
            let accessed = url.startAccessingSecurityScopedResource()
            defer {
                if accessed { url.stopAccessingSecurityScopedResource() }
            }

            do {
                let savedURL = try container.fileStorage.copyImportedFile(
                    from: url,
                    noteID: workingNoteID,
                    preferredName: UUID().uuidString
                )

                let attachment = NoteAttachment(
                    type: noteType.toAttachmentType(),
                    fileName: savedURL.lastPathComponent,
                    filePath: savedURL.path,
                    mimeType: nil
                )
                attachments.append(attachment)
            } catch {
                errorMessage = "Failed to import file: \(error.localizedDescription)"
            }
        }
    }

    private func appendCapturedMedia(url: URL, mimeType: String?) {
        do {
            let savedURL = try container.fileStorage.copyImportedFile(
                from: url,
                noteID: workingNoteID,
                preferredName: UUID().uuidString
            )

            let attachment = NoteAttachment(
                type: noteType.toAttachmentType(),
                fileName: savedURL.lastPathComponent,
                filePath: savedURL.path,
                mimeType: mimeType
            )
            attachments.append(attachment)
        } catch {
            errorMessage = "Failed to save media: \(error.localizedDescription)"
        }
    }

    private func appendDrawingData(_ data: Data) {
        do {
            let fileName = "\(UUID().uuidString).png"
            let savedURL = try container.fileStorage.writeData(
                data,
                noteID: workingNoteID,
                fileName: fileName
            )

            let attachment = NoteAttachment(
                type: .drawing,
                fileName: savedURL.lastPathComponent,
                filePath: savedURL.path,
                mimeType: "image/png"
            )
            attachments.append(attachment)
        } catch {
            errorMessage = "Failed to save drawing: \(error.localizedDescription)"
        }
    }

    private func refreshRecordedAudioAttachments() {
        let folder = container.fileStorage.makeFolder(for: workingNoteID)

        do {
            let files = try FileManager.default.contentsOfDirectory(
                at: folder,
                includingPropertiesForKeys: [.creationDateKey],
                options: [.skipsHiddenFiles]
            )

            let existingPaths = Set(attachments.map { $0.filePath })

            let newAudioFiles = files
                .filter { $0.pathExtension.lowercased() == "m4a" }
                .filter { !existingPaths.contains($0.path) }

            let newAttachments = newAudioFiles.map {
                NoteAttachment(
                    type: .audio,
                    fileName: $0.lastPathComponent,
                    filePath: $0.path,
                    mimeType: "audio/m4a"
                )
            }

            attachments.append(contentsOf: newAttachments)
        } catch {
            errorMessage = "Failed to load recorded audio."
        }
    }
}

private extension NoteType {
    func toAttachmentType() -> AttachmentType {
        switch self {
        case .audio: return .audio
        case .video: return .video
        case .photo: return .photo
        case .drawing: return .drawing
        }
    }
}

private struct SharedURLItem: Identifiable, Equatable {
    let id = UUID()
    let url: URL
}
