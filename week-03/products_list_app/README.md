# Products List App — MGD401 Week 3, Batches 3–4 (Lessons 59–68)

- **Course:** Mobile Game and App Development
- **DigiSkills Module:** Week 3, Batches 3–4
- **Lesson Range:** 59–68
- **Status:** Completed — MGD401 Week 3 is 20/20 in the LMS

## Topics Covered

- ListView.builder (Lesson 59)
- Dummy products data (Lesson 60)
- Single Product UI design (Lesson 61)
- GridView (Lesson 62)
- Navigation to a single product page (Lesson 63)
- Tween & Scale animation (Lesson 64)
- Page Transitions (Lesson 65)
- Lottie animation (Lesson 66)
- Products List App case study, Parts 1–2 (Lessons 67–68)

## What the App Does

A products catalogue built from a dummy data model — 6 products, each
with a name, price, description and icon (`Product` class +
`dummyProducts` list in `lib/main.dart`).

- **Products screen:** shows the same products either as a
  `ListView.builder` (rows with icon, name, price) or as a 2-column
  `GridView.builder` (cards with icon, name, price). The AppBar toggle
  button switches between the two views.
- **Tapping a product** navigates to a Single Product detail page,
  passing the tapped product — the detail page shows its name, price
  and description, plus an "Add to Cart" button that shows a SnackBar
  and plays a Lottie thumbs-up animation.
- **Batch 4 additions (Lessons 64–66):** every product row/card scales
  in with a Tween (0.8→1.0, ease-out-back, staggered per index) via a
  `ScaleIn` widget; navigation uses a custom slide+fade transition
  (`productDetailRoute()`, PageRouteBuilder, 300 ms); the Lottie
  animation (`lottie: ^3.8.2`, `assets/success.json`) plays on the
  detail page after Add to Cart.

## Verification

- `flutter analyze`: **No issues found.**
- Widget tests: **11/11 passed** — the 7 Batch 3 tests (list view
  renders all 6 products; toggle switches to grid view; grid view
  renders all 6 products; toggle switches back to list; tapping a
  product in list view opens its detail page with the right
  name/price/description; tapping a product in grid view opens its
  detail page; Add to Cart shows a SnackBar) plus 4 Batch 4 tests
  (product rows scale in with a Tween; grid cards scale in with a
  Tween; tapping a product uses the custom slide+fade transition;
  Add to Cart plays the Lottie success animation).
- UI screenshots: `../products_list_app-ui.png` (Batch 3, list view) and
  `../products_list_app-animations-ui.png` (Batch 4, list view at full
  size after the scale-in settled). Tap/navigation behaviour is proven
  by the widget tests — automated clicks do not reach the Flutter web
  engine here.

## Notes

- Flutter 3.50 deprecates `package:flutter/material.dart` — this app
  uses `package:material_ui/material_ui.dart` (pub dependency
  `material_ui: ^1.1.0`), same as the Week 2 and Week 3 apps.
- Test note: after a `Navigator.push` the list page stays in the widget
  tree under the detail page, so product names/prices on the detail
  page are asserted with finds scoped to `ProductDetailPage`
  (`find.descendant`), not bare `find.text`.
- Test note (Batch 4): a `Future.delayed` stagger inside `initState`
  leaves pending timers that fail widget tests — the stagger is
  timer-free, built into the TweenAnimationBuilder with an Interval
  curve. GridView.builder only keeps on-screen cards in the tree, so
  the grid scale-in test asserts on the cards that are built, not on
  all 6 at once.
- Lottie source (Batch 4): the animation comes from the `lottie`
  package's own example assets on GitHub (xvrh/lottie-flutter
  `example/assets/14595-thumbs-up.json`), verified as valid Lottie JSON
  before use — the LottieFiles download did not work (asset JSON URLs
  are not exposed in its server-rendered pages and its API endpoints
  404).
