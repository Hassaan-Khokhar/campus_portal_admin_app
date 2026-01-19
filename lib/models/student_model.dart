
// --- Model (Updated for Supabase) ---
class Student {
  final String? uid; // Database UUID (Hidden from UI, used for Logic)
  final String id; // Registration ID (Visible)
  final String name;
  final String dept;
  final String email;
  final String image;

  Student({
    this.uid,
    required this.id,
    required this.name,
    required this.dept,
    required this.email,
    required this.image,
  });

  // Map from DB
  factory Student.fromMap(Map<String, dynamic> map) {
    return Student(
      uid: map['id'], // 'id' column in DB is UUID
      id: map['reg_id'] ?? '', // 'reg_id' column in DB is Student ID
      name: map['full_name'] ?? 'Unknown',
      dept: map['department'] ?? '',
      email: map['email'] ?? '',
      image: map['id_card_url'] ?? "assets/images/placeholder_profile.png",
    );
  }

  // Map to DB
  Map<String, dynamic> toMapAndDropUid() {
    return {
      'reg_id': id,
      'full_name': name,
      'department': dept,
      'email': email,
      'id_card_url': image,
    };
  }
}
