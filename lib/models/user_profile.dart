class UserProfile {
  final String id;
  final String? email;
  final String? name;

  UserProfile({required this.id, this.email, this.name});

  factory UserProfile.fromMap(Map<String, dynamic> m) {
    return UserProfile(
      id: m['id'].toString(),
      email: m['email']?.toString(),
      name: m['name']?.toString(),
    );
  }
}
