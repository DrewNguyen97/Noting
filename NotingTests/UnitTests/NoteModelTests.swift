//
//  NoteModelTests.swift
//  NotingTests
//
//  Created by Dung Tan Nguyen on 1/4/26.
//

import XCTest
@testable import Noting

final class NoteModelTests: XCTestCase {

    // MARK: - Note init
    func test_note_defaultCreatedAt_isNow() {
        let before = Date()
        let note   = Note(text: "Test")
        let after  = Date()

        XCTAssertGreaterThanOrEqual(note.createdAt, before)
        XCTAssertLessThanOrEqual(note.createdAt, after)
    }

    func test_note_defaultId_isUnique() {
        let a = Note(text: "A")
        let b = Note(text: "B")
        XCTAssertNotEqual(a.id, b.id)
    }

    func test_note_customId_preserved() {
        let id   = UUID()
        let note = Note(id: id, text: "Custom")
        XCTAssertEqual(note.id, id)
    }

    func test_note_isSynced_defaultFalse() {
        let note = Note(text: "Test")
        XCTAssertFalse(note.isSynced)
    }

    func test_note_equality_basedOnId() {
        let id = UUID()
        let a  = Note(id: id, text: "Hello")
        let b  = Note(id: id, text: "World")   // same id, different text
        XCTAssertEqual(a, b)
    }

    // MARK: - NoteBackground serialisation
    func test_solidBackground_encodeDecode_roundtrip() {
        let bg = NoteBackground.solid(hex: "#FF5733")
        let encoded = bg.encoded()
        let decoded = NoteBackground.decoded(from: encoded)
        XCTAssertEqual(bg, decoded)
    }

    func test_gradientBackground_encodeDecode_roundtrip() {
        let bg = NoteBackground.gradient(startHex: "#F7971E", endHex: "#FFD200", angle: 135)
        let encoded = bg.encoded()
        let decoded = NoteBackground.decoded(from: encoded)
        XCTAssertEqual(bg, decoded)
    }

    func test_decodedFromEmptyString_returnsRandomBackground() {
        let bg = NoteBackground.decoded(from: "")
        // Should not crash and should return some valid background
        switch bg {
        case .solid, .gradient: break   // any is acceptable
        }
    }

    func test_decodedFromGarbageString_doesNotCrash() {
        let bg = NoteBackground.decoded(from: "not_valid_json{{{{")
        switch bg {
        case .solid, .gradient: break
        }
    }

    // MARK: - NoteBackground Firestore serialisation
    func test_solidBackground_firestoreRoundtrip() {
        let bg  = NoteBackground.solid(hex: "#CAFBFF")
        let dict = bg.firestoreDict
        let back = NoteBackground.from(firestoreDict: dict)
        XCTAssertEqual(bg, back)
    }

    func test_gradientBackground_firestoreRoundtrip() {
        let bg  = NoteBackground.gradient(startHex: "#A1C4FD", endHex: "#C2E9FB", angle: 180)
        let dict = bg.firestoreDict
        let back = NoteBackground.from(firestoreDict: dict)
        XCTAssertEqual(bg, back)
    }

    func test_firestoreDict_emptyDict_doesNotCrash() {
        let bg = NoteBackground.from(firestoreDict: [:])
        switch bg {
        case .solid, .gradient: break
        }
    }

    // MARK: - NoteBackground randomColor
    func test_randomColor_neverCrashes() {
        for _ in 0..<50 {
            let bg = NoteBackground.randomColor()
            switch bg {
            case .solid(let hex):
                XCTAssertTrue(hex.hasPrefix("#"), "Hex should start with #")
            case .gradient(let s, let e, let angle):
                XCTAssertTrue(s.hasPrefix("#"))
                XCTAssertTrue(e.hasPrefix("#"))
                XCTAssertGreaterThanOrEqual(angle, 0)
            }
        }
    }

    func test_randomColor_producesVariety() {
        // Generate 20 backgrounds — they shouldn't all be identical
        let bgs = (0..<20).map { _ in NoteBackground.randomColor() }
        let unique = Set(bgs)
        XCTAssertGreaterThan(unique.count, 1, "Random backgrounds should vary")
    }
}
