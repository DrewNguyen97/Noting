//
//  NoteBackground.swift
//  Noting
//
//  Created by Dung Tan Nguyen on 30/3/26.
//

import SwiftUI

extension NoteBackground {

    @ViewBuilder
    func backgroundView() -> some View {
        switch self {
        case .solid(let hex):
            Color(hex: hex)

        case .gradient(let startHex, let endHex, let angle):
            LinearGradient(
                colors: [Color(hex: startHex), Color(hex: endHex)],
                startPoint: .init(angle: angle),
                endPoint:   .init(angle: angle + 180)
            )
        }
    }

    var foregroundColor: Color {
        switch self {
        case .solid(let hex):
            return Color(hex: hex).isDark ? .white : Color(.label)
        case .gradient(let startHex, _, _):
            return Color(hex: startHex).isDark ? .white : Color(.label)
        }
    }
}

private extension UnitPoint {
    init(angle degrees: Double) {
        let radians = degrees * .pi / 180
        self.init(
            x: 0.5 + 0.5 * cos(radians),
            y: 0.5 + 0.5 * sin(radians)
        )
    }
}

extension Color {
    init(hex: String) {
        var h = hex.trimmingCharacters(in: .whitespacesAndNewlines)
        if h.hasPrefix("#") { h = String(h.dropFirst()) }

        let scanner = Scanner(string: h)
        var rgb: UInt64 = 0
        scanner.scanHexInt64(&rgb)

        let r = Double((rgb >> 16) & 0xFF) / 255
        let g = Double((rgb >>  8) & 0xFF) / 255
        let b = Double( rgb        & 0xFF) / 255
        self.init(red: r, green: g, blue: b)
    }

    /// Rough luminance check — true when the color is dark enough to need white text.
    var isDark: Bool {
        var r: CGFloat = 0, g: CGFloat = 0, b: CGFloat = 0, a: CGFloat = 0
        UIColor(self).getRed(&r, green: &g, blue: &b, alpha: &a)
        // Standard luminance formula
        let luminance = 0.299 * r + 0.587 * g + 0.114 * b
        return luminance < 0.5
    }
}
