import 'package:flutter/foundation.dart';
import '../models/outfit.dart';
import '../services/database_service.dart';

class OutfitProvider with ChangeNotifier {
  final DatabaseService _db = DatabaseService();
  List<Outfit> _outfitList = [];
  bool _isLoading = false;

  List<Outfit> get outfitList => _outfitList;
  bool get isLoading => _isLoading;

  Future<void> loadOutfits() async {
    _isLoading = true;
    notifyListeners();
    try {
      _outfitList = await _db.getAllOutfits();
    } catch (e) {
      debugPrint('코디 목록 로드 오류: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> addOutfit(Outfit outfit) async {
    try {
      await _db.insertOutfit(outfit);
      await loadOutfits();
    } catch (e) {
      debugPrint('코디 추가 오류: $e');
      rethrow;
    }
  }

  Future<void> updateOutfit(Outfit outfit) async {
    try {
      await _db.updateOutfit(outfit);
      await loadOutfits();
    } catch (e) {
      debugPrint('코디 수정 오류: $e');
      rethrow;
    }
  }

  Future<void> deleteOutfit(String id) async {
    try {
      await _db.deleteOutfit(id);
      await loadOutfits();
    } catch (e) {
      debugPrint('코디 삭제 오류: $e');
      rethrow;
    }
  }
}

