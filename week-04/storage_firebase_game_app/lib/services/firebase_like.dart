// MGD401 — Week 4, Lesson 81: Introduction to the Firebase.
//                Lesson 82: Firebase Authentication & Database.
//
// Firebase = Google's backend-as-a-service: Authentication (email/password,
// Google sign-in), Cloud Firestore (NoSQL document database), Storage,
// Hosting, Cloud Messaging. A real project needs a Firebase console
// project + google-services.json / GoogleService-Info.plist + the
// firebase_core / firebase_auth / cloud_firestore packages, and
// Firebase.initializeApp() before runApp — none of which exists in this
// practice VM, so this file mirrors the SAME API shape in memory:
//   FirebaseAuth.instance.createUserWithEmailAndPassword(...)
//   FirebaseAuth.instance.signInWithEmailAndPassword(...)
//   FirebaseFirestore.instance.collection('scores').add({...})
//   FirebaseFirestore.instance.collection('scores').get()
// Swapping to real Firebase later only changes these two classes;
// the UI code that calls them stays the same.

class AuthUser {
  const AuthUser({required this.uid, required this.email});
  final String uid;
  final String email;
}

class AuthException implements Exception {
  const AuthException(this.code, this.message);
  final String code;
  final String message;
  @override
  String toString() => 'AuthException($code): $message';
}

/// In-memory stand-in for Firebase Authentication (email/password).
class FakeFirebaseAuth {
  final Map<String, String> _passwordsByEmail = {};
  AuthUser? _currentUser;

  AuthUser? get currentUser => _currentUser;

  Future<AuthUser> createUserWithEmailAndPassword({
    required String email,
    required String password,
  }) async {
    _validate(email, password);
    if (_passwordsByEmail.containsKey(email)) {
      throw const AuthException(
          'email-already-in-use', 'An account already exists for this email.');
    }
    _passwordsByEmail[email] = password;
    return _currentUser = AuthUser(uid: 'uid-${email.hashCode}', email: email);
  }

  Future<AuthUser> signInWithEmailAndPassword({
    required String email,
    required String password,
  }) async {
    _validate(email, password);
    final stored = _passwordsByEmail[email];
    if (stored == null) {
      throw const AuthException(
          'user-not-found', 'No account found for this email.');
    }
    if (stored != password) {
      throw const AuthException(
          'wrong-password', 'The password is incorrect.');
    }
    return _currentUser = AuthUser(uid: 'uid-${email.hashCode}', email: email);
  }

  Future<void> signOut() async => _currentUser = null;

  void _validate(String email, String password) {
    if (!email.contains('@')) {
      throw const AuthException('invalid-email', 'Enter a valid email.');
    }
    if (password.length < 6) {
      throw const AuthException(
          'weak-password', 'Password must be at least 6 characters.');
    }
  }
}

class DocumentSnapshot {
  const DocumentSnapshot(this.id, this.data);
  final String id;
  final Map<String, dynamic> data;
}

/// In-memory stand-in for Cloud Firestore: collections of documents.
class FakeFirestore {
  final Map<String, List<DocumentSnapshot>> _collections = {};
  int _nextId = 1;

  CollectionReference collection(String name) =>
      CollectionReference._(this, name);
}

class CollectionReference {
  CollectionReference._(this._db, this._name);

  final FakeFirestore _db;
  final String _name;

  List<DocumentSnapshot> get _docs =>
      _db._collections.putIfAbsent(_name, () => []);

  /// Like Firestore .add() — auto-generated document id.
  Future<DocumentSnapshot> add(Map<String, dynamic> data) async {
    final doc = DocumentSnapshot('doc-${_db._nextId++}', Map.of(data));
    _docs.add(doc);
    return doc;
  }

  /// Like Firestore .get() — all documents in the collection.
  Future<List<DocumentSnapshot>> get() async => List.unmodifiable(_docs);

  Future<void> delete(String docId) async =>
      _docs.removeWhere((doc) => doc.id == docId);
}
