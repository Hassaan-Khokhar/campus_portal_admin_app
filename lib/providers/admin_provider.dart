import 'package:campus_portal_admin/supabaseconfig.dart';
import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../models/admin_model.dart';


// --- PROVIDER LOGIC ---
class AdminProvider extends ChangeNotifier {
  final _supabase = Supabase.instance.client;
  
  // List for "Manage Admins" screen
  List<AdminUser> _admins = [];
  List<AdminUser> get admins => _admins;

  // NEW: Current Logged-in Admin Profile
  AdminUser? _currentAdmin;
  AdminUser? get currentAdmin => _currentAdmin;

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  // --- 1. LOGIN WITH ADMIN ID (NEW) ---
  Future<void> loginWithAdminId(String adminId, String password) async {
    try {
      _isLoading = true;
      notifyListeners();

      // STEP A: Lookup Email using the Admin ID
      // We query the public 'admins' table to find the email linked to this ID
      final data = await _supabase
          .from('admins')
          .select('email')
          .eq('id', adminId) 
          .maybeSingle();

      if (data == null) {
        throw "Admin ID not found.";
      }

      final String email = data['email'];

      // STEP B: Sign In using the retrieved Email + Password
      final authResponse = await _supabase.auth.signInWithPassword(
        email: email,
        password: password,
      );

      if (authResponse.user == null) {
        throw "Authentication failed.";
      }

      // STEP C: Fetch full Admin Profile to check Role & Store in Provider
      await _fetchCurrentAdminProfile(authResponse.user!.id);

    } catch (e) {
      if (e is AuthException) {
         throw e.message;
      }
      throw e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // --- 2. FETCH CURRENT ADMIN PROFILE (NEW) ---
  Future<void> _fetchCurrentAdminProfile(String authId) async {
    try {
      final data = await _supabase
          .from('admins')
          .select()
          .eq('auth_id', authId)
          .maybeSingle();
      
      if (data != null) {
        _currentAdmin = AdminUser.fromJson(data);
        notifyListeners();
      }
    } catch (e) {
      debugPrint("Error fetching profile: $e");
    }
  }

  // --- 3. LOGOUT (NEW) ---
  Future<void> logout() async {
    await _supabase.auth.signOut();
    _currentAdmin = null;
    notifyListeners();
  }
  
  // --- 4. LOAD SESSION (NEW) ---
  // Call this in initState of your Dashboard to restore session on app restart
  Future<void> loadSession() async {
    final user = _supabase.auth.currentUser;
    if (user != null) {
      await _fetchCurrentAdminProfile(user.id);
    }
  }

  // --- EXISTING FUNCTIONALITY (Fetch, Add, Update, Delete) ---

  Future<void> fetchAdmins() async {
    try {
      _isLoading = true;
      notifyListeners();

      final response = await _supabase
          .from('admins')
          .select()
          .order('created_at', ascending: false);

      _admins = (response as List)
          .map((item) => AdminUser.fromJson(item))
          .toList();
      
    } catch (e) {
      debugPrint("Error fetching admins: $e");
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // --- ADD ADMIN (Kept your MockStorage Fix) ---
  Future<void> addAdmin(AdminUser admin, String password) async {
    try {
      // 1. Create a Temp Client with Dummy Storage
      final tempClient = SupabaseClient(
        SupabaseConfig.url,
        SupabaseConfig.annonKey,
        authOptions: AuthClientOptions(
          authFlowType: AuthFlowType.pkce,
          pkceAsyncStorage: MockStorage(), 
        ),
      );

      // 2. Sign Up the New Admin (using temp client)
      final authResponse = await tempClient.auth.signUp(
        email: admin.email,
        password: password,
        data: {
          'role': 'admin', // This tells our SQL Trigger to IGNORE this user
          'full_name': admin.name
        },
      );

      if (authResponse.user == null) {
        throw "Sign up failed. Email might be already taken.";
      }

      final String newAuthId = authResponse.user!.id;

      // 3. Manual Insert into Public Admins Table
      final dataToInsert = admin.toJson();
      dataToInsert['auth_id'] = newAuthId; 

      await _supabase.from('admins').insert(dataToInsert);
      
      await fetchAdmins();
      
    } on AuthException catch (e) {
      throw e.message; 
    } catch (e) {
      debugPrint("Error adding admin: $e");
      rethrow;
    }
  }

  Future<void> updateAdmin(AdminUser admin) async {
    try {
      await _supabase
          .from('admins')
          .update(admin.toJson())
          .eq('id', admin.id);
      
      await fetchAdmins();
    } catch (e) {
      debugPrint("Error updating admin: $e");
      rethrow;
    }
  }

  Future<void> deleteAdmin(String id) async {
    try {
      await _supabase.from('admins').delete().eq('id', id);
      _admins.removeWhere((a) => a.id == id);
      notifyListeners();
    } catch (e) {
      debugPrint("Error deleting admin: $e");
      rethrow;
    }
  }
}

// --- DUMMY STORAGE CLASS (Kept as is) ---
class MockStorage extends GotrueAsyncStorage {
  @override
  Future<String?> getItem({required String key}) async => null;

  @override
  Future<void> setItem({required String key, required String value}) async {}

  @override
  Future<void> removeItem({required String key}) async {}
}