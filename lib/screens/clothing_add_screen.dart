import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import 'package:uuid/uuid.dart';
import '../providers/clothing_provider.dart';
import '../models/clothing.dart';
import '../services/database_service.dart';

class ClothingAddScreen extends StatefulWidget {
  final String? clothingId;

  const ClothingAddScreen({super.key, this.clothingId});

  @override
  State<ClothingAddScreen> createState() => _ClothingAddScreenState();
}

class _ClothingAddScreenState extends State<ClothingAddScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _brandController = TextEditingController();
  final _sizeController = TextEditingController();
  final _priceController = TextEditingController();
  final _purchasePlaceController = TextEditingController();
  final _notesController = TextEditingController();

  String? _imagePath;
  String _category = '상의';
  String? _subCategory;
  String? _color;
  String? _style;
  String? _fit;
  String? _material;
  String? _season;
  Clothing? _existingClothing;
  bool _isLoading = false;

  final List<String> _categories = ['상의', '하의', '아우터', '신발', '액세서리', '기타'];
  final List<String> _fits = ['레귤러', '세미오버', '오버', '슬림', '와이드'];

  @override
  void initState() {
    super.initState();
    if (widget.clothingId != null) {
      _loadClothing();
    }
  }

  Future<void> _loadClothing() async {
    setState(() => _isLoading = true);
    try {
      final db = DatabaseService();
      _existingClothing = await db.getClothingById(widget.clothingId!);
      if (_existingClothing != null) {
        _nameController.text = _existingClothing!.name;
        _brandController.text = _existingClothing!.brand ?? '';
        _sizeController.text = _existingClothing!.size ?? '';
        _priceController.text = _existingClothing!.price?.toString() ?? '';
        _purchasePlaceController.text = _existingClothing!.purchasePlace ?? '';
        _notesController.text = _existingClothing!.notes ?? '';
        _imagePath = _existingClothing!.imagePath;
        _category = _existingClothing!.category;
        _subCategory = _existingClothing!.subCategory;
        _color = _existingClothing!.color;
        _style = _existingClothing!.style;
        _fit = _existingClothing!.fit;
        _material = _existingClothing!.material;
        _season = _existingClothing!.season;
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('옷 정보 로드 실패: $e')),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  Future<void> _pickImage() async {
    final picker = ImagePicker();
    final pickedFile = await picker.pickImage(source: ImageSource.gallery);
    if (pickedFile != null) {
      setState(() {
        _imagePath = pickedFile.path;
      });
    }
  }

  Future<void> _saveClothing() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);
    try {
      final now = DateTime.now();
      final clothing = Clothing(
        id: _existingClothing?.id ?? const Uuid().v4(),
        name: _nameController.text,
        imagePath: _imagePath,
        category: _category,
        subCategory: _subCategory,
        brand: _brandController.text.isEmpty ? null : _brandController.text,
        size: _sizeController.text.isEmpty ? null : _sizeController.text,
        price: _priceController.text.isEmpty
            ? null
            : double.tryParse(_priceController.text),
        purchasePlace: _purchasePlaceController.text.isEmpty
            ? null
            : _purchasePlaceController.text,
        color: _color,
        style: _style,
        fit: _fit,
        material: _material,
        season: _season,
        notes: _notesController.text.isEmpty ? null : _notesController.text,
        createdAt: _existingClothing?.createdAt ?? now,
        updatedAt: now,
      );

      final provider = context.read<ClothingProvider>();
      if (_existingClothing != null) {
        await provider.updateClothing(clothing);
      } else {
        await provider.addClothing(clothing);
      }

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('저장되었습니다')),
        );
        context.pop();
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('저장 실패: $e')),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading && _existingClothing == null) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.clothingId != null ? '옷 수정' : '옷 추가'),
        actions: [
          IconButton(
            icon: const Icon(Icons.save),
            onPressed: _saveClothing,
          ),
        ],
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            // 이미지 선택
            GestureDetector(
              onTap: _pickImage,
              child: Container(
                height: 200,
                decoration: BoxDecoration(
                  color: Colors.grey[200],
                  borderRadius: BorderRadius.circular(8),
                ),
                child: _imagePath != null
                    ? Image.file(File(_imagePath!), fit: BoxFit.cover)
                    : const Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.add_photo_alternate, size: 50),
                          SizedBox(height: 8),
                          Text('사진 추가'),
                        ],
                      ),
              ),
            ),
            const SizedBox(height: 16),
            // 이름
            TextFormField(
              controller: _nameController,
              decoration: const InputDecoration(
                labelText: '이름 *',
                border: OutlineInputBorder(),
              ),
              validator: (value) =>
                  value?.isEmpty ?? true ? '이름을 입력해주세요' : null,
            ),
            const SizedBox(height: 16),
            // 카테고리
            DropdownButtonFormField<String>(
              value: _category,
              decoration: const InputDecoration(
                labelText: '카테고리 *',
                border: OutlineInputBorder(),
              ),
              items: _categories.map((cat) {
                return DropdownMenuItem(value: cat, child: Text(cat));
              }).toList(),
              onChanged: (value) => setState(() => _category = value!),
            ),
            const SizedBox(height: 16),
            // 브랜드
            TextFormField(
              controller: _brandController,
              decoration: const InputDecoration(
                labelText: '브랜드',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 16),
            // 사이즈
            TextFormField(
              controller: _sizeController,
              decoration: const InputDecoration(
                labelText: '사이즈',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 16),
            // 가격
            TextFormField(
              controller: _priceController,
              decoration: const InputDecoration(
                labelText: '가격',
                border: OutlineInputBorder(),
              ),
              keyboardType: TextInputType.number,
            ),
            const SizedBox(height: 16),
            // 구입처
            TextFormField(
              controller: _purchasePlaceController,
              decoration: const InputDecoration(
                labelText: '구입처',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 16),
            // 색상
            TextFormField(
              initialValue: _color,
              decoration: const InputDecoration(
                labelText: '색상',
                border: OutlineInputBorder(),
              ),
              onChanged: (value) => _color = value.isEmpty ? null : value,
            ),
            const SizedBox(height: 16),
            // 핏
            DropdownButtonFormField<String>(
              value: _fit,
              decoration: const InputDecoration(
                labelText: '핏',
                border: OutlineInputBorder(),
              ),
              items: [null, ..._fits].map((fit) {
                return DropdownMenuItem(
                  value: fit,
                  child: Text(fit ?? '선택 안함'),
                );
              }).toList(),
              onChanged: (value) => setState(() => _fit = value),
            ),
            const SizedBox(height: 16),
            // 스타일
            TextFormField(
              initialValue: _style,
              decoration: const InputDecoration(
                labelText: '스타일',
                border: OutlineInputBorder(),
              ),
              onChanged: (value) => _style = value.isEmpty ? null : value,
            ),
            const SizedBox(height: 16),
            // 메모
            TextFormField(
              controller: _notesController,
              decoration: const InputDecoration(
                labelText: '메모',
                border: OutlineInputBorder(),
              ),
              maxLines: 3,
            ),
            const SizedBox(height: 24),
            // 저장 버튼
            ElevatedButton(
              onPressed: _isLoading ? null : _saveClothing,
              child: _isLoading
                  ? const SizedBox(
                      height: 20,
                      width: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Text('저장'),
            ),
          ],
        ),
      ),
    );
  }

  @override
  void dispose() {
    _nameController.dispose();
    _brandController.dispose();
    _sizeController.dispose();
    _priceController.dispose();
    _purchasePlaceController.dispose();
    _notesController.dispose();
    super.dispose();
  }
}

