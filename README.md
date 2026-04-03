# NotesApp — Complete iOS App (Swift + SwiftUI + Realm + Firestore)

## Requirements Checklist

| # | Requirement | Implementation |
|---|---|---|
| 1 | Responsive layout (1/2/3 cols) | `LazyVGrid` |
| 2 | Add notes | `AddNoteView` sheet → `NoteViewModel.addNote()` |
| 3 | Delete notes | Delete button on card → `NoteViewModel.deleteNote()` |
| 4 | Sort by date | Sort `Menu` → `@Published var sortBy` |
| 5 | Search | `SearchBar` → Combine debounce 300ms → Realm filter |
| 6 | Infinite scroll | `.onAppear` on last card → `loadMoreIfNeeded()` |
| 7 | Random app background | `AppBackgroundView` — new random gradient + blobs per session |
| 8 | Date stamp on cards | `DateFormatter` in `NoteCardView` footer |
| 9 | State persists after restart | Realm local database in Documents directory |
| 10 | Firestore sync (plus) | `FirestoreNoteRepository` — local-first + real-time listener |


## Architecture

```
NoteListView
    └── NoteViewModel (@MainActor, ObservableObject)
            └── NoteRepositoryProtocol
                    ├── RealmNoteRepository  (local, always)
                    └── FirestoreNoteRepository
                            ├── RealmNoteRepository (local cache)
                            └── Firestore (real-time mirror)
```

Key decisions:
- **Local-first**: reads/writes hit Realm first → instant UI, works offline
- **Protocol-driven**: ViewModel never imports Realm or Firebase directly
- **Cursor pagination**: `afterDate` cursor avoids drift on concurrent inserts
- **Combine debounce**: search waits 300ms after last keystroke
- **`@MainActor` ViewModel**: all `@Published` changes safe on main thread

---
