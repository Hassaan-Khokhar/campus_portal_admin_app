
// --- Updated Model ---
enum ItemType { lost, found }
class AdminLostFoundItem {
  final String id, title, description, location, contactName, contactNumber;
  final DateTime date;
  final ItemType type;
  final List<String> images;

  AdminLostFoundItem({required this.id, required this.title, required this.description, required this.location, required this.contactName, required this.contactNumber, required this.date, required this.type, required this.images});
}