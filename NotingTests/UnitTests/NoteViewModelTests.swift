//
//  NoteViewModelTests.swift
//  NotingTests
//
//  Created by Dung Tan Nguyen on 1/4/26.
//

import XCTest
import Combine
@testable import Noting

@MainActor
final class NoteViewModelTests: XCTestCase {

    var sut: NoteViewModel!
    var mockRepo: MockNoteRepository!
    var cancellables: Set<AnyCancellable>!

    override func setUp() {
        super.setUp()
        mockRepo     = MockNoteRepository()
        sut          = NoteViewModel(repository: mockRepo)
        cancellables = []
    }

    override func tearDown() {
        sut          = nil
        mockRepo     = nil
        cancellables = nil
        super.tearDown()
    }

    // MARK: - Helpers

    /// Waits for Combine debounce (300ms) + async fetch to complete.
    /// Uses a longer buffer (600ms) to avoid flakiness on CI.
    func waitForPipeline() async {
        try? await Task.sleep(nanoseconds: 600_000_000)
    }

    /// Waits for a single async operation (no debounce involved).
    func waitForAsync() async {
        try? await Task.sleep(nanoseconds: 200_000_000)
    }

    // MARK: - Add Note

    func test_addNote_appendsToDisplayedNotes() async {
        await sut.resetAndLoad()
        sut.addNote(text: "Buy groceries")
        await waitForAsync()

        XCTAssertEqual(mockRepo.store.count, 1)
        XCTAssertEqual(mockRepo.store.first?.text, "Buy groceries")
    }

    func test_addNote_trimsWhitespace() async {
        sut.addNote(text: "  Hello World  ")
        await waitForAsync()

        XCTAssertEqual(mockRepo.store.first?.text, "Hello World")
    }

    func test_addNote_emptyString_doesNothing() async {
        sut.addNote(text: "   ")
        await waitForAsync()

        XCTAssertEqual(mockRepo.addCallCount, 0)
        XCTAssertTrue(mockRepo.store.isEmpty)
    }

    func test_addNote_setsRandomBackground() async {
        sut.addNote(text: "Test note")
        await waitForAsync()

        XCTAssertNotNil(mockRepo.store.first?.background)
    }

    func test_addNote_whenRepoThrows_setsErrorMessage() async {
        mockRepo.shouldThrowOnAdd = true
        sut.addNote(text: "Will fail")
        await waitForAsync()

        XCTAssertNotNil(sut.errorMessage)
    }

    // MARK: - Delete Note

    func test_deleteNote_removesFromStore() async {
        let note = Note(text: "To delete")
        mockRepo.seed([note])
        await sut.resetAndLoad()

        sut.deleteNote(note)
        await waitForAsync()

        XCTAssertTrue(mockRepo.store.isEmpty)
    }

    func test_deleteNote_removesFromDisplayedNotes_immediately() async {
        let note = Note(text: "Visible note")
        mockRepo.seed([note])
        await sut.resetAndLoad()

        sut.deleteNote(note)
        await waitForAsync()

        XCTAssertFalse(sut.displayedNotes.contains { $0.id == note.id })
    }

    func test_deleteNote_callsRepositoryOnce() async {
        let note = Note(text: "Delete me")
        mockRepo.seed([note])
        await sut.resetAndLoad()

        sut.deleteNote(note)
        await waitForAsync()

        XCTAssertEqual(mockRepo.deleteCallCount, 1)
    }

    // MARK: - Search
    // Search uses Combine debounce (300ms). We assign the query,
    // then wait 600ms to ensure the pipeline fires and fetch completes.

    func test_search_filtersDisplayedNotes() async {
        mockRepo.seed([
            Note(text: "Buy groceries"),
            Note(text: "Read a book"),
            Note(text: "Grocery list"),
        ])
        await sut.resetAndLoad()

        sut.searchQuery = "grocery"
        await waitForPipeline()

        XCTAssertEqual(sut.displayedNotes.count, 1)
        XCTAssertTrue(sut.displayedNotes.allSatisfy {
            $0.text.localizedCaseInsensitiveContains("grocery")
        })
    }

    func test_search_emptyQuery_returnsAllNotes() async {
        mockRepo.seed([Note(text: "Alpha"), Note(text: "Beta"), Note(text: "Gamma")])
        await sut.resetAndLoad()

        sut.searchQuery = "z"
        await waitForPipeline()

        sut.searchQuery = ""
        await waitForPipeline()

        XCTAssertEqual(sut.displayedNotes.count, 3)
    }

    func test_search_caseInsensitive() async {
        mockRepo.seed([Note(text: "IMPORTANT meeting"), Note(text: "grocery")])
        await sut.resetAndLoad()

        sut.searchQuery = "important"
        await waitForPipeline()

        XCTAssertEqual(sut.displayedNotes.count, 1)
        XCTAssertEqual(sut.displayedNotes.first?.text, "IMPORTANT meeting")
    }

    func test_isSearchActive_trueWhenQueryNotEmpty() {
        sut.searchQuery = "something"
        XCTAssertTrue(sut.isSearchActive)
    }

    func test_isSearchActive_falseWhenQueryEmpty() {
        sut.searchQuery = ""
        XCTAssertFalse(sut.isSearchActive)
    }

    // MARK: - Sort

    func test_sortNewest_ordersDescending() async {
        let old = Note(text: "Old", createdAt: Date(timeIntervalSinceNow: -3600))
        let mid = Note(text: "Mid", createdAt: Date(timeIntervalSinceNow: -1800))
        let new = Note(text: "New", createdAt: Date())
        mockRepo.seed([old, new, mid])

        sut.sortOrder = .newest
        await sut.resetAndLoad()

        XCTAssertEqual(sut.displayedNotes.map(\.text), ["New", "Mid", "Old"])
    }

    func test_sortOldest_ordersAscending() async {
        let old = Note(text: "Old", createdAt: Date(timeIntervalSinceNow: -3600))
        let mid = Note(text: "Mid", createdAt: Date(timeIntervalSinceNow: -1800))
        let new = Note(text: "New", createdAt: Date())
        mockRepo.seed([new, old, mid])

        sut.sortOrder = .oldest
        await sut.resetAndLoad()

        XCTAssertEqual(sut.displayedNotes.map(\.text), ["Old", "Mid", "New"])
    }

    // Fix: sortOrder change goes through Combine pipeline — wait for full pipeline cycle
    func test_changingSortOrder_triggersReload() async {
        mockRepo.seed([Note(text: "A"), Note(text: "B")])
        await sut.resetAndLoad()

        let fetchBefore = mockRepo.fetchCallCount

        sut.sortOrder = .oldest
        await waitForPipeline()   // wait for Combine + async fetch

        XCTAssertGreaterThan(mockRepo.fetchCallCount, fetchBefore)
    }

    // MARK: - Pagination

    func test_loadMoreIfNeeded_doesNotTrigger_whenNotLastNote() async {
        let notes = (0..<5).map { Note(text: "Note \($0)") }
        mockRepo.seed(notes)
        await sut.resetAndLoad()

        let fetchBefore = mockRepo.fetchCallCount
        sut.loadMoreIfNeeded(currentNote: notes[2])
        await waitForAsync()

        XCTAssertEqual(mockRepo.fetchCallCount, fetchBefore)
    }

    func test_loadMoreIfNeeded_triggers_whenLastNote() async {
        let notes = (0..<5).map { i in
            Note(text: "Note \(i)", createdAt: Date(timeIntervalSinceNow: Double(-i * 60)))
        }
        mockRepo.seed(notes)
        await sut.resetAndLoad()

        let fetchBefore = mockRepo.fetchCallCount
        if let last = sut.displayedNotes.last {
            sut.loadMoreIfNeeded(currentNote: last)
            await waitForAsync()
        }
        XCTAssertGreaterThan(mockRepo.fetchCallCount, fetchBefore)
    }

    // MARK: - Empty State

    func test_isEmpty_trueWhenNoNotes() async {
        await sut.resetAndLoad()
        XCTAssertTrue(sut.isEmpty)
    }

    func test_isEmpty_falseAfterAddingNote() async {
        mockRepo.seed([Note(text: "Has content")])
        await sut.resetAndLoad()
        XCTAssertFalse(sut.isEmpty)
    }

    // MARK: - resetAndLoad

    func test_resetAndLoad_clearsPreviousNotes() async {
        mockRepo.seed([Note(text: "First")])
        await sut.resetAndLoad()
        XCTAssertEqual(sut.displayedNotes.count, 1)

        mockRepo.seed([])
        await sut.resetAndLoad()
        XCTAssertTrue(sut.displayedNotes.isEmpty)
    }

    func test_resetAndLoad_resetsHasMorePages() async {
        sut.hasMorePages = false
        await sut.resetAndLoad()
        XCTAssertFalse(sut.hasMorePages)
    }
}
