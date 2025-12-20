import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import 'package:uuid/uuid.dart';
import '../providers/outfit_provider.dart';
import '../providers/clothing_provider.dart';
import '../models/outfit.dart';

class OutfitCreateScreen extends StatefulWidget {
  const OutfitCreateScreen({super.key});

  @override
  State<OutfitCreateScreen> createState() => _OutfitCreateScreenState();
}

class _OutfitCreateScreenState extends State<OutfitCreateScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _notesController = TextEditingController();

  String? _imagePath;
  final List<String> _selectedClothingIds = [];
  String? _style;
  String? _season;
  String? _occasion;
  bool _isLoading = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('코디 만들기'),
        actions: [
          IconButton(
            icon: const Icon(Icons.save),
            onPressed: _saveOutfit,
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
                          Text('전신사진 추가'),
                        ],
                      ),
              ),
            ),
            const SizedBox(height: 16),
            // 이름
            TextFormField(
              controller: _nameController,
              decoration: const InputDecoration(
                labelText: '코디 이름 *',
                border: OutlineInputBorder(),
              ),
              validator: (value) =>
                  value?.isEmpty ?? true ? '이름을 입력해주세요' : null,
            ),
            const SizedBox(height: 16),
            // 옷 선택
            Consumer<ClothingProvider>(
              builder: (context, provider, child) {
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      '포함된 옷들',
                      style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 8),
                    if (provider.clothingList.isEmpty)
                      const Text('옷이 없습니다. 먼저 옷을 추가해주세요.')
                    else
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: provider.clothingList.map((clothing) {
                          final isSelected = _selectedClothingIds.contains(clothing.id);
                          return FilterChip(
                            label: Text(clothing.name),
                            selected: isSelected,
                            onSelected: (selected) {
                              setState(() {
                                if (selected) {
                                  _selectedClothingIds.add(clothing.id);
                                } else {
                                  _selectedClothingIds.remove(clothing.id);
                                }
                              });
                            },
                          );
                        }).toList(),
                      ),
                  ],
                );
              },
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
            // 계절
            TextFormField(
              initialValue: _season,
              decoration: const InputDecoration(
                labelText: '계절',
                border: OutlineInputBorder(),
              ),
              onChanged: (value) => _season = value.isEmpty ? null : value,
            ),
            const SizedBox(height: 16),
            // 상황
            TextFormField(
              initialValue: _occasion,
              decoration: const InputDecoration(
                labelText: '상황 (데일리, 데이트, 비즈니스 등)',
                border: OutlineInputBorder(),
              ),
              onChanged: (value) => _occasion = value.isEmpty ? null : value,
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
              onPressed: _isLoading ? null : _saveOutfit,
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

  Future<void> _pickImage() async {
    final picker = ImagePicker();
    final pickedFile = await picker.pickImage(source: ImageSource.gallery);
    if (pickedFile != null) {
      setState(() {
        _imagePath = pickedFile.path;
      });
    }
  }

  Future<void> _saveOutfit() async {
    if (!_formKey.currentState!.validate()) return;
    if (_selectedClothingIds.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('최소 하나의 옷을 선택해주세요')),
      );
      return;
    }

    setState(() => _isLoading = true);
    try {
      final now = DateTime.now();
      final outfit = Outfit(
        id: const Uuid().v4(),
        name: _nameController.text,
        imagePath: _imagePath,
        clothingIds: _selectedClothingIds,
        style: _style,
        season: _season,
        occasion: _occasion,
        notes: _notesController.text.isEmpty ? null : _notesController.text,
        createdAt: now,
        updatedAt: now,
      );

      final provider = context.read<OutfitProvider>();
      await provider.addOutfit(outfit);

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
  void dispose() {
    _nameController.dispose();
    _notesController.dispose();
    super.dispose();
  }
}

