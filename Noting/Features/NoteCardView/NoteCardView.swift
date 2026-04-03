//
//  NoteCardView.swift
//  Noting
//
//  Created by Dung Tan Nguyen on 30/3/26.
//

import SwiftUI

struct NoteCardView: View {

    let note: Note
    let onDelete: () -> Void

    @State private var showDeleteConfirm = false

    private static let dateFormatter: DateFormatter = {
        let f = DateFormatter()
        f.dateStyle = .medium
        f.timeStyle = .short
        return f
    }()

    private var rotationAngle: Double {
        let s = note.id.uuidString
        let vals = s.unicodeScalars.map { Int($0.value) }
        let seed = vals.reduce(0, +)
        return Double((seed % 11) - 5) // -5..5 degrees
    }

    var body: some View {
        ZStack(alignment: .topTrailing) {
            note.background.backgroundView()
                .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
            VStack(alignment: .leading, spacing: 0) {
                Color.clear.frame(height: 22)
                
                Spacer(minLength: 4)
                
                Text(note.text)
                    .font(.body)
                    .foregroundColor(note.background.foregroundColor)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(.top, 2)
                    .padding(.horizontal, 14)
                    .padding(.bottom, 8)

                Spacer(minLength: 8)

                Text(Self.dateFormatter.string(from: note.createdAt))
                    .font(.caption2)
                    .foregroundColor(note.background.foregroundColor.opacity(0.85))
                    .frame(maxWidth: .infinity, alignment: .trailing)
                    .padding(.horizontal, 14)
                    .padding(.vertical, 8)
            }
            .frame(minHeight: 120)

            Button {
                showDeleteConfirm = true
            } label: {
                Image(systemName: "xmark.circle.fill")
                    .font(.system(size: 20))
                    .foregroundColor(note.background.foregroundColor.opacity(0.9))
                    .padding(8)
            }

            VStack(spacing: 2) {
                HStack {
                    Spacer()
                    PinView(color: note.background.foregroundColor.opacity(0.95))
                        .frame(width: 22, height: 22)
                    Spacer()
                }
                HStack {
                    Spacer()
                    TapeView()
                        .frame(width: 56, height: 16)
                    Spacer()
                }
                Spacer()
            }
            .allowsHitTesting(false)
        }
        .rotationEffect(.degrees(rotationAngle))
        .shadow(color: .black.opacity(0.18), radius: 8, x: 0, y: 6)
        .confirmationDialog(
            "Delete this note?",
            isPresented: $showDeleteConfirm,
            titleVisibility: .visible
        ) {
            Button("Delete", role: .destructive) { onDelete() }
            Button("Cancel", role: .cancel) {}
        }
    }
}

private struct PinView: View {
    var color: Color = .yellow
    var body: some View {
        ZStack {
            Circle()
                .fill(color)
                .shadow(color: .black.opacity(0.25), radius: 2, x: 0, y: 1)
            Circle()
                .stroke(Color.white.opacity(0.6), lineWidth: 1)
                .padding(2)
        }
    }
}

private struct TapeView: View {
    var body: some View {
        Capsule()
            .fill(Color.white.opacity(0.35))
            .rotationEffect(.degrees(-8))
            .blendMode(.overlay)
            .shadow(color: .black.opacity(0.08), radius: 1, x: 0, y: 1)
    }
}

// MARK: - Preview

#Preview {
    NoteCardView(
        note: Note(
            text: "Interview at 3 P.M",
            background: .gradient(startHex: "#F7971E", endHex: "#FFD200", angle: 135)
        ),
        onDelete: {}
    )
    .frame(width: 220)
    .padding()
}
