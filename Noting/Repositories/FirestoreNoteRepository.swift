//
//  FirestoreNoteRepository.swift
//  Noting
//
//  Created by Dung Tan Nguyen on 31/3/26.
//

import Foundation
import Combine
import FirebaseFirestore

final class FirestoreNoteRepository: NoteRepositoryProtocol {

    // MARK: - Dependencies
    private let localRepo: RealmNoteRepository
    private let db: Firestore
    private let collection: CollectionReference

    // MARK: - Publisher (delegate to Realm's live publisher)
    var notesPublisher: AnyPublisher<[Note], Never> {
        localRepo.notesPublisher
    }

    // MARK: - State
    private var listenerRegistration: ListenerRegistration?

    // MARK: - Init
    /// - Parameter userID: optional — scopes to "users/{id}/notes"
    init(userID: String? = nil) {
        self.localRepo = RealmNoteRepository()
        self.db = Firestore.firestore()

        if let userID {
            self.collection = db
                .collection("users")
                .document(userID)
                .collection("notes")
        } else {
            self.collection = db.collection("notes")
        }

        startRealtimeListener()
    }

    deinit {
        listenerRegistration?.remove()
    }

    // MARK: - Fetch — delegates to Realm (fast, searchable, paginated)
    func fetchNotes(
        query: String?,
        sort: SortBy,
        pageSize: Int,
        afterDate: Date?
    ) async throws -> [Note] {
        try await localRepo.fetchNotes(
            query: query,
            sort: sort,
            pageSize: pageSize,
            afterDate: afterDate
        )
    }

    // MARK: - Add
    func addNote(_ note: Note) async throws {
        try await localRepo.addNote(note)
        try await pushToFirestore(note)
    }

    // MARK: - Delete
    func deleteNote(id: UUID) async throws {
        try await localRepo.deleteNote(id: id)
        try await collection.document(id.uuidString).delete()
    }

    // MARK: - Update
    func updateNote(id: UUID, newText: String) async throws {
        try await localRepo.updateNote(id: id, newText: newText)
        try await collection.document(id.uuidString).updateData([
            "text": newText,
            "updatedAt": FieldValue.serverTimestamp()
        ])
    }

    // MARK: - Firestore push
    private func pushToFirestore(_ note: Note) async throws {
        let data: [String: Any] = [
            "id":         note.id.uuidString,
            "text":       note.text,
            "createdAt":  Timestamp(date: note.createdAt),
            "updatedAt":  FieldValue.serverTimestamp(),
            "background": note.background.firestoreDict
        ]
        try await collection
            .document(note.id.uuidString)
            .setData(data, merge: true)

        try await localRepo.markSynced(id: note.id)
    }

    // MARK: - Real-time Firestore listener

    private func startRealtimeListener() {
        listenerRegistration = collection
            .order(by: "createdAt", descending: true)
            .limit(to: 500)
            .addSnapshotListener { [weak self] snapshot, error in
                guard let self else { return }

                if let error {
                    print("Firestore listener error: \(error)")
                    return
                }
                guard let snapshot else { return }

                let changes = snapshot.documentChanges
                Task { await self.applyChanges(changes) }
            }
    }

    private func applyChanges(_ changes: [DocumentChange]) async {
        for change in changes {
            guard let note = note(from: change.document) else { continue }

            switch change.type {
            case .added:
                let existing = try? await localRepo.fetchNotes(
                    query: nil, sort: .newest, pageSize: 1, afterDate: nil
                )
                let alreadyLocal = existing?.contains { $0.id == note.id } ?? false
                if !alreadyLocal {
                    try? await localRepo.addNote(note)
                }
            case .modified:
                try? await localRepo.updateNote(id: note.id, newText: note.text)
            case .removed:
                try? await localRepo.deleteNote(id: note.id)
            @unknown default:
                break
            }
        }
    }

    // MARK: - Firestore document → Note
    private func note(from document: QueryDocumentSnapshot) -> Note? {
        let data = document.data()

        guard
            let idStr = data["id"] as? String,
            let id    = UUID(uuidString: idStr),
            let text  = data["text"] as? String,
            let ts    = data["createdAt"] as? Timestamp
        else { return nil }

        let bgDict = data["background"] as? [String: Any] ?? [:]
        return Note(
            id: id,
            text: text,
            createdAt: ts.dateValue(),
            background: NoteBackground.from(firestoreDict: bgDict),
            isSynced: true
        )
    }
}
