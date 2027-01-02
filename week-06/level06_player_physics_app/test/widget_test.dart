import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:level06_player_physics_app/game/character_controller2d.dart';
import 'package:level06_player_physics_app/game/player_controller2d.dart';
import 'package:level06_player_physics_app/game/rigidbody2d.dart';
import 'package:level06_player_physics_app/game/vec2.dart';
import 'package:level06_player_physics_app/main.dart';

const ground = Rect2D(0, 260, 400, 40);

PlayerController2D makePlayer({Vec2 start = const Vec2(40, 216)}) {
  return PlayerController2D(controller: CharacterController2D(position: start));
}

void settle(
  PlayerController2D player, [
  List<Rect2D> colliders = const [ground],
]) {
  for (var i = 0; i < 120; i++) {
    player.update(1 / 60, colliders);
  }
}

void main() {
  group('Lesson 93 - Rigidbody2D physics', () {
    test('gravity accelerates a falling body', () {
      final ball = RigidBody2D(position: const Vec2(100, 40));
      ball.step(0.25, gravity: 900, groundY: 260);
      expect(ball.velocity.y, 225);
      expect(ball.position.y, greaterThan(40));
    });

    test('bouncy body reflects off the ground, dead body rests', () {
      final bouncy = RigidBody2D(
        position: const Vec2(100, 240),
        velocity: const Vec2(0, 300),
        bounciness: 0.5,
      );
      bouncy.step(0.1, gravity: 0, groundY: 260);
      expect(bouncy.position.y, 260 - bouncy.radius);
      expect(bouncy.velocity.y, -150);

      final dead = RigidBody2D(
        position: const Vec2(100, 240),
        velocity: const Vec2(0, 300),
      );
      dead.step(0.1, gravity: 0, groundY: 260);
      expect(dead.velocity.y, 0);
      expect(dead.isRestingOnGround, isTrue);
    });

    test('impulse is divided by mass; kinematic body ignores physics', () {
      final heavy = RigidBody2D(position: Vec2.zero, mass: 4);
      heavy.addImpulse(const Vec2(0, -400));
      expect(heavy.velocity.y, -100);

      final kinematic = RigidBody2D(
        position: const Vec2(10, 10),
        isKinematic: true,
      );
      kinematic.addImpulse(const Vec2(0, -400));
      kinematic.step(1, gravity: 900, groundY: 260);
      expect(kinematic.position.y, 10);
      expect(kinematic.velocity.y, 0);
    });

    test('addForce accelerates by F/m over the step', () {
      final body = RigidBody2D(position: Vec2.zero, mass: 2);
      body.addForce(const Vec2(200, 0));
      body.step(0.5, gravity: 0, groundY: 10000);
      expect(body.velocity.x, 50);
    });
  });

  group('Lesson 94 - CharacterController2D', () {
    test('falls, lands on the ground and reports grounded', () {
      final controller = CharacterController2D(position: const Vec2(40, 100));
      for (var i = 0; i < 60; i++) {
        controller.move(const Vec2(0, 8), const [ground]);
      }
      expect(controller.bounds.bottom, 260);
      expect(controller.isGrounded, isTrue);
    });

    test('a tall wall blocks horizontal movement', () {
      const wall = Rect2D(150, 160, 20, 100);
      final controller = CharacterController2D(position: const Vec2(40, 216));
      for (var i = 0; i < 60; i++) {
        controller.move(const Vec2(5, 1), const [ground, wall]);
      }
      expect(controller.bounds.right, 150);
    });

    test('stepOffset climbs a low step but not a tall block', () {
      const step = Rect2D(120, 250, 60, 10);
      final climber = CharacterController2D(position: const Vec2(40, 216));
      for (var i = 0; i < 25; i++) {
        climber.move(const Vec2(5, 1), const [ground, step]);
      }
      expect(climber.position.x, greaterThan(120));
      expect(climber.bounds.bottom, 250);

      const block = Rect2D(120, 230, 60, 30);
      final blocked = CharacterController2D(position: const Vec2(40, 216));
      for (var i = 0; i < 40; i++) {
        blocked.move(const Vec2(5, 1), const [ground, block]);
      }
      expect(blocked.bounds.right, 120);
    });
  });

  group('Lesson 92 - PlayerController2D', () {
    test('input moves the player and flips facing', () {
      final player = makePlayer();
      settle(player);
      final startX = player.controller.position.x;
      player.setInput(1);
      for (var i = 0; i < 30; i++) {
        player.update(1 / 60, const [ground]);
      }
      expect(player.controller.position.x, greaterThan(startX + 80));
      expect(player.facing, 1);

      player.setInput(-1);
      player.update(1 / 60, const [ground]);
      expect(player.facing, -1);
    });

    test('jump only works while grounded, then gravity lands the player', () {
      final player = makePlayer(start: const Vec2(40, 60));
      expect(player.jump(), isFalse); // still falling, not grounded

      settle(player);
      expect(player.isGrounded, isTrue);
      final groundY = player.controller.position.y;
      expect(player.jump(), isTrue);

      var rose = false;
      for (var i = 0; i < 180; i++) {
        player.update(1 / 60, const [ground]);
        if (player.controller.position.y < groundY - 40) rose = true;
      }
      expect(rose, isTrue);
      expect(player.controller.position.y, groundY);
      expect(player.isGrounded, isTrue);
    });
  });

  testWidgets('game page shows status, controls and drops balls', (
    tester,
  ) async {
    await tester.pumpWidget(const Level06App());
    await tester.pump(const Duration(milliseconds: 100));

    expect(find.text('Level 06 — Player & Physics'), findsOneWidget);
    expect(find.text('Jump'), findsOneWidget);
    expect(find.text('Drop Ball'), findsOneWidget);

    await tester.ensureVisible(find.text('Drop Ball'));
    await tester.pump();
    await tester.tap(find.text('Drop Ball'));
    await tester.pump(const Duration(milliseconds: 100));
    final status = tester.widget<Text>(find.byKey(const Key('statusText')));
    expect(status.data, contains('Balls (rigidbodies): 2'));
  });
}
