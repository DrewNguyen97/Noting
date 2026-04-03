//
//  RealmNoteRepository.swift
//  Noting
//
//  Created by Dung Tan Nguyen on 31/3/26.
//

import Foundation
import Combine
import RealmSwift

// MARK: - RealmNoteRepository

final class RealmNoteRepository: NoteRepositoryProtocol {

    // MARK: - Publisher
    private let notesSubject = CurrentValueSubject<[Note], Never>([])
    private var notificationToken: NotificationToken?

    var notesPublisher: AnyPublisher<[Note], Never> {
        notesSubject.eraseToAnyPublisher()
    }

    // MARK: - Init
    init() {
        observeAllNotes()
    }

    deinit {
        notificationToken?.invalidate()
    }

    // MARK: - Fetch (paginated + filtered)
    func fetchNotes(
        query: String?,
        sort: SortBy,
        pageSize: Int,
        afterDate: Date?
    ) async throws -> [Note] {
        return try await Task.detached(priority: .userInitiated) {
            let realm = try RealmStack.make()
            var results = realm.objects(RealmModel.self)

            if let query, !query.isEmpty {
                results = results.filter("text CONTAINS[c] %@", query)
            }
            if let afterDate {
                let op = sort == .newest ? "<" : ">"
                results = results.filter("createdAt \(op) %@", afterDate as NSDate)
            }
            results = results.sorted(
                byKeyPath: "createdAt",
                ascending: sort == .oldest
            )
            return Array(results.prefix(pageSize)).map { $0.toDomain() }
        }.value
    }

    // MARK: - Add
    func addNote(_ note: Note) async throws {
        try await writeAsync { realm in
            let obj = RealmModel(from: note)
            realm.add(obj)
        }
    }

    // MARK: - Delete
    func deleteNote(id: UUID) async throws {
        try await writeAsync { realm in
            if let obj = realm.object(ofType: RealmModel.self,
                                      forPrimaryKey: id.uuidString) {
                realm.delete(obj)
            }
        }
    }

    // MARK: - Update
    func updateNote(id: UUID, newText: String) async throws {
        try await writeAsync { realm in
            if let obj = realm.object(ofType: RealmModel.self,
                                      forPrimaryKey: id.uuidString) {
                obj.text = newText
            }
        }
    }

    // MARK: - Mark as synced
    func markSynced(id: UUID) async throws {
        try await writeAsync { realm in
            if let obj = realm.object(ofType: RealmModel.self,
                                      forPrimaryKey: id.uuidString) {
                obj.isSynced = true
            }
        }
    }

    // MARK: - Live observation
    private func observeAllNotes() {
        do {
            let realm = try RealmStack.make()
            let results = realm.objects(RealmModel.self)
                .sorted(byKeyPath: "createdAt", ascending: false)

            notificationToken = results.observe { [weak self] changes in
                guard let self else { return }
                switch changes {
                case .initial(let collection),
                     .update(let collection, _, _, _):
                    let notes = Array(collection).map { $0.toDomain() }
                    self.notesSubject.send(notes)
                case .error(let error):
                    print("Realm observation error: \(error)")
                }
            }
        } catch {
            print("RealmNoteRepository init error: \(error)")
        }
    }

    // MARK: - Write helper
    private func writeAsync(_ block: @escaping (Realm) throws -> Void) async throws {
        try await Task.detached(priority: .userInitiated) {
            let realm = try RealmStack.make()
            try realm.write {
                try block(realm)
            }
        }.value
    }
}
