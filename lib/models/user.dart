// models/user.dart

class User {
  int? id;
  final String name;
  final String email;
  final String password;
  final String role; // 'user' or 'admin'
  final String? imageUrl; // NEW: Profile picture URL

  User({
    this.id,
    required this.name,
    required this.email,
    required this.password,
    this.role = 'user',
    this.imageUrl, // NEW
  });

  // Helper method for immutable updates
  User copyWith({
    int? id,
    String? name,
    String? email,
    String? password,
    String? role,
    String? imageUrl,
  }) {
    return User(
      id: id ?? this.id,
      name: name ?? this.name,
      email: email ?? this.email,
      password: password ?? this.password,
      role: role ?? this.role,
      imageUrl: imageUrl ?? this.imageUrl,
    );
  }

  // Convert a User object into a Map (for insertion/update into the database)
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'email': email,
      'password': password,
      'role': role,
      'image_url': imageUrl, // NEW
    };
  }

  // Convert a Map (from the database) into a User object
  factory User.fromMap(Map<String, dynamic> map) {
    return User(
      id: map['id'] as int?,
      name: map['name'] as String,
      email: map['email'] as String,
      password: map['password'] as String,
      role: map['role'] as String,
      imageUrl: map['image_url'] as String?, // NEW
    );
  }

  // Helper method to check the user role
  bool get isAdmin => role == 'admin';
}