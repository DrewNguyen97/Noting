//
//  Note.swift
//  Noting
//
//  Created by Dung Tan Nguyen on 30/3/26.
//

import Foundation

struct Note: Identifiable, Equatable, Hashable {
    let id: UUID
    var text: String
    var createdAt: Date
    var background: NoteBackground
    var isSynced: Bool

    init(
        id: UUID = UUID(),
        text: String,
        createdAt: Date = Date(),
        background: NoteBackground = .randomColor(),
        isSynced: Bool = false
    ) {
        self.id = id
        self.text = text
        self.createdAt = createdAt
        self.background = background
        self.isSynced = isSynced
    }
    
    static func == (lhs: Note, rhs: Note) -> Bool { lhs.id == rhs.id }
    
    func hash(into hasher: inout Hasher) { hasher.combine(id) }
}
