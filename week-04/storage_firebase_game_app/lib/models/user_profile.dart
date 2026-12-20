// MGD401 — Week 4, Lesson 79: How to Parsing the Data?
// Nested JSON parsing: a user object containing a nested address object
// and a list of post objects. Every field is type-checked so bad server
// data fails loudly instead of crashing later in the UI.

class Address {
  const Address({required this.city, required this.country});

  factory Address.fromJson(Map<String, dynamic> json) {
    return Address(
      city: _requireString(json, 'city'),
      country: _requireString(json, 'country'),
    );
  }

  final String city;
  final String country;

  Map<String, dynamic> toJson() => {'city': city, 'country': country};
}

class UserPost {
  const UserPost({required this.id, required this.title, required this.likes});

  factory UserPost.fromJson(Map<String, dynamic> json) {
    final likes = json['likes'];
    if (likes is! num) {
      throw FormatException('likes must be a number, got: $likes');
    }
    return UserPost(
      id: _requireInt(json, 'id'),
      title: _requireString(json, 'title'),
      // Server may send 42 or 42.0 — accept both, store int.
      likes: likes.toInt(),
    );
  }

  final int id;
  final String title;
  final int likes;

  Map<String, dynamic> toJson() => {'id': id, 'title': title, 'likes': likes};
}

class UserProfile {
  const UserProfile({
    required this.id,
    required this.name,
    required this.email,
    required this.address,
    required this.posts,
  });

  factory UserProfile.fromJson(Map<String, dynamic> json) {
    final address = json['address'];
    if (address is! Map<String, dynamic>) {
      throw FormatException('address must be an object, got: $address');
    }
    final posts = json['posts'];
    if (posts is! List) {
      throw FormatException('posts must be a list, got: $posts');
    }
    return UserProfile(
      id: _requireInt(json, 'id'),
      name: _requireString(json, 'name'),
      email: _requireString(json, 'email'),
      address: Address.fromJson(address),
      posts: posts
          .map((p) => UserPost.fromJson(p as Map<String, dynamic>))
          .toList(),
    );
  }

  final int id;
  final String name;
  final String email;
  final Address address;
  final List<UserPost> posts;

  int get totalLikes => posts.fold(0, (sum, post) => sum + post.likes);

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'email': email,
        'address': address.toJson(),
        'posts': posts.map((p) => p.toJson()).toList(),
      };
}

String _requireString(Map<String, dynamic> json, String key) {
  final value = json[key];
  if (value is! String) {
    throw FormatException('$key must be a string, got: $value');
  }
  return value;
}

int _requireInt(Map<String, dynamic> json, String key) {
  final value = json[key];
  if (value is! num) {
    throw FormatException('$key must be a number, got: $value');
  }
  return value.toInt();
}
