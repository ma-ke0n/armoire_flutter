import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../models/clothing.dart';
import '../models/outfit.dart';
import '../models/image_tag.dart';

class DatabaseService {
  static final DatabaseService _instance = DatabaseService._internal();
  factory DatabaseService() => _instance;
  DatabaseService._internal();

  static Database? _database;

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    String path = join(await getDatabasesPath(), 'armoire.db');
    return await openDatabase(
      path,
      version: 1,
      onCreate: _onCreate,
    );
  }

  Future<void> _onCreate(Database db, int version) async {
    // 옷 테이블
    await db.execute('''
      CREATE TABLE clothing (
        id TEXT PRIMARY KEY,
        name TEXT NOT NULL,
        imagePath TEXT,
        category TEXT NOT NULL,
        subCategory TEXT,
        brand TEXT,
        size TEXT,
        price REAL,
        purchasePlace TEXT,
        color TEXT,
        style TEXT,
        fit TEXT,
        material TEXT,
        season TEXT,
        notes TEXT,
        createdAt TEXT NOT NULL,
        updatedAt TEXT NOT NULL
      )
    ''');

    // 코디 테이블
    await db.execute('''
      CREATE TABLE outfit (
        id TEXT PRIMARY KEY,
        name TEXT NOT NULL,
        imagePath TEXT,
        clothingIds TEXT,
        style TEXT,
        season TEXT,
        occasion TEXT,
        notes TEXT,
        createdAt TEXT NOT NULL,
        updatedAt TEXT NOT NULL
      )
    ''');

    // 이미지 태그 테이블
    await db.execute('''
      CREATE TABLE image_tag (
        id TEXT PRIMARY KEY,
        clothingId TEXT NOT NULL,
        outfitId TEXT,
        x REAL NOT NULL,
        y REAL NOT NULL,
        label TEXT,
        FOREIGN KEY (clothingId) REFERENCES clothing(id),
        FOREIGN KEY (outfitId) REFERENCES outfit(id)
      )
    ''');
  }

  // Clothing CRUD
  Future<void> insertClothing(Clothing clothing) async {
    final db = await database;
    await db.insert('clothing', clothing.toMap());
  }

  Future<List<Clothing>> getAllClothing() async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query('clothing', orderBy: 'createdAt DESC');
    return List.generate(maps.length, (i) => Clothing.fromMap(maps[i]));
  }

  Future<Clothing?> getClothingById(String id) async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query(
      'clothing',
      where: 'id = ?',
      whereArgs: [id],
    );
    if (maps.isEmpty) return null;
    return Clothing.fromMap(maps.first);
  }

  Future<List<Clothing>> searchClothing(String query) async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query(
      'clothing',
      where: 'name LIKE ? OR category LIKE ? OR brand LIKE ? OR color LIKE ?',
      whereArgs: ['%$query%', '%$query%', '%$query%', '%$query%'],
      orderBy: 'createdAt DESC',
    );
    return List.generate(maps.length, (i) => Clothing.fromMap(maps[i]));
  }

  Future<void> updateClothing(Clothing clothing) async {
    final db = await database;
    await db.update(
      'clothing',
      clothing.toMap(),
      where: 'id = ?',
      whereArgs: [clothing.id],
    );
  }

  Future<void> deleteClothing(String id) async {
    final db = await database;
    await db.delete('clothing', where: 'id = ?', whereArgs: [id]);
    // 관련 태그도 삭제
    await db.delete('image_tag', where: 'clothingId = ?', whereArgs: [id]);
  }

  // Outfit CRUD
  Future<void> insertOutfit(Outfit outfit) async {
    final db = await database;
    await db.insert('outfit', outfit.toMap());
  }

  Future<List<Outfit>> getAllOutfits() async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query('outfit', orderBy: 'createdAt DESC');
    return List.generate(maps.length, (i) => Outfit.fromMap(maps[i]));
  }

  Future<Outfit?> getOutfitById(String id) async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query(
      'outfit',
      where: 'id = ?',
      whereArgs: [id],
    );
    if (maps.isEmpty) return null;
    return Outfit.fromMap(maps.first);
  }

  Future<void> updateOutfit(Outfit outfit) async {
    final db = await database;
    await db.update(
      'outfit',
      outfit.toMap(),
      where: 'id = ?',
      whereArgs: [outfit.id],
    );
  }

  Future<void> deleteOutfit(String id) async {
    final db = await database;
    await db.delete('outfit', where: 'id = ?', whereArgs: [id]);
    // 관련 태그도 삭제
    await db.delete('image_tag', where: 'outfitId = ?', whereArgs: [id]);
  }

  // ImageTag CRUD
  Future<void> insertImageTag(ImageTag tag) async {
    final db = await database;
    await db.insert('image_tag', tag.toMap());
  }

  Future<List<ImageTag>> getImageTagsByOutfit(String outfitId) async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query(
      'image_tag',
      where: 'outfitId = ?',
      whereArgs: [outfitId],
    );
    return List.generate(maps.length, (i) => ImageTag.fromMap(maps[i]));
  }

  Future<void> deleteImageTag(String id) async {
    final db = await database;
    await db.delete('image_tag', where: 'id = ?', whereArgs: [id]);
  }

  Future<void> deleteImageTagsByOutfit(String outfitId) async {
    final db = await database;
    await db.delete('image_tag', where: 'outfitId = ?', whereArgs: [outfitId]);
  }
}

