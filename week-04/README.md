# Week 04 – Permissions, Image Picker, REST API, Parsing, Shared Preferences, Firebase & Game

- **Course:** Mobile Game and App Development
- **DigiSkills Module:** Week 4 (Exercise week)
- **Lesson Range:** 69–83
- **Status:** COMPLETE — Batches 1–3 (Lessons 69–83) complete, LMS Week 4 is 15/15 (verified green 20 Dec 2026)

## Topics Covered

- **Batch 1 — Lessons 69–73** (LMS complete, verified green 16 Dec 2026):
  - Case Study: Creating a Products List App, Part 3 (Lesson 69)
  - Explained Permissions in Flutter (Lesson 70)
  - How to use Camera & Location Permission in Flutter (Lesson 71)
  - How to Access Images from Gallery in Flutter (Lesson 72)
  - How to Get Image from Camera in Flutter (Lesson 73)
- **Batch 2 — Lessons 74–78** (LMS complete, verified green 18 Dec 2026):
  - Case Study: How to Get the Images list from Camera? (Lesson 74)
  - What is Rest Api? (Lesson 75)
  - What is JSON? (Lesson 76)
  - How to Fetch Data from the Server? (Lesson 77)
  - What is Model Class? (Lesson 78)
- **Batch 3 — Lessons 79–83** (LMS complete, verified green 20 Dec 2026):
  - How to Parsing the Data? (Lesson 79)
  - Introduction to the Shared Preferences (Lesson 80)
  - Introduction to the Firebase (Lesson 81)
  - Firebase Authentication & Database (Lesson 82)
  - Introduction to the Game Development (Lesson 83)

## Practice

- **permissions_image_app/** — product-photo flow for the Products List App:
  - Runtime permission status + request for Camera, Location and Photos/Gallery (`permission_handler`), with the reason for each permission shown on screen; Android permissions declared in `AndroidManifest.xml` (CAMERA, ACCESS_FINE/COARSE_LOCATION, READ_MEDIA_IMAGES).
  - Pick a product image from the Gallery (`ImageSource.gallery`) or take one with the Camera (`ImageSource.camera`) via `image_picker`; the chosen image is previewed with its source label.
  - Permission is checked/requested before picking; a denied permission blocks the pick with an explanation instead of crashing.
  - Services are injectable, so widget tests run with fakes (no real camera/permission dialog in tests).
  - Verified 16 Dec 2026: `flutter analyze` — No issues found; `flutter test` — 6/6 passed.
- **rest_api_app/** — REST API products + captured-images list:
  - `Product` model class with `fromJson`/`toJson` (Lesson 78); `parseProductList` decodes a JSON array (Lesson 76).
  - `ProductApi` GETs `https://fakestoreapi.com/products?limit=5` via `http` with HTTP-200 check (Lessons 75, 77); fetcher injectable for tests.
  - UI: `FutureBuilder` loading/error/data list with refresh; captured camera-images list as chips (Lesson 74).
  - Verified 18 Dec 2026: `flutter analyze` — No issues found; `flutter test` — 7/7 passed.

- **storage_firebase_game_app/** — parsing + local storage + Firebase + mini game:
  - Nested JSON (user + address + posts) parsed into models with type checks (Lesson 79).
  - Shared Preferences: player name, dark-mode flag, game high score (Lesson 80).
  - Firebase Auth (sign up / sign in / sign out) + Firestore-style `scores` collection — in-memory mirror of the real Firebase API, since no Firebase project/config exists in this environment (Lessons 81–82; swap steps in the app README).
  - Tap Target mini game: Ticker game loop, score/misses/30s timer, moving target; high score saved via Shared Preferences (Lesson 83).
  - Verified 20 Dec 2026: `flutter analyze` — No issues found; `flutter test` — 10/10 passed.

## Remaining

- Hands-on Exercise No. 01: not open yet on the Assignments page (checked 20 Dec 2026: "No exercise exists for this course." in both courses; Quiz No. 1 submitted 10/10 in both).
