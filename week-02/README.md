# Week 02 – Widgets, Randomizer App & Page Navigation

- **Course:** Mobile Game and App Development
- **DigiSkills Module:** Week 2
- **Lesson Range:** 26–48
- **Status:** Completed

## Topics Covered

- main.dart, Pubspec.yaml, emulator & physical devices
- Stateless widgets: Text, Center, Container, Row, Column, Padding, SizedBox, Image, Icon, Button
- Scaffold, AppBar, Drawer, Floating Action Button, Bottom Navigation Bar
- Responsive UI, Product Page case study (Lessons 43–44)
- Stateful Widget, Randomizer App (Lessons 45–47), Page Navigation (Lesson 48)

## Practice Work

- Randomizer console logic (Lessons 46–47): `randomizer.dart` — `dart analyze`: No issues. Ran with real output.
- Randomizer App (Lessons 45–47): `randomizer_app/` — StatefulWidget, setState, history, total, Reset. `flutter analyze`: No issues. Widget test passed.
- Responsive Product Page (Lessons 42–44): `product_page/` — Scaffold, AppBar, Drawer, BottomNavigationBar, FAB, LayoutBuilder responsive. `flutter analyze`: No issues. Widget test passed.

## Note

- Flutter 3.50 deprecates `package:flutter/material.dart` (after v3.47.0-0.0.pre) — the apps use `package:material_ui/material_ui.dart` (verified by `flutter analyze` itself).
- The Flutter UI was NOT launched — no Android emulator, Chrome, or Linux toolchain in the VM. Verified by code + `flutter analyze` + widget tests only.
