//
//  ImageVideoPicker.swift
//  NotesApp
//
//  Created by farhanmzr on 27/03/26.
//


import SwiftUI
import UIKit
import UniformTypeIdentifiers
import Combine

struct ImageVideoPicker: UIViewControllerRepresentable {
    enum PickerMode: Identifiable, Hashable {
        case photoCamera
        case videoCamera
        case photoLibraryImage
        case photoLibraryVideo

        var id: String {
            switch self {
            case .photoCamera: return "photoCamera"
            case .videoCamera: return "videoCamera"
            case .photoLibraryImage: return "photoLibraryImage"
            case .photoLibraryVideo: return "photoLibraryVideo"
            }
        }
    }

    let mode: PickerMode
    let onPickedFileURL: (URL, String?) -> Void
    let onCancel: () -> Void

    func makeUIViewController(context: Context) -> UIImagePickerController {
        let picker = UIImagePickerController()
        picker.delegate = context.coordinator

        switch mode {
        case .photoCamera:
            picker.sourceType = .camera
            picker.mediaTypes = ["public.image"]

        case .videoCamera:
            picker.sourceType = .camera
            picker.mediaTypes = ["public.movie"]
            picker.cameraCaptureMode = .video

        case .photoLibraryImage:
            picker.sourceType = .photoLibrary
            picker.mediaTypes = ["public.image"]

        case .photoLibraryVideo:
            picker.sourceType = .photoLibrary
            picker.mediaTypes = ["public.movie"]
        }

        return picker
    }

    func updateUIViewController(_ uiViewController: UIImagePickerController, context: Context) {}

    func makeCoordinator() -> Coordinator {
        Coordinator(self)
    }

    final class Coordinator: NSObject, UINavigationControllerDelegate, UIImagePickerControllerDelegate {
        let parent: ImageVideoPicker

        init(_ parent: ImageVideoPicker) {
            self.parent = parent
        }

        func imagePickerControllerDidCancel(_ picker: UIImagePickerController) {
            parent.onCancel()
        }

        func imagePickerController(
            _ picker: UIImagePickerController,
            didFinishPickingMediaWithInfo info: [UIImagePickerController.InfoKey : Any]
        ) {
            if let mediaURL = info[.mediaURL] as? URL {
                parent.onPickedFileURL(mediaURL, "video/mp4")
                return
            }

            if let image = info[.originalImage] as? UIImage {
                let tempURL = FileManager.default.temporaryDirectory
                    .appendingPathComponent("\(UUID().uuidString).jpg")

                if let data = image.jpegData(compressionQuality: 0.9) {
                    do {
                        try data.write(to: tempURL)
                        parent.onPickedFileURL(tempURL, "image/jpeg")
                        return
                    } catch {
                        parent.onCancel()
                        return
                    }
                }
            }

            parent.onCancel()
        }
    }
}
