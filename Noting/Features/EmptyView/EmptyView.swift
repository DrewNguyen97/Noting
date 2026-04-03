//
//  EmptyView.swift
//  Noting
//
//  Created by Dung Tan Nguyen on 31/3/26.
//

import SwiftUI

struct EmptyView: View {

    let isSearching: Bool

    var body: some View {
        VStack(spacing: 16) {
            Image(systemName: isSearching ? "magnifyingglass" : "note.text")
                .font(.system(size: 52))
                .foregroundStyle(.secondary)

            Text(isSearching ? "No results found" : "No notes yet")
                .font(.title3)
                .fontWeight(.semibold)
                .foregroundStyle(.primary)

            Text(isSearching
                 ? "Try a different search term."
                 : "Tap + to add your first note.")
                .font(.subheadline)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .padding(.bottom, 80)
    }
}
