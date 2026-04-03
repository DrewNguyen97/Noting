//
//  SortByTests.swift
//  NotingTests
//
//  Created by Dung Tan Nguyen on 1/4/26.
//

import XCTest
@testable import Noting

final class SortByTests: XCTestCase {

    func test_allCases_hasTwoCases() {
        XCTAssertEqual(SortBy.allCases.count, 2)
    }

    func test_rawValues_areUserFacingStrings() {
        XCTAssertEqual(SortBy.newest.rawValue, "Newest first")
        XCTAssertEqual(SortBy.oldest.rawValue, "Oldest first")
    }

    func test_id_equalsRawValue() {
        XCTAssertEqual(SortBy.newest.id, SortBy.newest.rawValue)
        XCTAssertEqual(SortBy.oldest.id, SortBy.oldest.rawValue)
    }
}
