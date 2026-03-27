//
//  MediaNoteEditorViewModel.swift
//  NotesApp
//
//  Created by farhanmzr on 27/03/26.
//

import Combine
import Foundation

@MainActor
final class MediaNoteEditorViewModel: ObservableObject {
    @Published var title: String = ""
    @Published var descriptionText: String = ""
    @Published var attachments: [NoteAttachment] = []
    @Published var errorMessage: String?
    @Published var isRecordingAudio = false

    let noteType: NoteType
    let existingNoteID: UUID?
    let workingNoteID: UUID

    private let repository: NotesRepository
    private let fileStorage: FileStorageService
    private let audioRecorder: AudioRecordingService

    init(
        noteType: NoteType,
        existingNoteID: UUID? = nil,
        repository: NotesRepository,
        fileStorage: FileStorageService,
        audioRecorder: AudioRecordingService
    ) {
        self.noteType = noteType
        self.existingNoteID = existingNoteID
        self.workingNoteID = existingNoteID ?? UUID()
        self.repository = repository
        self.fileStorage = fileStorage
        self.audioRecorder = audioRecorder

        if let existingNoteID, let note = repository.note(id: existingNoteID) {
            self.title = note.title
            self.descriptionText = note.description
            self.attachments = note.attachments
        }
    }

    func save() {
        if let existingNoteID, let existing = repository.note(id: existingNoteID) {
            var updated = existing
            updated.title = title.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ? "Untitled" : title
            updated.description = descriptionText
            updated.attachments = attachments
            updated.modifiedAt = Date()
            repository.update(updated)
        } else {
            let note = Note(
                id: workingNoteID,
                title: title.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ? "Untitled" : title,
                description: descriptionText,
                type: noteType,
                attachments: attachments,
                createdAt: Date(),
                modifiedAt: Date()
            )
            repository.add(note)
        }
    }

    func deleteAttachment(_ attachment: NoteAttachment) {
        attachments.removeAll { $0.id == attachment.id }
        fileStorage.removeFileIfExists(at: attachment.filePath)
    }

    func appendImportedFiles(urls: [URL]) {
        for url in urls {
            let accessed = url.startAccessingSecurityScopedResource()
            defer {
                if accessed { url.stopAccessingSecurityScopedResource() }
            }

            do {
                let savedURL = try fileStorage.copyImportedFile(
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

    func appendCapturedMedia(tempURL: URL, mimeType: String?) {
        do {
            let savedURL = try fileStorage.copyImportedFile(
                from: tempURL,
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
            errorMessage = "Failed to save captured media: \(error.localizedDescription)"
        }
    }

    func appendDrawingData(_ data: Data) {
        do {
            let fileName = "\(UUID().uuidString).png"
            let savedURL = try fileStorage.writeData(data, noteID: workingNoteID, fileName: fileName)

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

    func startAudioRecording() async {
        let granted = await audioRecorder.requestPermission()
        guard granted else {
            errorMessage = "Microphone permission denied."
            return
        }

        let fileName = "\(UUID().uuidString).m4a"
        let targetURL = fileStorage.makeFolder(for: workingNoteID).appendingPathComponent(fileName)

        do {
            try audioRecorder.startRecording(to: targetURL)
            isRecordingAudio = true
        } catch {
            errorMessage = "Failed to start recording: \(error.localizedDescription)"
        }
    }

    func stopAudioRecording() {
        audioRecorder.stopRecording()
        isRecordingAudio = false

        let folder = fileStorage.makeFolder(for: workingNoteID)
        do {
            let files = try FileManager.default.contentsOfDirectory(at: folder, includingPropertiesForKeys: nil)
            if let latest = files
                .filter({ $0.pathExtension.lowercased() == "m4a" })
                .sorted(by: { $0.lastPathComponent > $1.lastPathComponent })
                .first {

                let attachment = NoteAttachment(
                    type: .audio,
                    fileName: latest.lastPathComponent,
                    filePath: latest.path,
                    mimeType: "audio/m4a"
                )

                if !attachments.contains(where: { $0.filePath == latest.path }) {
                    attachments.append(attachment)
                }
            }
        } catch {
            errorMessage = "Failed to finalize recording."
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
