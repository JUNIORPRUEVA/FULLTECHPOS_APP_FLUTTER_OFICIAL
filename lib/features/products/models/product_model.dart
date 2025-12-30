/// Modelo de Producto
class ProductModel {
  final int? id;
  final String code;
  final String name;
  final String? imagePath;
  final int? categoryId;
  final int? supplierId;
  final double purchasePrice;
  final double salePrice;
  final double stock;
  final double stockMin;
  final bool isActive;
  final int? deletedAtMs;
  final int createdAtMs;
  final int updatedAtMs;

  ProductModel({
    this.id,
    required this.code,
    required this.name,
    this.imagePath,
    this.categoryId,
    this.supplierId,
    this.purchasePrice = 0.0,
    this.salePrice = 0.0,
    this.stock = 0.0,
    this.stockMin = 0.0,
    this.isActive = true,
    this.deletedAtMs,
    required this.createdAtMs,
    required this.updatedAtMs,
  });

  /// Crea desde mapa (base de datos)
  factory ProductModel.fromMap(Map<String, dynamic> map) {
    return ProductModel(
      id: map['id'] as int?,
      code: map['code'] as String,
      name: map['name'] as String,
      imagePath: map['image_path'] as String?,
      categoryId: map['category_id'] as int?,
      supplierId: map['supplier_id'] as int?,
      purchasePrice: (map['purchase_price'] as num?)?.toDouble() ?? 0.0,
      salePrice: (map['sale_price'] as num?)?.toDouble() ?? 0.0,
      stock: (map['stock'] as num?)?.toDouble() ?? 0.0,
      stockMin: (map['stock_min'] as num?)?.toDouble() ?? 0.0,
      isActive: (map['is_active'] as int) == 1,
      deletedAtMs: map['deleted_at_ms'] as int?,
      createdAtMs: map['created_at_ms'] as int,
      updatedAtMs: map['updated_at_ms'] as int,
    );
  }

  /// Convierte a mapa (para base de datos)
  Map<String, dynamic> toMap() {
    return {
      if (id != null) 'id': id,
      'code': code,
      'name': name,
      'image_path': imagePath,
      'category_id': categoryId,
      'supplier_id': supplierId,
      'purchase_price': purchasePrice,
      'sale_price': salePrice,
      'stock': stock,
      'stock_min': stockMin,
      'is_active': isActive ? 1 : 0,
      'deleted_at_ms': deletedAtMs,
      'created_at_ms': createdAtMs,
      'updated_at_ms': updatedAtMs,
    };
  }

  /// Copia con modificaciones
  ProductModel copyWith({
    int? id,
    String? code,
    String? name,
    String? imagePath,
    int? categoryId,
    int? supplierId,
    double? purchasePrice,
    double? salePrice,
    double? stock,
    double? stockMin,
    bool? isActive,
    int? deletedAtMs,
    int? createdAtMs,
    int? updatedAtMs,
  }) {
    return ProductModel(
      id: id ?? this.id,
      code: code ?? this.code,
      name: name ?? this.name,
      imagePath: imagePath ?? this.imagePath,
      categoryId: categoryId ?? this.categoryId,
      supplierId: supplierId ?? this.supplierId,
      purchasePrice: purchasePrice ?? this.purchasePrice,
      salePrice: salePrice ?? this.salePrice,
      stock: stock ?? this.stock,
      stockMin: stockMin ?? this.stockMin,
      isActive: isActive ?? this.isActive,
      deletedAtMs: deletedAtMs ?? this.deletedAtMs,
      createdAtMs: createdAtMs ?? this.createdAtMs,
      updatedAtMs: updatedAtMs ?? this.updatedAtMs,
    );
  }

  /// Si está eliminado (soft delete)
  bool get isDeleted => deletedAtMs != null;

  /// Si tiene stock bajo
  bool get hasLowStock => stock <= stockMin && stock > 0;

  /// Si está agotado
  bool get isOutOfStock => stock <= 0;

  /// Margen de ganancia
  double get profit => salePrice - purchasePrice;

  /// Porcentaje de margen
  double get profitPercentage =>
      purchasePrice > 0 ? (profit / purchasePrice) * 100 : 0;

  /// Valor del inventario de este producto
  double get inventoryValue => stock * purchasePrice;

  /// Valor potencial de venta de este producto
  double get potentialRevenue => stock * salePrice;

  /// Fecha de creación
  DateTime get createdAt => DateTime.fromMillisecondsSinceEpoch(createdAtMs);

  /// Fecha de actualización
  DateTime get updatedAt => DateTime.fromMillisecondsSinceEpoch(updatedAtMs);

  /// Fecha de eliminación (si existe)
  DateTime? get deletedAt => deletedAtMs != null
      ? DateTime.fromMillisecondsSinceEpoch(deletedAtMs!)
      : null;

  @override
  String toString() {
    return 'ProductModel(id: $id, code: $code, name: $name, stock: $stock, salePrice: $salePrice, isActive: $isActive)';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;

    return other is ProductModel &&
        other.id == id &&
        other.code == code &&
        other.name == name &&
      other.imagePath == imagePath &&
        other.categoryId == categoryId &&
        other.supplierId == supplierId &&
        other.purchasePrice == purchasePrice &&
        other.salePrice == salePrice &&
        other.stock == stock &&
        other.stockMin == stockMin &&
        other.isActive == isActive &&
        other.deletedAtMs == deletedAtMs &&
        other.createdAtMs == createdAtMs &&
        other.updatedAtMs == updatedAtMs;
  }

  @override
  int get hashCode {
    return id.hashCode ^
        code.hashCode ^
        name.hashCode ^
        imagePath.hashCode ^
        categoryId.hashCode ^
        supplierId.hashCode ^
        purchasePrice.hashCode ^
        salePrice.hashCode ^
        stock.hashCode ^
        stockMin.hashCode ^
        isActive.hashCode ^
        deletedAtMs.hashCode ^
        createdAtMs.hashCode ^
        updatedAtMs.hashCode;
  }
}
