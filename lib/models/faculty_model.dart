
// --- Model ---
class FacultyMember {
  final String? authId; // Database UUID (Hidden from UI, used for Logic)
  final String id; // Faculty ID (Visible)
  final String name;
  final String designation;
  final String dept;
  final String? pfpUrl; // Added PFP URL
  final String idCardUrl; // Renamed from image
  final String email;

  FacultyMember({
    this.authId,
    required this.id,
    required this.name,
    required this.designation,
    required this.dept,
    this.pfpUrl,
    required this.idCardUrl,
    required this.email,
  });

  factory FacultyMember.fromMap(Map<String, dynamic> map) {
    return FacultyMember(
      authId: map['id'],
      id: map['faculty_id'] ?? '',
      name: map['full_name'] ?? 'Unknown',
      designation: map['designation'] ?? 'Faculty',
      dept: map['department'] ?? '',
      pfpUrl: map['pfp_url'],
      idCardUrl: map['id_card_url'] ?? "assets/images/placeholder_profile.png",
      email: map['email'] ?? '',
    );
  }

  Map<String, dynamic> toMapAndDropAuthId() {
    return {
      'faculty_id': id,
      'full_name': name,
      'designation': designation,
      'department': dept,
      'pfp_url': pfpUrl,
      'id_card_url': idCardUrl,
      'email': email,
    };
  }
}