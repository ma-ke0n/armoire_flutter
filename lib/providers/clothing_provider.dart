import 'package:flutter/foundation.dart';
import '../models/clothing.dart';
import '../services/database_service.dart';

class ClothingProvider with ChangeNotifier {
  final DatabaseService _db = DatabaseService();
  List<Clothing> _clothingList = [];
  bool _isLoading = false;

  List<Clothing> get clothingList => _clothingList;
  bool get isLoading => _isLoading;

  Future<void> loadClothing() async {
    _isLoading = true;
    notifyListeners();
    try {
      _clothingList = await _db.getAllClothing();
    } catch (e) {
      debugPrint('옷 목록 로드 오류: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> addClothing(Clothing clothing) async {
    try {
      await _db.insertClothing(clothing);
      await loadClothing();
    } catch (e) {
      debugPrint('옷 추가 오류: $e');
      rethrow;
    }
  }

  Future<void> updateClothing(Clothing clothing) async {
    try {
      await _db.updateClothing(clothing);
      await loadClothing();
    } catch (e) {
      debugPrint('옷 수정 오류: $e');
      rethrow;
    }
  }

  Future<void> deleteClothing(String id) async {
    try {
      await _db.deleteClothing(id);
      await loadClothing();
    } catch (e) {
      debugPrint('옷 삭제 오류: $e');
      rethrow;
    }
  }

  Future<List<Clothing>> searchClothing(String query) async {
    try {
      return await _db.searchClothing(query);
    } catch (e) {
      debugPrint('옷 검색 오류: $e');
      return [];
    }
  }
}

