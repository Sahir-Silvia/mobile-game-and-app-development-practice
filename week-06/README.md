# Week 06 — Mobile Game and App Development

DigiSkills Batch-05, Week 6 (Exercise week). Lessons 92–97.
Progress: Batch 1 done 2 Jan 2027 — lessons 92–94 green on LMS (3/6).
Lessons 95–97 remaining (4 Jan batch).

## Batch 1 — Lessons 92–94 (2 Jan 2027)

- 92 Level 06 - 2D Player Controller
- 93 Level 06 - Game Objects with Physics using Rigidbody
- 94 Level 06 - Character Controller

### Practice: `level06_player_physics_app/`

The lessons are Unity topics; the practice rebuilds the same ideas in
Flutter/Dart:

- `lib/game/player_controller2d.dart` (L92) — input axis, move speed,
  facing flip, gravity, jump only while grounded.
- `lib/game/rigidbody2d.dart` (L93) — Rigidbody2D stand-in: mass, gravity
  scale, addForce (F = m·a), addImpulse, bounciness/restitution, kinematic
  bodies.
- `lib/game/character_controller2d.dart` (L94) — code-driven movement,
  collider sliding, isGrounded, stepOffset step climbing.
- `lib/main.dart` — player (character controller) plus bouncing rigidbody
  balls in one scene; Left/Right/Jump/Drop Ball controls.

Verified 2 Jan 2027: `flutter analyze` — No issues found. `flutter test` —
10/10 passed. No Unity project run in this environment (stated plainly).

Quiz/Exercise watch 2 Jan 2027: Quiz No.1 + Quiz No.2 submitted 10/10 in
both courses; Exercise No.1 submitted in both (due 2 Jan 2027); Exercise
No.2 not open/listed yet in either course.
