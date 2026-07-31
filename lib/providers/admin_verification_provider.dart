import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class AdminVerificationProvider extends ChangeNotifier {
  final _supabase = Supabase.instance.client;

  List<Map<String, dynamic>> _requests = [];
  List<Map<String, dynamic>> get requests => _requests;

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  String? _error;
  String? get error => _error;

  // --- 1. FETCH PENDING REQUESTS ---
  Future<void> fetchPendingRequests() async {
    try {
      _setLoading(true);
      _error = null;

      final response = await _supabase
          .from('students')
          .select()
          .eq('status', 'pending'); 

      _requests = List<Map<String, dynamic>>.from(response);
      
      if (_requests.isEmpty) {
        _error = "No new requests found.";
      }
    } catch (e) {
      _error = "Error fetching requests: $e";
      print("Admin Fetch Error: $e");
    } finally {
      _setLoading(false);
    }
  }

  // --- 2. APPROVE STUDENT ---
  Future<void> approveStudent(String regId) async {
    try {
      await _supabase
          .from('students')
          .update({'status': 'approved'})
          .eq('reg_id', regId);

      final safeRegId = regId.replaceAll(RegExp(r'[^a-zA-Z0-9]'), '_');
      try {
        await _supabase.storage.from('id_cards').remove(['$safeRegId.jpg']);
      } catch (e) { print("Error removing ID card on approve: $e"); }

      _requests.removeWhere((item) => item['reg_id'] == regId);
      notifyListeners();
      
    } catch (e) {
      print("Approval Error: $e");
      rethrow;
    }
  }

  // --- 3. REJECT STUDENT (SIMPLIFIED) ---
  Future<void> rejectStudent(String regId) async {
    try {
      final safeRegId = regId.replaceAll(RegExp(r'[^a-zA-Z0-9]'), '_');
      try {
        await _supabase.storage.from('id_cards').remove(['$safeRegId.jpg']);
      } catch (e) { print("Error removing ID card on reject: $e"); }

      // CLEAN DELETE: The DB Trigger handles Auth & Storage deletion
      await _supabase
          .from('students')
          .delete()
          .eq('reg_id', regId);

      _requests.removeWhere((item) => item['reg_id'] == regId);
      notifyListeners();
      
    } catch (e) {
      print("Rejection Error: $e");
      rethrow;
    }
  }

  void _setLoading(bool value) {
    _isLoading = value;
    notifyListeners();
  }
}