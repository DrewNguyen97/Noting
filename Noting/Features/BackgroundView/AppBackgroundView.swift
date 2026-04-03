//
//  AppBackgroundView.swift
//  Noting
//
//  Created by Dung Tan Nguyen on 30/3/26.
//

import SwiftUI

struct AppBackgroundView: View {

    @State private var config = AppBackgroundConfig.random()

    var body: some View {
        LinearGradient(
            colors: config.gradientColors,
            startPoint: config.startPoint,
            endPoint: config.endPoint
        )
        .ignoresSafeArea()
    }
}

// MARK: - Config

private struct AppBackgroundConfig {
    let gradientColors: [Color]
    let startPoint: UnitPoint
    let endPoint: UnitPoint

    static func random() -> AppBackgroundConfig {
        let palettes: [[Color]] = [
            [Color(hex: "#e0c3fc"), Color(hex: "#8ec5fc")],
            [Color(hex: "#ffecd2"), Color(hex: "#fcb69f")],
            [Color(hex: "#a1c4fd"), Color(hex: "#c2e9fb")],
            [Color(hex: "#d4fc79"), Color(hex: "#96e6a1")],
            [Color(hex: "#fbc2eb"), Color(hex: "#a6c1ee")],
            [Color(hex: "#ffeaa7"), Color(hex: "#dfe6e9")],
            [Color(hex: "#fd79a8"), Color(hex: "#e17055").opacity(0.6)],
            [Color(hex: "#00b09b").opacity(0.5), Color(hex: "#96c93d").opacity(0.5)]
        ]
        let starts: [UnitPoint] = [.topLeading, .top, .topTrailing, .leading]
        let ends:   [UnitPoint] = [.bottomTrailing, .bottom, .bottomLeading, .trailing]

        let chosen = palettes.randomElement()!
        let startIdx = Int.random(in: 0..<starts.count)

        return AppBackgroundConfig(
            gradientColors: chosen,
            startPoint: starts[startIdx],
            endPoint: ends[startIdx]
        )
    }
}

#Preview {
    AppBackgroundView()
}
