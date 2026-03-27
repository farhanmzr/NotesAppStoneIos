//
//  DrawingCanvasView.swift
//  NotesApp
//
//  Created by farhanmzr on 27/03/26.
//


import SwiftUI
import PencilKit
import Combine

struct DrawingCanvasView: View {
    @Environment(\.dismiss) private var dismiss
    @StateObject private var viewModel = DrawingViewModel()

    let onSave: (Data) -> Void

    var body: some View {
        NavigationStack {
            VStack {
                PencilKitCanvasRepresentable(drawing: $viewModel.drawing)
                    .background(Color(.systemBackground))
            }
            .navigationTitle("Drawing")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button("Clear") {
                        viewModel.clear()
                    }
                }

                ToolbarItem(placement: .topBarTrailing) {
                    Button("Save") {
                        if let data = viewModel.exportPNGData() {
                            onSave(data)
                            dismiss()
                        }
                    }
                }
            }
        }
    }
}
