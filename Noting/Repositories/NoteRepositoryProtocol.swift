//
//  NoteRepositoryProtocol.swift
//  Noting
//
//  Created by Dung Tan Nguyen on 31/3/26.
//

import Foundation
import Combine

enum SortBy: String, CaseIterable, Identifiable {
    case newest = "Newest first"
    case oldest = "Oldest first"
    var id: String { rawValue }
}

// MARK: - Repository Protocol
protocol NoteRepositoryProtocol {

    var notesPublisher: AnyPublisher<[Note], Never> { get }
    
    func fetchNotes(
        query: String?,
        sort: SortBy,
        pageSize: Int,
        afterDate: Date?
    ) async throws -> [Note]

    func addNote(_ note: Note) async throws

    func deleteNote(id: UUID) async throws

    func updateNote(id: UUID, newText: String) async throws
}
