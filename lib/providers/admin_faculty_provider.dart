import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/faculty_model.dart';
import '../supabaseconfig.dart';

class AdminFacultyProvider extends ChangeNotifier {
  final _supabase = Supabase.instance.client;

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  List<FacultyMember> _facultyList = [];
  List<FacultyMember> get facultyList => _facultyList;

  // --- FETCH FACULTY ---
  Future<void> fetchFaculty() async {
    _isLoading = true;
    notifyListeners();
    try {
      final data = await _supabase.from('faculty').select().order('created_at', ascending: false);
      _facultyList = (data as List).map((e) => FacultyMember.fromMap(e)).toList();
    } catch (e) {
      debugPrint("Error fetching faculty: $e");
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // --- ADD FACULTY ---
  Future<bool> addFaculty(FacultyMember faculty) async {
    try {
      final tempClient = SupabaseClient(
        SupabaseConfig.url,
        SupabaseConfig.annonKey,
        authOptions: AuthClientOptions(
          authFlowType: AuthFlowType.pkce,
          pkceAsyncStorage: MockStorageFaculty(), 
        ),
      );

      final authResponse = await tempClient.auth.signUp(
        email: faculty.email,
        password: faculty.id, // Default password is ID
        data: {
          'role': 'faculty',
          'full_name': faculty.name
        },
      );

      if (authResponse.user == null) throw "Email already taken or sign up failed.";

      final String newAuthId = authResponse.user!.id;

      final dataToInsert = faculty.toMapAndDropAuthId();
      dataToInsert['id'] = newAuthId;
      dataToInsert['status'] = 'approved';

      await _supabase.from('faculty').insert(dataToInsert);
      
      try {
        await _supabase.auth.resetPasswordForEmail(faculty.email);
      } catch (e) {
        debugPrint("Notice: Password reset email not sent (requires config). Default password is ID.");
      }

      await fetchFaculty();
      return true;
    } catch (e) {
      debugPrint("Error adding faculty: $e");
      return false;
    }
  }

  // --- UPDATE FACULTY ---
  Future<bool> updateFaculty(FacultyMember updatedFaculty, String originalId) async {
    final index = _facultyList.indexWhere((f) => f.id == originalId);
    if (index == -1) return false;

    final oldData = _facultyList[index];
    try {
      _facultyList[index] = updatedFaculty;
      notifyListeners();

      await _supabase
          .from('faculty')
          .update(updatedFaculty.toMapAndDropAuthId())
          .eq('faculty_id', originalId);

      return true;
    } catch (e) {
      debugPrint("Error updating faculty: $e");
      _facultyList[index] = oldData;
      notifyListeners();
      return false;
    }
  }

  // --- DELETE FACULTY ---
  Future<bool> deleteFaculty(String facultyId) async {
    try {
      final facultyMember = _facultyList.firstWhere((f) => f.id == facultyId);
      final authId = facultyMember.authId;

      final safeFacultyId = facultyId.replaceAll(RegExp(r'[^a-zA-Z0-9]'), '_');
      
      // Delete ID Card
      try {
        await _supabase.storage.from('faculty_id_cards').remove(['$safeFacultyId.jpg']);
      } catch (e) { debugPrint("Could not delete ID card: $e"); }

      // Delete PFP
      if (authId != null) {
        try {
          await _supabase.storage.from('faculty_pfp').remove(['$authId.jpg']);
        } catch (e) { debugPrint("Could not delete PFP: $e"); }
      }

      // Delete Timetable rows (if any exist)
      try {
         await _supabase.from('faculty_timetable').delete().eq('faculty_id', authId ?? '');
      } catch(e) { debugPrint("Could not delete timetable rows: $e"); }

      // Trigger deletes Auth user and Faculty row
      await _supabase.from('faculty').delete().eq('faculty_id', facultyId);
      
      _facultyList.removeWhere((f) => f.id == facultyId);
      notifyListeners();
      return true;
    } catch (e) {
      debugPrint("Error deleting faculty: $e");
      return false;
    }
  }

  // Existing Stream methods
  Stream<List<Map<String, dynamic>>> fetchPendingFacultyStream() {
    return _supabase.from('faculty').stream(primaryKey: ['faculty_id']).eq('status', 'pending');
  }

  Future<void> approveFaculty(String facultyId) async {
    try {
      await _supabase.from('faculty').update({'status': 'approved'}).eq('faculty_id', facultyId);
      
      final safeFacultyId = facultyId.replaceAll(RegExp(r'[^a-zA-Z0-9]'), '_');
      try {
        await _supabase.storage.from('faculty_id_cards').remove(['$safeFacultyId.jpg']);
      } catch (e) { debugPrint("Error removing ID card on approve: $e"); }

      notifyListeners();
    } catch (e) {
      debugPrint("Error approving faculty: $e");
      rethrow;
    }
  }

  Future<void> rejectFaculty(String facultyId) async {
    try {
      final safeFacultyId = facultyId.replaceAll(RegExp(r'[^a-zA-Z0-9]'), '_');
      try {
        await _supabase.storage.from('faculty_id_cards').remove(['$safeFacultyId.jpg']);
      } catch (e) { debugPrint("Warning: Could not delete image (might not exist): $e"); }
      await _supabase.from('faculty').delete().eq('faculty_id', facultyId);
      notifyListeners();
    } catch (e) {
      debugPrint("Error rejecting faculty: $e");
      rethrow;
    }
  }
}

class MockStorageFaculty extends GotrueAsyncStorage {
  @override
  Future<String?> getItem({required String key}) async => null;
  @override
  Future<void> setItem({required String key, required String value}) async {}
  @override
  Future<void> removeItem({required String key}) async {}
}