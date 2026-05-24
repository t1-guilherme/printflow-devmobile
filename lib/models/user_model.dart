class UserModel {
  final String uid;
  final String name;
  final String email;
  final String department;

  UserModel({
    required this.uid,
    required this.name,
    required this.email,
    required this.department,
  });

  Map<String, dynamic> toMap() {
    return {
      'uid': uid,
      'name': name,
      'email': email,
      'department': department,
    };
  }

  factory UserModel.fromMap(Map<String, dynamic> map) {
    return UserModel(
      uid: map['uid'] ?? '',
      name: map['name'] ?? '',
      email: map['email'] ?? '',
      department: map['department'] ?? 'Setor não definido',
    );
  }
}
