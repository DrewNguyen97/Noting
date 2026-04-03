//
//  Common.swift
//  Noting
//
//  Created by Dung Tan Nguyen on 30/3/26.
//

import Foundation
import SwiftUI

enum ScreenWidth {
    case compact
    case regular
    case wide

    // MARK: - Init from a concrete point value
    init(_ width: CGFloat) {
        switch width {
        case ..<400:   self = .compact
        case 400..<700: self = .regular
        default:        self = .wide
        }
    }

    // MARK: - Current device screen width
    static var current: ScreenWidth {
        let width = UIScreen.main.bounds.width
        return ScreenWidth(width)
    }

    // MARK: - Grid column count
    var columnCount: Int {
        switch self {
        case .compact: return 1
        case .regular: return 2
        case .wide:    return 3
        }
    }

    // MARK: - Helpers
    var isCompact: Bool { self == .compact }
    var isWide: Bool    { self == .wide }
}


enum NoteBackground: Equatable, Hashable, Codable {
    case solid(hex: String)
    case gradient(startHex: String, endHex: String, angle: Double)

    private static let solidPalette: [String] = [
        "#FFD6A5", "#FFADAD", "#CAFFBF", "#9BF6FF",
        "#A0C4FF", "#BDB2FF", "#FFC6FF", "#FDFFB6",
        "#E2CFEA", "#B5EAD7", "#FFDAC1", "#C7CEEA"
    ]

    private static let gradientPairs: [(String, String, Double)] = [
        ("#F7971E", "#FFD200", 135),
        ("#43C6AC", "#191654", 135),
        ("#ee9ca7", "#ffdde1", 180),
        ("#2193b0", "#6dd5ed", 135),
        ("#cc2b5e", "#753a88", 135),
        ("#56ab2f", "#a8e063", 135),
        ("#f7797d", "#FBD786", 160),
        ("#c94b4b", "#4b134f", 135)
    ]

    static func randomColor() -> NoteBackground {
        let useGradient = Int.random(in: 0...2) == 0
        if useGradient {
            let pair = gradientPairs.randomElement()!
            return .gradient(startHex: pair.0, endHex: pair.1, angle: pair.2)
        } else {
            return .solid(hex: solidPalette.randomElement()!)
        }
    }

    func encoded() -> String {
        let encoder = JSONEncoder()
        let data = try? encoder.encode(self)
        return String(data: data ?? Data(), encoding: .utf8) ?? ""
    }

    static func decoded(from string: String) -> NoteBackground {
        guard let data = string.data(using: .utf8) else { return .randomColor() }
        let decoder = JSONDecoder()
        return (try? decoder.decode(NoteBackground.self, from: data)) ?? .randomColor()
    }

    var firestoreDict: [String: Any] {
        switch self {
        case .solid(let hex):
            return ["type": "solid", "hex": hex]
        case .gradient(let start, let end, let angle):
            return ["type": "gradient", "startHex": start, "endHex": end, "angle": angle]
        }
    }

    static func from(firestoreDict dict: [String: Any]) -> NoteBackground {
        guard let type = dict["type"] as? String else { return .randomColor() }
        switch type {
        case "solid":
            let hex = dict["hex"] as? String ?? "#FFD6A5"
            return .solid(hex: hex)
        case "gradient":
            let start = dict["startHex"] as? String ?? "#F7971E"
            let end   = dict["endHex"]   as? String ?? "#FFD200"
            let angle = dict["angle"]    as? Double  ?? 135
            return .gradient(startHex: start, endHex: end, angle: angle)
        default:
            return .randomColor()
        }
    }
}
