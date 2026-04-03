//
//  RealmModel.swift
//  Noting
//
//  Created by Dung Tan Nguyen on 31/3/26.
//

import Foundation
import RealmSwift

final class RealmModel: Object {

    @Persisted(primaryKey: true) var id: String = UUID().uuidString
    @Persisted var text: String = ""
    @Persisted var createdAt: Date = Date()
    @Persisted var backgroundRaw: String = ""
    @Persisted var isSynced: Bool = false

    // MARK: - Convenience init from domain model
    convenience init(from note: Note) {
        self.init()
        update(from: note)
    }

    // MARK: - Domain conversion
    func toDomain() -> Note {
        Note(
            id: UUID(uuidString: id) ?? UUID(),
            text: text,
            createdAt: createdAt,
            background: NoteBackground.decoded(from: backgroundRaw),
            isSynced: isSynced
        )
    }

    func update(from note: Note) {
        id            = note.id.uuidString
        text          = note.text
        createdAt     = note.createdAt
        backgroundRaw = note.background.encoded()
        isSynced      = note.isSynced
    }
}
