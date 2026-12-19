class AdminProfile {
  AdminProfile({
    required this.id,
    required this.email,
    required this.isAdmin,
  });

  factory AdminProfile.fromJson(Map<String, dynamic> json) {
    return AdminProfile(
      id: json['id'] as String,
      email: json['email'] as String,
      isAdmin: json['is_admin'] as bool,
    );
  }

  final String id;
  final String email;
  final bool isAdmin;
}
