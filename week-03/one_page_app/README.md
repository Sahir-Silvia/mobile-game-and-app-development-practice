# One Page App

MGD401 Week 3, Lessons 49–53 — One Page App case study.

One small app demonstrating all four Batch 1 topics:

- **TextField + TextEditingController** (Lesson 53): name input on the home page.
- **Screen switching + data passing** (Lesson 49): `Navigator.push` opens a
  Details page with the typed name; an empty name shows "No name was sent."
- **AlertDialog** (Lesson 50): shows the typed name, closes on OK.
- **SnackBar** (Lesson 50): welcome message for the typed name.

## Verification

- `flutter analyze`: No issues found.
- `flutter test`: 5/5 widget tests passed.
- UI screenshot: `../one_page_app-ui.png` (web build, headed Chromium + SwiftShader).
