// --- ADMIN USER MODEL ---
class AdminUser {
  final String id;
  final String name;
  final String designation;
  final String email;
  final String role;
  final String? pfpUrl;
  final String? authId;

  AdminUser({
    required this.id,
    required this.name,
    required this.designation,
    required this.email,
    required this.role,
    this.pfpUrl,
    this.authId,
  });
  

  factory AdminUser.fromJson(Map<String, dynamic> json) {
    return AdminUser(
      id: json['id']?.toString() ?? '',
      name: json['name'] ?? '',
      designation: json['designation'] ?? '',
      email: json['email'] ?? '',
      role: json['role'] ?? 'Moderator',
      pfpUrl: json['pfp_url'],
      authId: json['auth_id'],
    );
  }

  // NEW: Helper getter to check if user is Super Admin
  bool get isSuperAdmin => role == 'Super Admin';

  Map<String, dynamic> toJson() {
    return {
      // NOTE: We don't send 'id' because your database generates it automatically
      'name': name,
      'designation': designation,
      'email': email,
      'role': role,
      'pfp_url': pfpUrl,
    };
  }
}
