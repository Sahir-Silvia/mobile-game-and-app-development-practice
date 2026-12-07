# Week 03 – One Page App, Login Page & ListView

- **Course:** Mobile Game and App Development
- **DigiSkills Module:** Week 3
- **Lesson Range:** 49–68
- **Status:** Completed — MGD401 Week 3 is 20/20 in the LMS

## Topics Covered

- **Batch 1 — Lessons 49–53** (LMS complete, verified green 2 Dec 2026):
  - Screen switching & sending data between screens (Lesson 49)
  - Alert Dialogs & SnackBar (Lesson 50)
  - One Page App case study, Parts 1–2 (Lessons 51–52)
  - TextField in Flutter (Lesson 53)
- **Batch 2 — Lessons 54–58** (LMS complete, verified green 2 Dec 2026):
  - TextEditingController (Lesson 54)
  - Form Validation (Lesson 55)
  - Login Page case study, Parts 1–2 (Lessons 56–57)
  - ListView basics (Lesson 58)
- **Batch 3 — Lessons 59–63** (LMS complete, verified green 3 Dec 2026):
  - ListView builder (Lesson 59)
  - Dummy products data (Lesson 60)
  - Single Product UI design (Lesson 61)
  - GridView (Lesson 62)
  - Navigation to a single product page (Lesson 63)
- **Batch 4 — Lessons 64–68** (LMS complete, verified green 7 Dec 2026):
  - Tween & Scale animation (Lesson 64)
  - Page Transitions (Lesson 65)
  - Lottie animation (Lesson 66)
  - Products List App case study, Parts 1–2 (Lessons 67–68)

## Practice Work

- **One Page App — Batch 1 (Lessons 49–53):** `one_page_app/` — one small app
  demonstrating all four topics: a TextField with a TextEditingController
  (name input), `Navigator.push` to a Details page passing the typed name
  (empty name shows "No name was sent."), an AlertDialog showing the name,
  and a SnackBar welcome message. `flutter analyze`: No issues.
  Widget tests: 5/5 passed (layout, navigation + data passing, empty name,
  dialog show/close, SnackBar). UI screenshot: `one_page_app-ui.png`.
- **Login Page App — Batch 2 (Lessons 54–58):** `login_page_app/` — a login
  form (`Form` + `GlobalKey<FormState>`) with email/password
  TextFormFields backed by TextEditingControllers; validators reject an
  empty/bad email and a password shorter than 6 characters with inline error
  messages; a valid login opens a Products page built with
  `ListView.builder` (6 products with name + price), and tapping a product
  shows a SnackBar ("Selected: ..."). `flutter analyze`: No issues.
  Widget tests: 5/5 passed (layout, empty-submit errors, bad email/short
  password rejected, valid login opens ListView, product tap SnackBar).
  UI screenshot: `login_page_app-ui.png`.
- **Products List App — Batch 3 (Lessons 59–63):** `products_list_app/` —
  a catalogue from a dummy data model (`Product` class + 6 products with
  name, price, description, icon); the Products screen shows the same
  products as a `ListView.builder` or a 2-column `GridView.builder`,
  switched by an AppBar toggle button; tapping a product navigates with
  `Navigator.push`, passing the product, to a Single Product detail
  page (name, price, description, Add to Cart SnackBar).
  `flutter analyze`: No issues. Widget tests: 7/7 passed (list renders
  all 6, toggle to grid, grid renders all 6, toggle back to list,
  list tap opens the right detail page, grid tap opens the right
  detail page, Add to Cart SnackBar). UI screenshot:
  `products_list_app-ui.png`.
- **Products List App — Batch 4 (Lessons 64–68):** `products_list_app/`
  extended in place (same app, no new folder): (1) `ScaleIn` widget —
  Tween<double> 0.8→1.0 + Curves.easeOutBack via TweenAnimationBuilder,
  staggered per index with an Interval curve, wrapping every list row
  and grid card; (2) `productDetailRoute()` — a PageRouteBuilder with
  SlideTransition (from the right) + FadeTransition (300 ms) replacing
  the plain MaterialPageRoute; (3) Lottie — `lottie: ^3.8.2`,
  `assets/success.json` (thumbs-up animation) shown on the detail page
  after Add to Cart, alongside the SnackBar. `flutter analyze`:
  No issues. Widget tests: **11/11 passed** (7 Batch 3 tests + 4 new:
  rows scale in, grid cards scale in, custom slide+fade route, Lottie
  on Add to Cart). UI screenshot:
  `products_list_app-animations-ui.png`.

## Notes

- Flutter 3.50 deprecates `package:flutter/material.dart` — both apps use
  `package:material_ui/material_ui.dart` (pub dependency `material_ui: ^1.1.0`),
  same as the Week 2 apps.
- UI verified with the laptop-free method: `flutter build web --release
  --no-web-resources-cdn` + Python http.server + Playwright Chromium headed
  under Xvfb:98 with SwiftShader flags. Screenshots show the home/login
  screens; button behaviour is proven by the widget tests (automated clicks
  do not reach the Flutter web engine here).
- Test lesson (Batch 2): a SnackBar shown on the login page stays queued
  behind a second SnackBar — the first attempt at the product-tap test
  failed because only one SnackBar shows at a time. The login success
  SnackBar was removed (SnackBar is already demonstrated in one_page_app);
  the test then passed. Do not assert on a SnackBar that is queued behind
  another one.
- Test lessons (Batch 4): a `Future.delayed` stagger inside `initState`
  leaves pending timers that fail widget tests — the stagger is now
  timer-free, built into the TweenAnimationBuilder with an Interval
  curve. GridView.builder only keeps on-screen cards in the tree (4 in
  the test viewport), so the grid scale-in test asserts on the cards
  that are built, not on all 6 at once.
- Lottie source (Batch 4): LottieFiles download did not work — the site
  loads but its asset JSON URLs are not exposed in the server-rendered
  HTML and the API endpoints 404. The animation
  (`assets/success.json`, thumbs-up) comes from the `lottie` package's
  own example assets on GitHub (xvrh/lottie-flutter
  `example/assets/14595-thumbs-up.json`), verified as valid Lottie JSON
  (v5.1.16, 6 layers) before use.
- Xvfb:98 dies on VM restarts — if the screenshot step fails with
  "Missing X server", restart it with
  `nohup Xvfb :98 -screen 0 1280x800x24` and check `/tmp/.X11-unix/`
  for the X98 socket before retrying.
