//
//  NoteListView.swift
//  Noting
//
//  Created by Dung Tan Nguyen on 30/3/26.
//

import SwiftUI

struct NoteListView: View {

    @EnvironmentObject private var viewModel: NoteViewModel
    @State private var showAddNote = false
    @State private var showSortMenu = false

    private var numberOfColumns = ScreenWidth.current.columnCount

    var body: some View {
        ZStack {
            AppBackgroundView()

            VStack(spacing: 0) {
                headerBar
                
                SearchBar(text: $viewModel.searchQuery)
                    .padding(.horizontal, 16)
                    .padding(.bottom, 0)
                
                if viewModel.isEmpty {
                    EmptyView(isSearching: viewModel.isSearchActive)
                } else {
                    notesBoard
                }
            }
        }
        .sheet(isPresented: $showAddNote) { AddNoteView() }
        .alert("Something went wrong",
               isPresented: Binding(
                get: { viewModel.errorMessage != nil },
                set: { if !$0 { viewModel.errorMessage = nil } }
               )
        ) {
            Button("OK", role: .cancel) { viewModel.errorMessage = nil }
        } message: {
            Text(viewModel.errorMessage ?? "")
        }
        .task { await viewModel.resetAndLoad() }
    }

    // MARK: - Header

    private var headerBar: some View {
        HStack {
            Text("Notes")
                .font(.largeTitle)
                .fontWeight(.bold)

            Spacer()

            Menu {
                Picker("Sort", selection: $viewModel.sortOrder) {
                    ForEach(SortBy.allCases) { order in
                        Label(order.rawValue,
                              systemImage: order == .newest ? "arrow.down.circle" : "arrow.up.circle")
                            .tag(order)
                    }
                }
            } label: {
                Image(systemName: "arrow.up.arrow.down.circle")
                    .font(.title2)
                    .foregroundStyle(.primary)
            }

            Button { showAddNote = true } label: {
                Image(systemName: "plus.circle.fill")
                    .font(.title2)
                    .foregroundStyle(.primary)
            }
        }
        .padding(.horizontal, 16)
        .padding(.top, 8)
        .padding(.bottom, 10)
    }

    // MARK: - Notes board
    private var notesBoard: some View {
        GeometryReader { geo in
            let boardWidth = geo.size.width
            let boardHeight = geo.size.height - 40
            let columns = Array(repeating: GridItem(.flexible()), count: numberOfColumns)
            
            ZStack {
                Group {
                    if let img = UIImage(named: "board_texture") {
                        Image(uiImage: img)
                            .resizable()
                            .scaledToFill()
                    } else {
                        RoundedRectangle(cornerRadius: 12)
                            .fill(Color(.systemBackground).opacity(0.6))
                            .overlay(RoundedRectangle(cornerRadius: 12).stroke(Color(.separator).opacity(0.12)))
                    }
                }
                .frame(width: boardWidth, height: boardHeight)
                .clipped()
                .cornerRadius(12)
                
                ScrollView {
                    LazyVGrid(columns: columns, spacing: 24) {
                        ForEach(viewModel.displayedNotes) { note in
                            NoteCardView(note: note) {
                                viewModel.deleteNote(note)
                            }
                            .frame(width: itemSize(for: boardWidth, columns: numberOfColumns), height: 220)
                            .onAppear { viewModel.loadMoreIfNeeded(currentNote: note) }
                        }

                        if viewModel.isLoading {
                            ProgressView().padding()
                                .frame(maxWidth: .infinity)
                        }
                    }
                    .padding(16)
                }
                .frame(width: boardWidth, height: boardHeight)
                .cornerRadius(12)
            }
            .frame(maxWidth: .infinity,
                   maxHeight: .infinity,
                   alignment: .center)
        }
        .padding([.horizontal, .bottom])
    }

    private func itemSize(for totalWidth: CGFloat, columns: Int) -> CGFloat {
        let spacing: CGFloat = 16
        let totalSpacing = spacing * CGFloat(columns - 1) + 32
        let available = max(100, totalWidth - totalSpacing)
        return floor(available / CGFloat(columns))
    }

    private func randomOffset(for note: Note, maxX: CGFloat = 8, maxY: CGFloat = 6) -> CGSize {
        let s = note.id.uuidString
        let vals = s.unicodeScalars.map { Int($0.value) }
        let seed = vals.reduce(0, +)
        let x = CGFloat((seed % Int(maxX * 100)) - Int(maxX * 50)) / 100.0
        let y = CGFloat(((seed / 7) % Int(maxY * 100)) - Int(maxY * 50)) / 100.0
        return CGSize(width: x, height: y)
    }
}

#Preview {
    NoteListView()
        .environmentObject(NoteViewModel(repository: RealmNoteRepository()))
}
