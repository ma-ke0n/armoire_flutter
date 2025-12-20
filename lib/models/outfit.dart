class Outfit {
  final String id;
  final String name;
  final String? imagePath; // 전신사진 경로
  final List<String> clothingIds; // 포함된 옷들의 ID
  final String? style; // 코디 스타일
  final String? season;
  final String? occasion; // 상황 (데일리, 데이트, 비즈니스 등)
  final String? notes;
  final DateTime createdAt;
  final DateTime updatedAt;

  Outfit({
    required this.id,
    required this.name,
    this.imagePath,
    required this.clothingIds,
    this.style,
    this.season,
    this.occasion,
    this.notes,
    required this.createdAt,
    required this.updatedAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'imagePath': imagePath,
      'clothingIds': clothingIds.join(','), // 쉼표로 구분된 문자열로 저장
      'style': style,
      'season': season,
      'occasion': occasion,
      'notes': notes,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
    };
  }

  factory Outfit.fromMap(Map<String, dynamic> map) {
    return Outfit(
      id: map['id'] as String,
      name: map['name'] as String,
      imagePath: map['imagePath'] as String?,
      clothingIds: (map['clothingIds'] as String?)?.split(',') ?? [],
      style: map['style'] as String?,
      season: map['season'] as String?,
      occasion: map['occasion'] as String?,
      notes: map['notes'] as String?,
      createdAt: DateTime.parse(map['createdAt'] as String),
      updatedAt: DateTime.parse(map['updatedAt'] as String),
    );
  }

  Outfit copyWith({
    String? id,
    String? name,
    String? imagePath,
    List<String>? clothingIds,
    String? style,
    String? season,
    String? occasion,
    String? notes,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return Outfit(
      id: id ?? this.id,
      name: name ?? this.name,
      imagePath: imagePath ?? this.imagePath,
      clothingIds: clothingIds ?? this.clothingIds,
      style: style ?? this.style,
      season: season ?? this.season,
      occasion: occasion ?? this.occasion,
      notes: notes ?? this.notes,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}

