// MGD401 Week 4 Lessons 79-83 — unit + widget tests.
import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:storage_firebase_game_app/game/game_engine.dart';
import 'package:storage_firebase_game_app/main.dart';
import 'package:storage_firebase_game_app/services/firebase_like.dart';
import 'package:storage_firebase_game_app/services/parsing_service.dart';
import 'package:storage_firebase_game_app/services/prefs_service.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('L79 parsing', () {
    test('nested JSON parses into models', () {
      final user = parseUserProfile(sampleUserJson);
      expect(user.name, 'Emmanueil James');
      expect(user.address.city, 'Faisalabad');
      expect(user.posts.length, 3);
      expect(user.posts[1].likes, 17); // 17.0 accepted as int
      expect(user.totalLikes, 67);
    });

    test('bad data throws FormatException', () {
      expect(() => parseUserProfile('{"id": "x"}'), throwsFormatException);
      expect(() => parseUserProfile('[1,2]'), throwsFormatException);
    });

    test('round-trip toJson -> parse keeps values', () {
      final user = parseUserProfile(sampleUserJson);
      final again = parseUserProfiles('[${_encode(user.toJson())}]');
      expect(again.single.email, user.email);
      expect(again.single.totalLikes, user.totalLikes);
    });
  });

  group('L80 shared preferences', () {
    test('player name, dark mode and high score persist', () async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await PrefsService.load();
      await prefs.setPlayerName('Sir');
      await prefs.setDarkMode(true);
      expect(await prefs.saveScoreIfHigh(12), isTrue);
      expect(await prefs.saveScoreIfHigh(5), isFalse); // lower, not saved

      final reloaded = await PrefsService.load();
      expect(reloaded.playerName, 'Sir');
      expect(reloaded.darkMode, isTrue);
      expect(reloaded.highScore, 12);
    });
  });

  group('L81-82 firebase auth + database (in-memory mirror)', () {
    test('sign up, sign out, sign in, wrong password rejected', () async {
      final auth = FakeFirebaseAuth();
      final user = await auth.createUserWithEmailAndPassword(
          email: 'a@b.com', password: 'secret1');
      expect(auth.currentUser?.email, 'a@b.com');
      expect(user.uid, isNotEmpty);
      await auth.signOut();
      expect(auth.currentUser, isNull);
      await expectLater(
        auth.signInWithEmailAndPassword(
            email: 'a@b.com', password: 'wrong-pass'),
        throwsA(isA<AuthException>()
            .having((e) => e.code, 'code', 'wrong-password')),
      );
      await auth.signInWithEmailAndPassword(
          email: 'a@b.com', password: 'secret1');
      expect(auth.currentUser?.email, 'a@b.com');
    });

    test('duplicate sign-up and weak password rejected', () async {
      final auth = FakeFirebaseAuth();
      await auth.createUserWithEmailAndPassword(
          email: 'a@b.com', password: 'secret1');
      await expectLater(
        auth.createUserWithEmailAndPassword(
            email: 'a@b.com', password: 'secret1'),
        throwsA(isA<AuthException>()
            .having((e) => e.code, 'code', 'email-already-in-use')),
      );
      await expectLater(
        auth.createUserWithEmailAndPassword(
            email: 'c@d.com', password: '123'),
        throwsA(isA<AuthException>()
            .having((e) => e.code, 'code', 'weak-password')),
      );
    });

    test('firestore-style collection add/get/delete', () async {
      final db = FakeFirestore();
      await db.collection('scores').add({'player': 'Sir', 'score': 12});
      final second =
          await db.collection('scores').add({'player': 'Guest', 'score': 3});
      var docs = await db.collection('scores').get();
      expect(docs.length, 2);
      expect(docs.first.data['player'], 'Sir');
      await db.collection('scores').delete(second.id);
      docs = await db.collection('scores').get();
      expect(docs.length, 1);
    });
  });

  group('L83 game engine', () {
    test('hit scores, miss counts, target stays in bounds', () {
      final engine = TapTargetEngine(random: Random(42), roundSeconds: 30);
      engine.start();
      expect(engine.tap(engine.targetX, engine.targetY), isTrue);
      expect(engine.score, 1);
      // Far corner opposite the target is a miss (target is inset).
      final farX = engine.targetX < 0.5 ? 0.99 : 0.01;
      final farY = engine.targetY < 0.5 ? 0.99 : 0.01;
      expect(engine.tap(farX, farY), isFalse);
      expect(engine.misses, 1);
      expect(engine.targetX, inInclusiveRange(0, 1));
      expect(engine.targetY, inInclusiveRange(0, 1));
    });

    test('update counts down and ends the round', () {
      final engine = TapTargetEngine(random: Random(1), roundSeconds: 5);
      engine.start();
      engine.update(2);
      expect(engine.timeLeft, 3);
      expect(engine.isRunning, isTrue);
      engine.update(10);
      expect(engine.timeLeft, 0);
      expect(engine.isRunning, isFalse);
      expect(engine.tap(engine.targetX, engine.targetY), isFalse);
    });
  });

  testWidgets('app shows Parse tab, Prefs save and Game start',
      (tester) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await PrefsService.load();
    await tester.pumpWidget(StorageFirebaseGameApp(prefs: prefs));
    await tester.pumpAndSettle();

    // Parse tab (L79)
    expect(find.textContaining('Emmanueil James'), findsOneWidget);
    expect(find.textContaining('Total likes: 67'), findsOneWidget);

    // Prefs tab (L80)
    await tester.tap(find.text('Prefs'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).first, 'Sir');
    await tester.tap(find.text('Save name'));
    await tester.pumpAndSettle();
    expect(find.text('Saved: Sir'), findsOneWidget);
    expect(prefs.playerName, 'Sir');

    // Firebase tab (L81-82): sign up through the UI
    await tester.tap(find.text('Firebase'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).at(0), 'a@b.com');
    await tester.enterText(find.byType(TextField).at(1), 'secret1');
    await tester.tap(find.text('Sign up'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Signed in as a@b.com'), findsOneWidget);

    // Game tab (L83): start and tap the target
    await tester.tap(find.text('Game'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Start game'));
    await tester.pump();
    expect(find.textContaining('Score: 0'), findsOneWidget);
    await tester.tap(find.byKey(const Key('target')));
    await tester.pump();
    expect(find.textContaining('Score: 1'), findsOneWidget);
  });
}

String _encode(Map<String, dynamic> json) {
  // Minimal JSON encode for the round-trip test (avoids dart:convert here
  // only to keep the test focused; values are simple).
  final posts = (json['posts'] as List)
      .map((p) =>
          '{"id":${p['id']},"title":"${p['title']}","likes":${p['likes']}}')
      .join(',');
  final address = json['address'] as Map<String, dynamic>;
  return '{"id":${json['id']},"name":"${json['name']}",'
      '"email":"${json['email']}",'
      '"address":{"city":"${address['city']}",'
      '"country":"${address['country']}"},"posts":[$posts]}';
}
