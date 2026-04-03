//
//  MockNoteRepositoryTests.swift
//  NotingTests
//
//  Created by Dung Tan Nguyen on 1/4/26.
//

import XCTest
import Combine
@testable import Noting

final class MockNoteRepositoryTests: XCTestCase {

    var sut: MockNoteRepository!
    var cancellables: Set<AnyCancellable>!

    override func setUp() {
        super.setUp()
        sut = MockNoteRepository()
        cancellables = []
    }

    override func tearDown() {
        sut = nil
        cancellables = nil
        super.tearDown()
    }

    // MARK: - Add / Delete
    func test_addNote_storesNote() async throws {
        let note = Note(text: "Hello")
        try await sut.addNote(note)
        XCTAssertEqual(sut.store.count, 1)
        XCTAssertEqual(sut.store.first?.text, "Hello")
    }

    func test_deleteNote_removesCorrectNote() async throws {
        let a = Note(text: "A")
        let b = Note(text: "B")
        sut.seed([a, b])

        try await sut.deleteNote(id: a.id)

        XCTAssertEqual(sut.store.count, 1)
        XCTAssertEqual(sut.store.first?.id, b.id)
    }

    func test_updateNote_changesText() async throws {
        let note = Note(text: "Original")
        sut.seed([note])

        try await sut.updateNote(id: note.id, newText: "Updated")

        XCTAssertEqual(sut.store.first?.text, "Updated")
    }

    // MARK: - Error injection
    func test_addNote_throwsWhenShouldThrow() async {
        sut.shouldThrowOnAdd = true
        do {
            try await sut.addNote(Note(text: "Fail"))
            XCTFail("Expected throw")
        } catch {
            XCTAssertTrue(error is MockNoteRepository.MockError)
        }
    }

    func test_deleteNote_throwsWhenShouldThrow() async {
        sut.shouldThrowOnDelete = true
        do {
            try await sut.deleteNote(id: UUID())
            XCTFail("Expected throw")
        } catch {
            XCTAssertTrue(error is MockNoteRepository.MockError)
        }
    }

    // MARK: - Fetch filtering

    func test_fetchNotes_filtersByQuery() async throws {
        sut.seed([
            Note(text: "Buy milk"),
            Note(text: "Read Swift book"),
            Note(text: "Milk and eggs"),
        ])

        let results = try await sut.fetchNotes(
            query: "milk", sort: .newest, pageSize: 20, afterDate: nil
        )

        XCTAssertEqual(results.count, 2)
        XCTAssertTrue(results.allSatisfy {
            $0.text.localizedCaseInsensitiveContains("milk")
        })
    }

    func test_fetchNotes_respectsPageSize() async throws {
        let notes = (0..<10).map { Note(text: "Note \($0)") }
        sut.seed(notes)

        let page = try await sut.fetchNotes(
            query: nil, sort: .newest, pageSize: 3, afterDate: nil
        )

        XCTAssertEqual(page.count, 3)
    }

    func test_fetchNotes_sortNewest_descending() async throws {
        let old = Note(text: "Old", createdAt: Date(timeIntervalSinceNow: -7200))
        let new = Note(text: "New", createdAt: Date())
        sut.seed([old, new])

        let results = try await sut.fetchNotes(
            query: nil, sort: .newest, pageSize: 20, afterDate: nil
        )

        XCTAssertEqual(results.first?.text, "New")
        XCTAssertEqual(results.last?.text, "Old")
    }

    func test_fetchNotes_sortOldest_ascending() async throws {
        let old = Note(text: "Old", createdAt: Date(timeIntervalSinceNow: -7200))
        let new = Note(text: "New", createdAt: Date())
        sut.seed([old, new])

        let results = try await sut.fetchNotes(
            query: nil, sort: .oldest, pageSize: 20, afterDate: nil
        )

        XCTAssertEqual(results.first?.text, "Old")
        XCTAssertEqual(results.last?.text, "New")
    }

    // MARK: - Publisher

    func test_notesPublisher_emitsOnAdd() async throws {
        let expectation = XCTestExpectation(description: "Publisher emits")
        var receivedCount = 0

        sut.notesPublisher
            .dropFirst()
            .sink { notes in
                receivedCount = notes.count
                expectation.fulfill()
            }
            .store(in: &cancellables)

        try await sut.addNote(Note(text: "Trigger"))
        await fulfillment(of: [expectation], timeout: 2)
        XCTAssertEqual(receivedCount, 1)
    }

    func test_notesPublisher_emitsOnDelete() async throws {
        let note = Note(text: "Delete me")
        sut.seed([note])

        let expectation = XCTestExpectation(description: "Publisher emits after delete")

        sut.notesPublisher
            .dropFirst()
            .sink { notes in
                if notes.isEmpty { expectation.fulfill() }
            }
            .store(in: &cancellables)

        try await sut.deleteNote(id: note.id)
        await fulfillment(of: [expectation], timeout: 2)
    }
}
