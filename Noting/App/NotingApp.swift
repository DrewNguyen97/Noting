//
//  NotingApp.swift
//  Noting
//
//  Created by Dung Tan Nguyen on 30/3/26.
//

import SwiftUI
import FirebaseCore

@main
struct NotingApp: App {
    
    @StateObject private var viewModel = NoteViewModel(
        repository: RepositoryFactory.makeNoteRepository()
    )

    init() {
        FirebaseApp.configure()
        if FirebaseApp.app() != nil {
            Log.info("✅ Firebase connected: \(FirebaseApp.app()!.name)")
        } else {
            Log.error("❌ Firebase NOT connected")
        }
    }

    var body: some Scene {
        WindowGroup {
            NoteListView()
                .environmentObject(viewModel)
        }
    }
}
