# Storage, Firebase & Game App — MGD401 Week 4, Lessons 79–83

Practice for DigiSkills Batch-05, Mobile Game and App Development,
Week 4 Batch 3 (20 Dec 2026).

| Lesson | Topic | Practice in this app |
|---|---|---|
| 79 | How to Parsing the Data? | Nested JSON (user + address + posts list) parsed into models with type checks — `lib/models/user_profile.dart`, `lib/services/parsing_service.dart`, Parse tab |
| 80 | Introduction to the Shared Preferences | Player name, dark-mode flag and game high score saved on device via `shared_preferences` — `lib/services/prefs_service.dart`, Prefs tab |
| 81 | Introduction to the Firebase | Firebase concepts (Auth, Firestore, Storage, Hosting, Messaging) documented in `lib/services/firebase_like.dart` |
| 82 | Firebase Authentication & Database | Email/password sign up / sign in / sign out + Firestore-style `scores` collection (add/get/delete) — Firebase tab |
| 83 | Introduction to the Game Development | Tap Target mini game: Ticker game loop, score/misses/timer, moving target — `lib/game/game_engine.dart`, Game tab |

## Firebase note (honest limit)

A real Firebase backend needs a Firebase console project,
`google-services.json` / `GoogleService-Info.plist`, the
`firebase_core` / `firebase_auth` / `cloud_firestore` packages and
`Firebase.initializeApp()` — none of that exists in this practice
environment. So `FakeFirebaseAuth` and `FakeFirestore` mirror the exact
Firebase API shape in memory (`createUserWithEmailAndPassword`,
`signInWithEmailAndPassword`, `collection('scores').add/get`). Swapping
to real Firebase later only changes those two classes; the UI stays.

## Verify

```
flutter analyze   # No issues found
flutter test      # unit + widget tests
```
