import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class AdminFacultyProvider extends ChangeNotifier {
  final _supabase = Supabase.instance.client;

  // --- FETCH PENDING FACULTY (Used by StreamBuilder in UI) ---
  // We don't store a list here because the UI uses a Stream for real-time updates.
  // This helper is just in case you need manual fetching elsewhere.
  Stream<List<Map<String, dynamic>>> fetchPendingFacultyStream() {
    return _supabase
        .from('faculty')
        .stream(primaryKey: ['faculty_id'])
        .eq('status', 'pending');
  }

  // --- APPROVE FACULTY ---
  Future<void> approveFaculty(String facultyId) async {
    try {
      await _supabase
          .from('faculty')
          .update({'status': 'approved'})
          .eq('faculty_id', facultyId);
      
      notifyListeners();
    } catch (e) {
      debugPrint("Error approving faculty: $e");
      rethrow;
    }
  }

  // --- REJECT FACULTY (Delete Logic) ---
  Future<void> rejectFaculty(String facultyId) async {
    try {
      // 1. DELETE ID CARD IMAGE
      // We assume the file is named "{facultyId}.jpg" based on registration logic.
      // We clean the ID first just like we did during upload.
      final String safeFilenameId = facultyId.replaceAll(RegExp(r'[^a-zA-Z0-9]'), '_');
      final String fileName = '${safeFilenameId}.jpg';

      try {
        await _supabase.storage.from('faculty_id_cards').remove([fileName]);
      } catch (e) {
        debugPrint("Warning: Could not delete image (might not exist): $e");
      }

      // 2. DELETE FROM DB
      // The Database Trigger 'on_faculty_delete' handles the Auth User deletion automatically.
      await _supabase.from('faculty').delete().eq('faculty_id', facultyId);

      notifyListeners();
    } catch (e) {
      debugPrint("Error rejecting faculty: $e");
      rethrow;
    }
  }
}