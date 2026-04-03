//
//  MockNoteRepository.swift
//  NotingTests
//
//  Created by Dung Tan Nguyen on 1/4/26.
//

import Foundation
import Combine
@testable import Noting

final class MockNoteRepository: NoteRepositoryProtocol {

    // MARK: State
    private(set) var store: [Note] = []
    private let subject = CurrentValueSubject<[Note], Never>([])

    var notesPublisher: AnyPublisher<[Note], Never> {
        subject.eraseToAnyPublisher()
    }

    // MARK: Error injection — set to throw on next call
    var shouldThrowOnAdd    = false
    var shouldThrowOnDelete = false
    var shouldThrowOnUpdate = false

    // MARK: Call tracking
    private(set) var addCallCount    = 0
    private(set) var deleteCallCount = 0
    private(set) var fetchCallCount  = 0

    // MARK: - Protocol

    func fetchNotes(
        query: String?,
        sort: SortBy,
        pageSize: Int,
        afterDate: Date?
    ) async throws -> [Note] {
        fetchCallCount += 1
        var result = store

        if let query, !query.isEmpty {
            result = result.filter {
                $0.text.localizedCaseInsensitiveContains(query)
            }
        }
        if let afterDate {
            result = result.filter {
                sort == .newest ? $0.createdAt < afterDate : $0.createdAt > afterDate
            }
        }
        result.sort { sort == .newest ? $0.createdAt > $1.createdAt : $0.createdAt < $1.createdAt }
        return Array(result.prefix(pageSize))
    }

    func addNote(_ note: Note) async throws {
        addCallCount += 1
        if shouldThrowOnAdd { throw MockError.intentional }
        store.append(note)
        subject.send(store)
    }

    func deleteNote(id: UUID) async throws {
        deleteCallCount += 1
        if shouldThrowOnDelete { throw MockError.intentional }
        store.removeAll { $0.id == id }
        subject.send(store)
    }

    func updateNote(id: UUID, newText: String) async throws {
        if shouldThrowOnUpdate { throw MockError.intentional }
        if let idx = store.firstIndex(where: { $0.id == id }) {
            store[idx] = Note(
                id: store[idx].id,
                text: newText,
                createdAt: store[idx].createdAt,
                background: store[idx].background
            )
            subject.send(store)
        }
    }

    // MARK: - Helpers

    func seed(_ notes: [Note]) {
        store = notes
        subject.send(store)
    }

    enum MockError: Error { case intentional }
}
