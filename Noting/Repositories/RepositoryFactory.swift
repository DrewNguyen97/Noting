//
//  RepositoryFactory.swift
//  Noting
//
//  Created by Dung Tan Nguyen on 31/3/26.
//

import Foundation

enum RepositoryFactory {
    
    static let useFirestore = true
    static let userID: String? = nil

    static func makeNoteRepository() -> any NoteRepositoryProtocol {
        if useFirestore {
            return FirestoreNoteRepository(userID: userID)
        } else {
            return RealmNoteRepository()
        }
    }
}
