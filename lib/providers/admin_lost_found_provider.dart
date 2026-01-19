import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class AdminLostFoundProvider extends ChangeNotifier {
  final _supabase = Supabase.instance.client;

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  List<Map<String, dynamic>> _pendingItems = [];
  List<Map<String, dynamic>> get pendingItems => _pendingItems;

  List<Map<String, dynamic>> _activeItems = [];
  List<Map<String, dynamic>> get activeItems => _activeItems;

  // --- FETCH DATA (Simplified) ---
  Future<void> fetchItems() async {
    _isLoading = true;
    notifyListeners();

    try {
      // 1. Fetch PENDING items
      final pendingData = await _supabase
          .from('lost_found_items')
          .select()
          .eq('status', 'pending')
          .order('created_at', ascending: false);
      _pendingItems = List<Map<String, dynamic>>.from(pendingData);

      // 2. Fetch ACTIVE items
      final activeData = await _supabase
          .from('lost_found_items')
          .select()
          .eq('status', 'approved')
          .order('created_at', ascending: false);
      _activeItems = List<Map<String, dynamic>>.from(activeData);
      
    } catch (e) {
      debugPrint("Error fetching items: $e");
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // --- APPROVE ITEM ---
  Future<bool> approveItem(dynamic id) async {
    final itemIndex = _pendingItems.indexWhere((element) => element['id'] == id);
    if (itemIndex != -1) {
      final item = _pendingItems.removeAt(itemIndex);
      _activeItems.insert(0, item);
      notifyListeners();
    }

    try {
      await _supabase
          .from('lost_found_items')
          .update({'status': 'approved'})
          .eq('id', id);
      return true;
    } catch (e) {
      debugPrint("Error approving item: $e");
      return false;
    }
  }

  // --- DELETE / REJECT ITEM ---
  Future<bool> deleteItem(dynamic id, List<dynamic> imageUrls) async {
    // 1. Optimistic Update
    final pendingBackup = List<Map<String, dynamic>>.from(_pendingItems);
    final activeBackup = List<Map<String, dynamic>>.from(_activeItems);

    _pendingItems.removeWhere((element) => element['id'] == id);
    _activeItems.removeWhere((element) => element['id'] == id);
    notifyListeners();

    try {
      // 2. Delete Images from Storage
      if (imageUrls.isNotEmpty) {
        final List<String> pathsToDelete = [];
        
        for (var url in imageUrls) {
          try {
            final uri = Uri.parse(url.toString());
            final segments = uri.pathSegments;
            final bucketIndex = segments.indexOf('lost_found_images');
            
            if (bucketIndex != -1 && bucketIndex < segments.length - 1) {
              String path = segments.sublist(bucketIndex + 1).join('/');
              path = Uri.decodeComponent(path);
              pathsToDelete.add(path);
            }
          } catch (e) {
             debugPrint("⚠️ Error parsing URL: $url");
          }
        }
        
        if (pathsToDelete.isNotEmpty) {
           await _supabase.storage.from('lost_found_images').remove(pathsToDelete);
        }
      }

      // 3. Delete Row from Database
      await _supabase.from('lost_found_items').delete().eq('id', id);
      return true;

    } catch (e) {
      debugPrint("❌ Error deleting item: $e");
      _pendingItems = pendingBackup;
      _activeItems = activeBackup;
      notifyListeners();
      return false;
    }
  }
}