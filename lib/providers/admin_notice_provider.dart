import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class AdminNoticeProvider extends ChangeNotifier {
  final _supabase = Supabase.instance.client;

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  List<Notice> _notices = [];
  List<Notice> get notices => _notices;

  // --- FETCH NOTICES ---
  Future<void> fetchNotices() async {
    _isLoading = true;
    notifyListeners();

    try {
      final data = await _supabase
          .from('notices')
          .select()
          .order('date_posted', ascending: false);

      _notices = (data as List).map((e) => Notice.fromMap(e)).toList();
    } catch (e) {
      debugPrint("Error fetching notices: $e");
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // --- ADD NOTICE ---
  // --- ADD NOTICE (UPDATED) ---
  Future<String?> addNotice(Notice notice) async {
    try {
      // 1. Optimistic Update (Show locally immediately)
      _notices.insert(0, notice); 
      notifyListeners();

      // 2. Prepare Data
      final data = notice.toMap();
      data.remove('id'); // Let DB generate ID

      // 3. Send to Supabase AND Select returned row
      // We use .select() to get the real ID back instantly
      final response = await _supabase
          .from('notices')
          .insert(data)
          .select() // <--- CRITICAL: Returns the newly created row
          .single();
      
      // 4. Update the local model with the REAL ID from database
      final realNotice = Notice.fromMap(response);
      
      // Replace the temp item with the real item
      final tempIndex = _notices.indexOf(notice);
      if (tempIndex != -1) {
        _notices[tempIndex] = realNotice;
        notifyListeners();
      }
      
      return null; // Success
    } catch (e) {
      debugPrint("Error adding notice: $e");
      
      // Rollback on error
      _notices.remove(notice);
      notifyListeners();
      
      return e.toString();
    }
  }
  // --- UPDATE NOTICE ---
  Future<String?> updateNotice(Notice updatedNotice) async {
    final index = _notices.indexWhere((n) => n.id == updatedNotice.id);
    if (index == -1) return "Item not found locally";

    final oldNotice = _notices[index];

    try {
      // Optimistic Update
      _notices[index] = updatedNotice;
      notifyListeners();

      final data = updatedNotice.toMap();
      data.remove('id'); // Don't update the primary key

      await _supabase
          .from('notices')
          .update(data)
          .eq('id', updatedNotice.id);
      
      return null; // Success
    } catch (e) {
      debugPrint("Error updating notice: $e");
      // Rollback
      _notices[index] = oldNotice;
      notifyListeners();
      return e.toString();
    }
  }

  // --- DELETE NOTICE ---
  Future<void> deleteNotice(String id) async {
    final index = _notices.indexWhere((n) => n.id == id);
    if (index == -1) return;

    final deletedNotice = _notices[index];

    try {
      // Optimistic Update
      _notices.removeAt(index);
      notifyListeners();

      await _supabase.from('notices').delete().eq('id', id);
    } catch (e) {
      debugPrint("Error deleting notice: $e");
      // Rollback
      _notices.insert(index, deletedNotice);
      notifyListeners();
    }
  }
}

// --- SHARED MODEL ---
enum NoticeType { scholarship, holiday, academic, alert, general }

class Notice {
  final String id;
  final String title;
  final String description;
  final DateTime datePosted;
  final DateTime? deadline;
  final NoticeType type;
  final bool isFacultyOnly;

  Notice({
    required this.id,
    required this.title,
    required this.description,
    required this.datePosted,
    this.deadline,
    required this.type,
    this.isFacultyOnly = false,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'date_posted': datePosted.toIso8601String(),
      'deadline': deadline?.toIso8601String(),
      'type': type.toString().split('.').last,
      'is_faculty_only': isFacultyOnly,
    };
  }

  factory Notice.fromMap(Map<String, dynamic> map) {
    return Notice(
      id: map['id'] ?? '',
      title: map['title'] ?? '',
      description: map['description'] ?? '',
      datePosted: DateTime.tryParse(map['date_posted'].toString()) ?? DateTime.now(),
      deadline: map['deadline'] != null ? DateTime.tryParse(map['deadline'].toString()) : null,
      type: _parseType(map['type']),
      isFacultyOnly: map['is_faculty_only'] ?? false,
    );
  }

  static NoticeType _parseType(String? typeStr) {
    if (typeStr == null) return NoticeType.general;
    try {
      return NoticeType.values.firstWhere((e) => e.toString().split('.').last == typeStr);
    } catch (e) {
      return NoticeType.general;
    }
  }
}