
// --- Model ---
class FacultyMember {
  final String id;
  final String name;
  final String designation;
  final String dept;
  final String image;
  final String email; // Added Email Field

  FacultyMember({
    required this.id,
    required this.name,
    required this.designation,
    required this.dept,
    required this.image,
    required this.email,
  });
}