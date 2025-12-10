class UserModel {
  final String id;
  final String email;
  final String name;
  final String studentId;
  final bool isAdmin;
  final String? photoUrl;

  UserModel({
    required this.id,
    required this.email,
    required this.name,
    required this.studentId,
    this.isAdmin = false,
    this.photoUrl,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'email': email,
      'name': name,
      'studentId': studentId,
      'isAdmin': isAdmin,
      'photoUrl': photoUrl,
    };
  }

  factory UserModel.fromMap(Map<String, dynamic> map, String id) {
    return UserModel(
      id: id,
      email: map['email'] ?? '',
      name: map['name'] ?? '',
      studentId: map['studentId'] ?? '',
      isAdmin: map['isAdmin'] ?? false,
      photoUrl: map['photoUrl'],
    );
  }
}
