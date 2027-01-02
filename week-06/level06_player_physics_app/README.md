# Level 06 Player Physics App

Mobile Game and App Development — Week 6, Batch 1 (Lessons 92–94), DigiSkills Batch-05.

The Week 6 lessons are Unity game-development topics. This Flutter practice
rebuilds the same three ideas in Dart so the concepts are practised hands-on:

- **Lesson 92 — Level 06 - 2D Player Controller**
  `lib/game/player_controller2d.dart` — horizontal input axis (-1..1),
  move speed, facing flip, gravity accumulation, jump only while grounded.
- **Lesson 93 — Level 06 - Game Objects with Physics using Rigidbody**
  `lib/game/rigidbody2d.dart` — a `Rigidbody2D` stand-in: mass, gravity
  scale, `addForce` (F = m·a), `addImpulse` (divided by mass), bounciness
  (restitution) off the ground, kinematic bodies that ignore physics.
- **Lesson 94 — Level 06 - Character Controller**
  `lib/game/character_controller2d.dart` — code-driven movement that slides
  along colliders, reports `isGrounded`, and climbs low steps up to
  `stepOffset` instead of being blocked (Unity's Step Offset idea).

`lib/main.dart` puts both movement models side by side: the purple player is
moved by the character controller (Left / Right / Jump buttons, low step and
floating platform included), while the orange balls are rigidbodies falling
and bouncing under gravity (Drop Ball button).

## Verified 2 Jan 2027

- `flutter analyze` — No issues found.
- `flutter test` — 10/10 passed (gravity acceleration, bounce vs rest,
  impulse/mass, kinematic body, force F/m, landing + grounded, wall block,
  step-offset climb vs tall block, input movement + facing flip,
  jump-only-when-grounded + landing, widget flow with Drop Ball).

Note: this is a Dart/Flutter recreation of the Unity concepts for practice;
no Unity project was run in this environment.
