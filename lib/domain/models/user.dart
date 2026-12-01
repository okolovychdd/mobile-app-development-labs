/// Користувач застосунку. Незмінна модель (усі поля `final`).
class User {
  const User({required this.id, required this.name, required this.email});

  factory User.fromJson(Map<String, Object?> json) {
    return User(
      id: json['id']! as String,
      name: json['name']! as String,
      email: json['email']! as String,
    );
  }

  final String id;
  final String name;
  final String email;

  User copyWith({String? name, String? email}) {
    return User(id: id, name: name ?? this.name, email: email ?? this.email);
  }

  Map<String, Object?> toJson() => <String, Object?>{
    'id': id,
    'name': name,
    'email': email,
  };

  @override
  bool operator ==(Object other) =>
      other is User &&
      other.id == id &&
      other.name == name &&
      other.email == email;

  @override
  int get hashCode => Object.hash(id, name, email);

  @override
  String toString() => 'User($id, $name, $email)';
}
