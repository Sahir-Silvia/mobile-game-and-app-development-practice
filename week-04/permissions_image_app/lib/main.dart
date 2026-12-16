// MGD401 — Week 4, Lessons 69-73.
// L69: Products List App case study Part 3 (product photo attach flow).
// L70: Permissions in Flutter explained (why, runtime vs install-time).
// L71: Camera & Location permission (permission_handler).
// L72: Access images from Gallery (image_picker, ImageSource.gallery).
// L73: Get image from Camera (image_picker, ImageSource.camera).
//
// Services are injectable so widget tests use fakes — the real
// permission dialog / camera only exist on a physical device.

import 'dart:typed_data';

import 'package:image_picker/image_picker.dart';
import 'package:material_ui/material_ui.dart';
import 'package:permission_handler/permission_handler.dart';

enum AppPermission { camera, location, photos }

extension AppPermissionInfo on AppPermission {
  String get label => switch (this) {
        AppPermission.camera => 'Camera',
        AppPermission.location => 'Location',
        AppPermission.photos => 'Photos / Gallery',
      };

  String get reason => switch (this) {
        AppPermission.camera =>
          'Needed to take a product photo with the camera (Lesson 73).',
        AppPermission.location =>
          'Needed to tag where a product photo was taken (Lesson 71).',
        AppPermission.photos =>
          'Needed to pick a product image from the gallery (Lesson 72).',
      };

  IconData get icon => switch (this) {
        AppPermission.camera => Icons.camera_alt,
        AppPermission.location => Icons.location_on,
        AppPermission.photos => Icons.photo_library,
      };
}

abstract class PermissionService {
  Future<PermissionStatus> status(AppPermission permission);
  Future<PermissionStatus> request(AppPermission permission);
}

class RealPermissionService implements PermissionService {
  Permission _toPlugin(AppPermission permission) => switch (permission) {
        AppPermission.camera => Permission.camera,
        AppPermission.location => Permission.locationWhenInUse,
        AppPermission.photos => Permission.photos,
      };

  @override
  Future<PermissionStatus> status(AppPermission permission) =>
      _toPlugin(permission).status;

  @override
  Future<PermissionStatus> request(AppPermission permission) =>
      _toPlugin(permission).request();
}

abstract class ImagePickService {
  /// Returns image bytes, or null when the user cancels.
  Future<Uint8List?> pick({required bool fromCamera});
}

class RealImagePickService implements ImagePickService {
  RealImagePickService([ImagePicker? picker])
      : _picker = picker ?? ImagePicker();

  final ImagePicker _picker;

  @override
  Future<Uint8List?> pick({required bool fromCamera}) async {
    final XFile? file = await _picker.pickImage(
      source: fromCamera ? ImageSource.camera : ImageSource.gallery,
      maxWidth: 1200,
      imageQuality: 85,
    );
    return file?.readAsBytes();
  }
}

void main() => runApp(const PermissionsImageApp());

class PermissionsImageApp extends StatelessWidget {
  const PermissionsImageApp({
    super.key,
    this.permissionService,
    this.imagePickService,
  });

  final PermissionService? permissionService;
  final ImagePickService? imagePickService;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Permissions & Image Picker — MGD401 Week 4',
      theme: ThemeData(colorSchemeSeed: Colors.teal, useMaterial3: true),
      home: HomePage(
        permissionService: permissionService ?? RealPermissionService(),
        imagePickService: imagePickService ?? RealImagePickService(),
      ),
    );
  }
}

class HomePage extends StatefulWidget {
  const HomePage({
    super.key,
    required this.permissionService,
    required this.imagePickService,
  });

  final PermissionService permissionService;
  final ImagePickService imagePickService;

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final Map<AppPermission, PermissionStatus> _statuses =
      <AppPermission, PermissionStatus>{};
  Uint8List? _imageBytes;
  String? _imageSourceLabel;

  @override
  void initState() {
    super.initState();
    _refreshStatuses();
  }

  Future<void> _refreshStatuses() async {
    for (final AppPermission p in AppPermission.values) {
      final PermissionStatus s = await widget.permissionService.status(p);
      if (!mounted) return;
      setState(() => _statuses[p] = s);
    }
  }

  Future<void> _request(AppPermission permission) async {
    final PermissionStatus s =
        await widget.permissionService.request(permission);
    if (!mounted) return;
    setState(() => _statuses[permission] = s);
    _showMessage(
      s.isGranted
          ? '${permission.label} permission granted.'
          : '${permission.label} permission not granted (${s.name}).',
    );
  }

  Future<void> _pickImage({required bool fromCamera}) async {
    final AppPermission needed =
        fromCamera ? AppPermission.camera : AppPermission.photos;
    PermissionStatus s = await widget.permissionService.status(needed);
    if (!s.isGranted) {
      s = await widget.permissionService.request(needed);
      if (!mounted) return;
      setState(() => _statuses[needed] = s);
    }
    if (!s.isGranted) {
      _showMessage(
        '${needed.label} permission is required first. '
        'Enable it in Settings if it was permanently denied.',
      );
      return;
    }
    final Uint8List? bytes =
        await widget.imagePickService.pick(fromCamera: fromCamera);
    if (!mounted) return;
    if (bytes == null) {
      _showMessage('No image selected.');
      return;
    }
    setState(() {
      _imageBytes = bytes;
      _imageSourceLabel = fromCamera ? 'Camera' : 'Gallery';
    });
  }

  void _showMessage(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Permissions & Image Picker')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: <Widget>[
          const Text(
            'Product photo (Products List App Part 3)',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 12),
          Container(
            height: 220,
            decoration: BoxDecoration(
              border: Border.all(color: Colors.teal),
              borderRadius: BorderRadius.circular(12),
            ),
            child: _imageBytes == null
                ? const Center(
                    child: Text('No product image yet.\nPick one below.'),
                  )
                : ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: Image.memory(_imageBytes!, fit: BoxFit.cover),
                  ),
          ),
          if (_imageSourceLabel != null) ...<Widget>[
            const SizedBox(height: 8),
            Text('Image source: $_imageSourceLabel'),
          ],
          const SizedBox(height: 12),
          Row(
            children: <Widget>[
              Expanded(
                child: FilledButton.icon(
                  onPressed: () => _pickImage(fromCamera: false),
                  icon: const Icon(Icons.photo_library),
                  label: const Text('From Gallery'),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: FilledButton.icon(
                  onPressed: () => _pickImage(fromCamera: true),
                  icon: const Icon(Icons.camera_alt),
                  label: const Text('From Camera'),
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),
          const Text(
            'App permissions',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 4),
          const Text(
            'Android asks for dangerous permissions at runtime, only when '
            'the feature is used — never all at app start (Lesson 70).',
          ),
          const SizedBox(height: 12),
          for (final AppPermission p in AppPermission.values)
            Card(
              child: ListTile(
                leading: Icon(p.icon),
                title: Text(p.label),
                subtitle: Text(
                  '${p.reason}\nStatus: ${_statuses[p]?.name ?? 'checking…'}',
                ),
                isThreeLine: true,
                trailing: TextButton(
                  onPressed: () => _request(p),
                  child: const Text('Request'),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
