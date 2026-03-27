//
//  DrawingViewModel.swift
//  NotesApp
//
//  Created by farhanmzr on 27/03/26.
//


import Foundation
import PencilKit
import Combine

@MainActor
final class DrawingViewModel: ObservableObject {
    @Published var drawing = PKDrawing()

    func exportPNGData() -> Data? {
        let image = drawing.image(from: drawing.bounds, scale: 2.0)
        return image.pngData()
    }

    func clear() {
        drawing = PKDrawing()
    }
}
