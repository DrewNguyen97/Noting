//
//  RealmConfig.swift
//  Noting
//
//  Created by Dung Tan Nguyen on 31/3/26.
//

import Foundation
import RealmSwift

enum RealmStack {

    private static let schemaVersion: UInt64 = 1

    // MARK: - Configuration
    static var configuration: Realm.Configuration = {
        var config = Realm.Configuration(
            schemaVersion: schemaVersion,
            migrationBlock: { migration, oldVersion in
            
            }
        )
        // Store the file in the app's Documents directory (persists across restarts)
        config.fileURL = FileManager.default
            .urls(for: .documentDirectory, in: .userDomainMask)
            .first?
            .appendingPathComponent("notes.realm")

        return config
    }()

    // MARK: - Instance factory
    static func make() throws -> Realm {
        try Realm(configuration: configuration)
    }

    // MARK: - In-memory config (for unit tests / SwiftUI Previews)
    static var inMemoryConfiguration: Realm.Configuration {
        Realm.Configuration(inMemoryIdentifier: "Noting-Preview")
    }

    static func makeInMemory() throws -> Realm {
        try Realm(configuration: inMemoryConfiguration)
    }
}
