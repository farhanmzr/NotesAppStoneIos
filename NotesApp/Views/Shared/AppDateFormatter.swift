//
//  AppDateFormatter.swift
//  NotesApp
//
//  Created by farhanmzr on 27/03/26.
//


import Foundation

enum AppDateFormatter {
    static let noteDate: DateFormatter = {
        let f = DateFormatter()
        f.dateStyle = .medium
        f.timeStyle = .short
        return f
    }()
}