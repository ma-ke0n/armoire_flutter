import 'dart:io';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import 'package:uuid/uuid.dart';
import '../providers/clothing_provider.dart';
import '../models/outfit.dart';
import '../models/image_tag.dart';
import '../services/database_service.dart';

class OutfitTagScreen extends StatefulWidget {
  final String outfitId;

  const OutfitTagScreen({super.key, required this.outfitId});

  @override
  State<OutfitTagScreen> createState() => _OutfitTagScreenState();
}

class _OutfitTagScreenState extends State<OutfitTagScreen> {
  Outfit? _outfit;
  List<ImageTag> _tags = [];
  bool _isLoading = true;
  final GlobalKey _imageKey = GlobalKey();

  @override
  void initState() {
    super.initState();
    _loadOutfit();
  }

  Future<void> _loadOutfit() async {
    setState(() => _isLoading = true);
    try {
      final db = DatabaseService();
      _outfit = await db.getOutfitById(widget.outfitId);
      if (_outfit != null) {
        _tags = await db.getImageTagsByOutfit(widget.outfitId);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('코디 로드 실패: $e')),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  void _onImageTap(TapDownDetails details) {
    if (_outfit?.imagePath == null) return;

    final RenderBox renderBox = _imageKey.currentContext?.findRenderObject() as RenderBox;
    final localPosition = renderBox.globalToLocal(details.globalPosition);
    final size = renderBox.size;

    final x = localPosition.dx / size.width;
    final y = localPosition.dy / size.height;

    _showTagDialog(x, y);
  }

  Future<void> _showTagDialog(double x, double y) async {
    final clothingProvider = context.read<ClothingProvider>();
    final clothingList = clothingProvider.clothingList;

    if (clothingList.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('먼저 옷을 추가해주세요')),
      );
      return;
    }

    String? selectedClothingId;
    String? label;

    await showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: const Text('태그 추가'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              DropdownButtonFormField<String>(
                decoration: const InputDecoration(
                  labelText: '옷 선택',
                  border: OutlineInputBorder(),
                ),
                items: clothingList.map((clothing) {
                  return DropdownMenuItem(
                    value: clothing.id,
                    child: Text(clothing.name),
                  );
                }).toList(),
                onChanged: (value) => setDialogState(() => selectedClothingId = value),
              ),
              const SizedBox(height: 16),
              TextField(
                decoration: const InputDecoration(
                  labelText: '태그 라벨 (선택)',
                  border: OutlineInputBorder(),
                ),
                onChanged: (value) => label = value.isEmpty ? null : value,
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('취소'),
            ),
            TextButton(
              onPressed: selectedClothingId == null
                  ? null
                  : () {
                      _addTag(selectedClothingId!, x, y, label);
                      Navigator.pop(context);
                    },
              child: const Text('추가'),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _addTag(String clothingId, double x, double y, String? label) async {
    try {
      final tag = ImageTag(
        id: const Uuid().v4(),
        clothingId: clothingId,
        outfitId: widget.outfitId,
        x: x,
        y: y,
        label: label,
      );

      final db = DatabaseService();
      await db.insertImageTag(tag);
      await _loadOutfit();
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('태그 추가 실패: $e')),
        );
      }
    }
  }

  Future<void> _deleteTag(String tagId) async {
    try {
      final db = DatabaseService();
      await db.deleteImageTag(tagId);
      await _loadOutfit();
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('태그 삭제 실패: $e')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    if (_outfit == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('코디 태그')),
        body: const Center(child: Text('코디를 찾을 수 없습니다')),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(_outfit!.name),
        actions: [
          IconButton(
            icon: const Icon(Icons.save),
            onPressed: () {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('태그가 저장되었습니다')),
              );
              context.pop();
            },
          ),
        ],
      ),
      body: Stack(
        children: [
          // 이미지
          if (_outfit!.imagePath != null)
            GestureDetector(
              onTapDown: _onImageTap,
              child: Container(
                key: _imageKey,
                width: double.infinity,
                height: double.infinity,
                decoration: BoxDecoration(
                  image: DecorationImage(
                    image: FileImage(File(_outfit!.imagePath!)),
                    fit: BoxFit.contain,
                  ),
                ),
              ),
            )
          else
            const Center(child: Text('이미지가 없습니다')),
          // 태그들
          ..._tags.map((tag) => _TagWidget(
                tag: tag,
                onDelete: () => _deleteTag(tag.id),
              )),
        ],
      ),
    );
  }
}

class _TagWidget extends StatelessWidget {
  final ImageTag tag;
  final VoidCallback onDelete;

  const _TagWidget({required this.tag, required this.onDelete});

  @override
  Widget build(BuildContext context) {
    final screenSize = MediaQuery.of(context).size;
    return Positioned(
      left: tag.x * screenSize.width - 20,
      top: tag.y * screenSize.height - 20,
      child: GestureDetector(
        onLongPress: () {
          showDialog(
            context: context,
            builder: (context) => AlertDialog(
              title: const Text('태그 삭제'),
              content: const Text('이 태그를 삭제하시겠습니까?'),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('취소'),
                ),
                TextButton(
                  onPressed: () {
                    Navigator.pop(context);
                    onDelete();
                  },
                  child: const Text('삭제'),
                ),
              ],
            ),
          );
        },
        child: Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: Colors.blue.withOpacity(0.8),
            borderRadius: BorderRadius.circular(4),
          ),
          child: Text(
            tag.label ?? '태그',
            style: const TextStyle(color: Colors.white, fontSize: 12),
          ),
        ),
      ),
    );
  }
}

