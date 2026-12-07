# Login Page App

MGD401 Week 3, Lessons 54–58 — Login Page case study + ListView basics.

- **TextEditingController** (Lesson 54): email + password controllers.
- **Form validation** (Lesson 55): `Form` + `GlobalKey<FormState>`; validators
  reject an empty/bad email and a password shorter than 6 characters, with
  inline error messages.
- **Login Page case study** (Lessons 56–57): a valid login opens the
  Products page.
- **ListView basics** (Lesson 58): `ListView.builder` with 6 products
  (name + price); tapping a product shows a SnackBar ("Selected: ...").

## Verification

- `flutter analyze`: No issues found.
- `flutter test`: 5/5 widget tests passed.
- UI screenshot: `../login_page_app-ui.png` (web build, headed Chromium + SwiftShader).
