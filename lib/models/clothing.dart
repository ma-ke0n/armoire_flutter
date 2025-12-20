class Clothing {
  final String id;
  final String name;
  final String? imagePath;
  final String category; // 상의, 하의, 아우터, 신발, 액세서리 등
  final String? subCategory; // 티셔츠, 후드티, 청바지 등
  final String? brand;
  final String? size;
  final double? price;
  final String? purchasePlace;
  final String? color;
  final String? style; // 캐주얼, 포멀 등
  final String? fit; // 레귤러, 세미오버, 오버 등
  final String? material;
  final String? season; // 봄, 여름, 가을, 겨울
  final String? notes;
  final DateTime createdAt;
  final DateTime updatedAt;

  Clothing({
    required this.id,
    required this.name,
    this.imagePath,
    required this.category,
    this.subCategory,
    this.brand,
    this.size,
    this.price,
    this.purchasePlace,
    this.color,
    this.style,
    this.fit,
    this.material,
    this.season,
    this.notes,
    required this.createdAt,
    required this.updatedAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'imagePath': imagePath,
      'category': category,
      'subCategory': subCategory,
      'brand': brand,
      'size': size,
      'price': price,
      'purchasePlace': purchasePlace,
      'color': color,
      'style': style,
      'fit': fit,
      'material': material,
      'season': season,
      'notes': notes,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
    };
  }

  factory Clothing.fromMap(Map<String, dynamic> map) {
    return Clothing(
      id: map['id'] as String,
      name: map['name'] as String,
      imagePath: map['imagePath'] as String?,
      category: map['category'] as String,
      subCategory: map['subCategory'] as String?,
      brand: map['brand'] as String?,
      size: map['size'] as String?,
      price: map['price'] != null ? (map['price'] as num).toDouble() : null,
      purchasePlace: map['purchasePlace'] as String?,
      color: map['color'] as String?,
      style: map['style'] as String?,
      fit: map['fit'] as String?,
      material: map['material'] as String?,
      season: map['season'] as String?,
      notes: map['notes'] as String?,
      createdAt: DateTime.parse(map['createdAt'] as String),
      updatedAt: DateTime.parse(map['updatedAt'] as String),
    );
  }

  Clothing copyWith({
    String? id,
    String? name,
    String? imagePath,
    String? category,
    String? subCategory,
    String? brand,
    String? size,
    double? price,
    String? purchasePlace,
    String? color,
    String? style,
    String? fit,
    String? material,
    String? season,
    String? notes,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return Clothing(
      id: id ?? this.id,
      name: name ?? this.name,
      imagePath: imagePath ?? this.imagePath,
      category: category ?? this.category,
      subCategory: subCategory ?? this.subCategory,
      brand: brand ?? this.brand,
      size: size ?? this.size,
      price: price ?? this.price,
      purchasePlace: purchasePlace ?? this.purchasePlace,
      color: color ?? this.color,
      style: style ?? this.style,
      fit: fit ?? this.fit,
      material: material ?? this.material,
      season: season ?? this.season,
      notes: notes ?? this.notes,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}

