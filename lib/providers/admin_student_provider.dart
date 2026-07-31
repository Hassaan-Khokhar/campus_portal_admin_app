import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/student_model.dart';
import '../student_db_page.dart';
import '../supabaseconfig.dart';
import 'admin_provider.dart'; // For MockStorage if needed, or we just copy MockStorageStudent

class AdminStudentProvider extends ChangeNotifier {
  final _supabase = Supabase.instance.client;

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  List<Student> _students = [];
  List<Student> get students => _students;

  // --- FETCH STUDENTS ---
  Future<void> fetchStudents() async {
    _isLoading = true;
    notifyListeners();

    try {
      final data = await _supabase
          .from('students')
          .select()
          .order('created_at', ascending: false);

      _students = (data as List).map((e) => Student.fromMap(e)).toList();
    } catch (e) {
      debugPrint("Error fetching students: $e");
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // --- ADD STUDENT ---
  Future<bool> addStudent(Student student) async {
    try {
      final tempClient = SupabaseClient(
        SupabaseConfig.url,
        SupabaseConfig.annonKey,
        authOptions: AuthClientOptions(
          authFlowType: AuthFlowType.pkce,
          pkceAsyncStorage: MockStorageStudent(), 
        ),
      );

      final authResponse = await tempClient.auth.signUp(
        email: student.email,
        password: student.id, // Default password is Reg ID
        data: {
          'role': 'student',
          'full_name': student.name
        },
      );

      if (authResponse.user == null) throw "Email already taken or sign up failed.";

      final String newAuthId = authResponse.user!.id;

      final dataToInsert = student.toMapAndDropUid();
      dataToInsert['id'] = newAuthId;
      dataToInsert['status'] = 'approved';

      await _supabase.from('students').insert(dataToInsert);
      
      try {
        await _supabase.auth.resetPasswordForEmail(student.email);
      } catch (e) {
        debugPrint("Notice: Password reset email not sent (requires config). Default password is Reg ID.");
      }

      await fetchStudents();
      return true;
    } catch (e) {
      debugPrint("Error adding student: $e");
      return false;
    }
  }

  // --- UPDATE STUDENT ---
  Future<bool> updateStudent(Student updatedStudent, String originalRegId) async {
    final index = _students.indexWhere((s) => s.id == originalRegId);
    
    if (index == -1) return false;

    final oldData = _students[index];

    try {
      _students[index] = updatedStudent;
      notifyListeners();

      await _supabase
          .from('students')
          .update(updatedStudent.toMapAndDropUid())
          .eq('reg_id', originalRegId); 

      return true;
    } catch (e) {
      debugPrint("Error updating student: $e");
      _students[index] = oldData;
      notifyListeners();
      return false;
    }
  }

  Future<bool> deleteStudent(String regId) async {
    try {
      final student = _students.firstWhere((s) => s.id == regId);
      final authId = student.uid;
      final safeRegId = regId.replaceAll(RegExp(r'[^a-zA-Z0-9]'), '_');

      // Delete ID Card
      try {
        await _supabase.storage.from('id_cards').remove(['$safeRegId.jpg']);
      } catch (e) { debugPrint("Could not delete ID card: $e"); }

      // Delete PFP
      if (authId != null) {
        try {
          await _supabase.storage.from('student_pfp').remove(['$authId.jpg']);
        } catch (e) { debugPrint("Could not delete PFP: $e"); }
      }

      // 3. TRIGGER DB DELETE
      // This calls the SQL function we just updated.
      // It deletes the Student, and the NEW TRIGGER deletes the User.
      await _supabase.rpc('delete_student_by_reg_id', params: {
        'target_reg_id': regId
      });
      
      _students.removeWhere((s) => s.id == regId);
      notifyListeners();
      return true;
    } catch (e) {
      debugPrint("Error deleting student: $e");
      return false;
    }
  }
  
  Future<void> _deleteFolderContents(String prefix) async {
    try {
      // List all files starting with this prefix
      final List<FileObject> objects = await _supabase.storage
          .from('lost_found_images')
          .list(path: prefix);

      if (objects.isEmpty) return;

      // Map them to full paths required for deletion
      // Note: Supabase list() returns names relative to the path you searched.
      // We must reconstruct the full path "folder/filename"
      final List<String> pathsToDelete = objects
          .map((file) => '$prefix/${file.name}') 
          .toList();

      if (pathsToDelete.isNotEmpty) {
        await _supabase.storage
            .from('lost_found_images')
            .remove(pathsToDelete);
        debugPrint("Successfully deleted ${pathsToDelete.length} files from: $prefix");
      }
    } catch (e) {
      // We catch errors here so the main delete operation doesn't crash 
      // just because a folder was empty or missing.
      debugPrint("Cleanup Check: Folder '$prefix' was empty or not found. ($e)");
    }
  }
}

class MockStorageStudent extends GotrueAsyncStorage {
  @override
  Future<String?> getItem({required String key}) async => null;
  @override
  Future<void> setItem({required String key, required String value}) async {}
  @override
  Future<void> removeItem({required String key}) async {}
}