# Week 04 – Permissions & Image Picker

- **Course:** Mobile Game and App Development
- **DigiSkills Module:** Week 4 (Exercise week)
- **Lesson Range:** 69–83
- **Status:** In progress — Batch 1 (Lessons 69–73) complete, LMS Week 4 is 5/15

## Topics Covered

- **Batch 1 — Lessons 69–73** (LMS complete, verified green 16 Dec 2026):
  - Case Study: Creating a Products List App, Part 3 (Lesson 69)
  - Explained Permissions in Flutter (Lesson 70)
  - How to use Camera & Location Permission in Flutter (Lesson 71)
  - How to Access Images from Gallery in Flutter (Lesson 72)
  - How to Get Image from Camera in Flutter (Lesson 73)

## Practice

- **permissions_image_app/** — product-photo flow for the Products List App:
  - Runtime permission status + request for Camera, Location and Photos/Gallery (`permission_handler`), with the reason for each permission shown on screen; Android permissions declared in `AndroidManifest.xml` (CAMERA, ACCESS_FINE/COARSE_LOCATION, READ_MEDIA_IMAGES).
  - Pick a product image from the Gallery (`ImageSource.gallery`) or take one with the Camera (`ImageSource.camera`) via `image_picker`; the chosen image is previewed with its source label.
  - Permission is checked/requested before picking; a denied permission blocks the pick with an explanation instead of crashing.
  - Services are injectable, so widget tests run with fakes (no real camera/permission dialog in tests).
  - Verified 16 Dec 2026: `flutter analyze` — No issues found; `flutter test` — 6/6 passed.

## Remaining

- Batch 2 — Lessons 74–78 (18 Dec 2026)
- Batch 3 — Lessons 79–83 (20 Dec 2026) — Week 4 complete at 15/15
- Hands-on Exercise No. 01: listed in the Week 4 calendar but not open yet on the Assignments page (checked 16 Dec 2026: "No exercise exists for this course.")
