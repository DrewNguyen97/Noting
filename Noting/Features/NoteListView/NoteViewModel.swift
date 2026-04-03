//
//  NoteViewModel.swift
//  Noting
//
//  Created by Dung Tan Nguyen on 30/3/26.
//

import Foundation
import Combine
import SwiftUI

@MainActor
final class NoteViewModel: ObservableObject {

    // MARK: - Published State
    @Published var displayedNotes: [Note] = []
    @Published var searchQuery: String = ""
    @Published var sortOrder: SortBy = .newest
    @Published var isLoading: Bool = false
    @Published var errorMessage: String? = nil
    @Published var hasMorePages: Bool = true

    // MARK: - Pagination
    private let pageSize = 20
    private var lastFetchedDate: Date? = nil
    private var isFetchingNextPage = false

    // MARK: - Dependencies
    private let repository: any NoteRepositoryProtocol
    private var cancellables = Set<AnyCancellable>()

    // MARK: - Init
    init(repository: any NoteRepositoryProtocol) {
        self.repository = repository
        bindSearchAndSort()
        observeRepository()
    }

    // MARK: - Combine Bindings
    private func bindSearchAndSort() {
        Publishers.CombineLatest(
            $searchQuery
                .debounce(for: .milliseconds(300), scheduler: RunLoop.main)
                .removeDuplicates(),
            $sortOrder
                .removeDuplicates()
        )
        .sink { [weak self] _, _ in
            Task { await self?.resetAndLoad() }
        }
        .store(in: &cancellables)
    }

    private func observeRepository() {
        repository.notesPublisher
            .receive(on: DispatchQueue.main)
            .sink { [weak self] _ in
                Task { await self?.resetAndLoad() }
            }
            .store(in: &cancellables)
    }

    // MARK: - Load / Pagination
    func resetAndLoad() async {
        lastFetchedDate = nil
        hasMorePages = true
        displayedNotes = []
        await fetchNextPage()
    }

    func loadMoreIfNeeded(currentNote: Note) {
        guard
            currentNote.id == displayedNotes.last?.id,
            hasMorePages,
            !isFetchingNextPage
        else { return }
        Task { await fetchNextPage() }
    }

    private func fetchNextPage() async {
        guard hasMorePages, !isFetchingNextPage else { return }
        isFetchingNextPage = true
        isLoading = true
        
        defer {
            isFetchingNextPage = false
            isLoading = false
        }

        do {
            let page = try await repository.fetchNotes(
                query: searchQuery.isEmpty ? nil : searchQuery,
                sort: sortOrder,
                pageSize: pageSize,
                afterDate: lastFetchedDate
            )

            if page.count < pageSize { hasMorePages = false }
            lastFetchedDate = page.last?.createdAt
            displayedNotes += page
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    // MARK: - CRUD
    func addNote(text: String) {
        guard !text.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else { return }
        let note = Note(text: text.trimmingCharacters(in: .whitespacesAndNewlines))
        Task {
            do {
                try await repository.addNote(note)
                await resetAndLoad()
            } catch {
                errorMessage = error.localizedDescription
            }
        }
    }

    func deleteNote(_ note: Note) {
        Task {
            do {
                try await repository.deleteNote(id: note.id)
                displayedNotes.removeAll { $0.id == note.id }
            } catch {
                errorMessage = error.localizedDescription
            }
        }
    }

    // MARK: - Helpers
    var isEmpty: Bool {
        displayedNotes.isEmpty && !isLoading
    }

    var isSearchActive: Bool {
        !searchQuery.isEmpty
    }
}
