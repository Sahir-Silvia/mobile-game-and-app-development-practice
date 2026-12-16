// Widget tests with fake services — no real permission dialog or
// camera exists in the test environment.
import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:permissions_image_app/main.dart';

class FakePermissionService implements PermissionService {
  FakePermissionService(this.result);

  PermissionStatus result;
  final List<AppPermission> requested = <AppPermission>[];

  @override
  Future<PermissionStatus> status(AppPermission permission) async => result;

  @override
  Future<PermissionStatus> request(AppPermission permission) async {
    requested.add(permission);
    return result;
  }
}

class FakeImagePickService implements ImagePickService {
  FakeImagePickService(this.bytes);

  final Uint8List? bytes;
  bool? lastFromCamera;

  @override
  Future<Uint8List?> pick({required bool fromCamera}) async {
    lastFromCamera = fromCamera;
    return bytes;
  }
}

// 1x1 transparent PNG.
final Uint8List tinyPng = base64Decode(
  'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAQAAAC1HAwCAAAAC0lEQVR42mP8Xw8AAwMCAO+ip1sAAAAASUVORK5CYII=',
);

Widget appWith(PermissionService p, ImagePickService i) =>
    PermissionsImageApp(permissionService: p, imagePickService: i);

void main() {
  testWidgets('shows permission list and empty image placeholder',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(800, 1800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(appWith(
      FakePermissionService(PermissionStatus.denied),
      FakeImagePickService(null),
    ));
    await tester.pumpAndSettle();

    expect(find.text('Permissions & Image Picker'), findsOneWidget);
    expect(find.text('No product image yet.\nPick one below.'), findsOneWidget);
    expect(find.text('Camera'), findsOneWidget);
    expect(find.text('Location'), findsOneWidget);
    expect(find.text('Photos / Gallery'), findsOneWidget);
    expect(find.textContaining('Status: denied'), findsNWidgets(3));
  });

  testWidgets('Request button asks for that permission and updates status',
      (WidgetTester tester) async {
    final FakePermissionService permissions =
        FakePermissionService(PermissionStatus.denied);
    await tester.pumpWidget(appWith(permissions, FakeImagePickService(null)));
    await tester.pumpAndSettle();

    permissions.result = PermissionStatus.granted;
    await tester.tap(find.text('Request').first);
    await tester.pumpAndSettle();

    expect(permissions.requested, <AppPermission>[AppPermission.camera]);
    expect(find.textContaining('Status: granted'), findsOneWidget);
    expect(find.text('Camera permission granted.'), findsOneWidget);
  });

  testWidgets('gallery pick shows image when photos permission granted',
      (WidgetTester tester) async {
    final FakeImagePickService picker = FakeImagePickService(tinyPng);
    await tester.pumpWidget(appWith(
      FakePermissionService(PermissionStatus.granted),
      picker,
    ));
    await tester.pumpAndSettle();

    await tester.tap(find.text('From Gallery'));
    await tester.pumpAndSettle();

    expect(picker.lastFromCamera, isFalse);
    expect(find.byType(Image), findsOneWidget);
    expect(find.text('Image source: Gallery'), findsOneWidget);
  });

  testWidgets('camera pick shows image when camera permission granted',
      (WidgetTester tester) async {
    final FakeImagePickService picker = FakeImagePickService(tinyPng);
    await tester.pumpWidget(appWith(
      FakePermissionService(PermissionStatus.granted),
      picker,
    ));
    await tester.pumpAndSettle();

    await tester.tap(find.text('From Camera'));
    await tester.pumpAndSettle();

    expect(picker.lastFromCamera, isTrue);
    expect(find.text('Image source: Camera'), findsOneWidget);
  });

  testWidgets('denied permission blocks picking and explains why',
      (WidgetTester tester) async {
    final FakeImagePickService picker = FakeImagePickService(tinyPng);
    await tester.pumpWidget(appWith(
      FakePermissionService(PermissionStatus.permanentlyDenied),
      picker,
    ));
    await tester.pumpAndSettle();

    await tester.tap(find.text('From Camera'));
    await tester.pumpAndSettle();

    expect(picker.lastFromCamera, isNull);
    expect(find.byType(Image), findsNothing);
    expect(
      find.textContaining('Camera permission is required first'),
      findsOneWidget,
    );
  });

  testWidgets('cancelling the picker keeps the placeholder',
      (WidgetTester tester) async {
    await tester.pumpWidget(appWith(
      FakePermissionService(PermissionStatus.granted),
      FakeImagePickService(null),
    ));
    await tester.pumpAndSettle();

    await tester.tap(find.text('From Gallery'));
    await tester.pumpAndSettle();

    expect(find.text('No image selected.'), findsOneWidget);
    expect(find.byType(Image), findsNothing);
  });
}
