//
//  ScreenWidthTests.swift
//  NotingTests
//
//  Created by Dung Tan Nguyen on 1/4/26.
//

import XCTest
@testable import Noting

final class ScreenWidthTests: XCTestCase {

    // MARK: - Classification

    func test_compact_belowThreshold() {
        XCTAssertEqual(ScreenWidth(375), .compact)   // normal iPhone
        XCTAssertEqual(ScreenWidth(390), .compact)   // iPhone Pro
        XCTAssertEqual(ScreenWidth(399), .compact)   // just below boundary
    }

    func test_regular_atBoundary() {
        XCTAssertEqual(ScreenWidth(400), .regular)   // exactly at lower bound
        XCTAssertEqual(ScreenWidth(440), .regular)   // iPhone Plus/Pro Max
        XCTAssertEqual(ScreenWidth(600), .regular)
        XCTAssertEqual(ScreenWidth(699), .regular)   // just below upper bound
    }

    func test_wide_atAndAboveThreshold() {
        XCTAssertEqual(ScreenWidth(700), .wide)   // exactly at lower bound
        XCTAssertEqual(ScreenWidth(768), .wide)      // iPad mini portrait
        XCTAssertEqual(ScreenWidth(820), .wide)      // iPad 10th gen
        XCTAssertEqual(ScreenWidth(1024), .wide)     // iPad Pro 13"
        XCTAssertEqual(ScreenWidth(1366), .wide)     // iPad Pro 15"
    }

    // MARK: - Column count
    func test_compact_returns1Column() {
        XCTAssertEqual(ScreenWidth.compact.columnCount, 1)
    }

    func test_regular_returns2Columns() {
        XCTAssertEqual(ScreenWidth.regular.columnCount, 2)
    }

    func test_wide_returns3Columns() {
        XCTAssertEqual(ScreenWidth.wide.columnCount, 3)
    }

    func test_columnCount_neverExceeds3() {
        let widths: [CGFloat] = [320, 375, 430, 500, 680, 768, 820, 1024, 1366]
        for w in widths {
            XCTAssertLessThanOrEqual(ScreenWidth(w).columnCount, 3,
                "Width \(w) gave more than 3 columns")
        }
    }

    func test_columnCount_neverBelow1() {
        let widths: [CGFloat] = [320, 375, 430, 500, 768, 1024]
        for w in widths {
            XCTAssertGreaterThanOrEqual(ScreenWidth(w).columnCount, 1)
        }
    }

    // MARK: - Helpers
    func test_isCompact_trueForCompact() {
        XCTAssertTrue(ScreenWidth(375).isCompact)
        XCTAssertFalse(ScreenWidth(768).isCompact)
    }

    func test_isWide_trueForWide() {
        XCTAssertTrue(ScreenWidth(768).isWide)
        XCTAssertFalse(ScreenWidth(375).isWide)
    }

    // MARK: - Requirement mappin
    func test_requirement_iPhoneSE_1col() {
        XCTAssertEqual(ScreenWidth(375).columnCount, 1)
    }

    func test_requirement_iPhoneProMax_2col() {
        XCTAssertEqual(ScreenWidth(430).columnCount, 2)
    }

    func test_requirement_iPadMini_3col() {
        XCTAssertEqual(ScreenWidth(744).columnCount, 3)
    }

    func test_requirement_iPadPro_3col() {
        XCTAssertEqual(ScreenWidth(1024).columnCount, 3)
    }
}
