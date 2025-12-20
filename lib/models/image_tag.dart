/// 이미지 위에 표시되는 태그 정보
class ImageTag {
  final String id;
  final String clothingId; // 연결된 옷의 ID
  final String? outfitId; // 연결된 코디의 ID (전신사진 태그인 경우)
  final double x; // 이미지 내 x 좌표 (0.0 ~ 1.0)
  final double y; // 이미지 내 y 좌표 (0.0 ~ 1.0)
  final String? label; // 태그에 표시될 텍스트

  ImageTag({
    required this.id,
    required this.clothingId,
    this.outfitId,
    required this.x,
    required this.y,
    this.label,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'clothingId': clothingId,
      'outfitId': outfitId,
      'x': x,
      'y': y,
      'label': label,
    };
  }

  factory ImageTag.fromMap(Map<String, dynamic> map) {
    return ImageTag(
      id: map['id'] as String,
      clothingId: map['clothingId'] as String,
      outfitId: map['outfitId'] as String?,
      x: (map['x'] as num).toDouble(),
      y: (map['y'] as num).toDouble(),
      label: map['label'] as String?,
    );
  }

  ImageTag copyWith({
    String? id,
    String? clothingId,
    String? outfitId,
    double? x,
    double? y,
    String? label,
  }) {
    return ImageTag(
      id: id ?? this.id,
      clothingId: clothingId ?? this.clothingId,
      outfitId: outfitId ?? this.outfitId,
      x: x ?? this.x,
      y: y ?? this.y,
      label: label ?? this.label,
    );
  }
}

