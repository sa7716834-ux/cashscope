class User {
  final int? id;
  final String username;
  final String email;
  final String passwordHash;
  final String role; // Admin, General User

  User({
    this.id,
    required this.username,
    required this.email,
    required this.passwordHash,
    required this.role,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'username': username,
      'email': email,
      'password_hash': passwordHash,
      'role': role,
    };
  }

  factory User.fromMap(Map<String, dynamic> map) {
    return User(
      id: map['id'],
      username: map['username'],
      email: map['email'],
      passwordHash: map['password_hash'],
      role: map['role'],
    );
  }
}