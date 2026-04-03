//
//  Logging.swift
//  Noting
//
//  Created by Dung Tan Nguyen on 30/3/26.
//

import Foundation
import Realm
import FirebaseFirestore

enum Log {
    static func info(_ message: String) {
        #if DEBUG
        print("ℹ️ \(message)")
        #endif
    }

    static func error(_ message: String) {
        #if DEBUG
        print("⛔️ \(message)")
        #endif
    }
}
