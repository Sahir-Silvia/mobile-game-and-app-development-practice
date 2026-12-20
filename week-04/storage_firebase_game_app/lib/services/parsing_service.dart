// MGD401 — Week 4, Lesson 79: How to Parsing the Data?
// Parses a raw JSON string (as received from a REST API) into models.
import 'dart:convert';

import '../models/user_profile.dart';

/// Sample payload shaped like a real API response (nested object + list).
const sampleUserJson = '''
{
  "id": 1,
  "name": "Emmanueil James",
  "email": "emmanueiljames@gmail.com",
  "address": { "city": "Faisalabad", "country": "Pakistan" },
  "posts": [
    { "id": 101, "title": "Learning Flutter", "likes": 42 },
    { "id": 102, "title": "REST API practice", "likes": 17.0 },
    { "id": 103, "title": "First mini game", "likes": 8 }
  ]
}
''';

/// Decode + parse one user. Throws [FormatException] on bad data.
UserProfile parseUserProfile(String rawJson) {
  final decoded = jsonDecode(rawJson);
  if (decoded is! Map<String, dynamic>) {
    throw const FormatException('Top level must be a JSON object');
  }
  return UserProfile.fromJson(decoded);
}

/// Parse a JSON array of users.
List<UserProfile> parseUserProfiles(String rawJson) {
  final decoded = jsonDecode(rawJson);
  if (decoded is! List) {
    throw const FormatException('Top level must be a JSON array');
  }
  return decoded
      .map((item) => UserProfile.fromJson(item as Map<String, dynamic>))
      .toList();
}
