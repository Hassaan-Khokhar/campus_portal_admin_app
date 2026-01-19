import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/student_model.dart';
import '../student_db_page.dart';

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
      _students.insert(0, student);
      notifyListeners();

      await _supabase.from('students').insert(student.toMapAndDropUid());
      await fetchStudents(); 
      return true;
    } catch (e) {
      debugPrint("Error adding student: $e");
      _students.remove(student);
      notifyListeners();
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

  // --- DELETE STUDENT (ROBUST MANUAL CLEANUP) ---
// --- DELETE STUDENT (FIXED) ---
  // ... inside AdminStudentProvider ...

  Future<bool> deleteStudent(String regId) async {
    // ... (Optimistic UI and Storage cleanup code stays here) ...

    try {
      // 3. TRIGGER DB DELETE
      // This calls the SQL function we just updated.
      // It deletes the Student, and the NEW TRIGGER deletes the User.
      await _supabase.rpc('delete_student_by_reg_id', params: {
        'target_reg_id': regId
      });
      
      return true;
    } catch (e) {
      debugPrint("Error deleting student: $e");
      // ... (Revert logic) ...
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