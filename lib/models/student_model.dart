
// --- Model (Updated for Supabase) ---
class Student {
  final String? uid; // Database UUID (Hidden from UI, used for Logic)
  final String id; // Registration ID (Visible)
  final String name;
  final String dept;
  final String email;
  final String? pfpUrl; // Added PFP URL
  final String idCardUrl; // Renamed from image

  Student({
    this.uid,
    required this.id,
    required this.name,
    required this.dept,
    required this.email,
    this.pfpUrl,
    required this.idCardUrl,
  });

  // Map from DB
  factory Student.fromMap(Map<String, dynamic> map) {
    return Student(
      uid: map['id'], // 'id' column in DB is UUID
      id: map['reg_id'] ?? '', // 'reg_id' column in DB is Student ID
      name: map['full_name'] ?? 'Unknown',
      dept: map['department'] ?? '',
      email: map['email'] ?? '',
      pfpUrl: map['pfp_url'], // Map PFP
      idCardUrl: map['id_card_url'] ?? "assets/images/placeholder_profile.png",
    );
  }

  // Map to DB
  Map<String, dynamic> toMapAndDropUid() {
    return {
      'reg_id': id,
      'full_name': name,
      'department': dept,
      'email': email,
      'pfp_url': pfpUrl,
      'id_card_url': idCardUrl,
    };
  }
}
