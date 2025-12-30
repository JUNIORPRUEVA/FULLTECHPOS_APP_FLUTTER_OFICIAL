/// Modelo de producto
/// TODO: Implementar modelo completo
class ProductModel {
  final int? id;
  final String nombre;
  final String? codigo;
  final double precio;
  final int stock;
  final int createdAtMs;
  final int updatedAtMs;

  ProductModel({
    this.id,
    required this.nombre,
    this.codigo,
    required this.precio,
    required this.stock,
    required this.createdAtMs,
    required this.updatedAtMs,
  });

  factory ProductModel.fromMap(Map<String, dynamic> map) {
    return ProductModel(
      id: map['id'] as int?,
      nombre: map['nombre'] as String,
      codigo: map['codigo'] as String?,
      precio: map['precio'] as double,
      stock: map['stock'] as int,
      createdAtMs: map['created_at_ms'] as int,
      updatedAtMs: map['updated_at_ms'] as int,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      if (id != null) 'id': id,
      'nombre': nombre,
      'codigo': codigo,
      'precio': precio,
      'stock': stock,
      'created_at_ms': createdAtMs,
      'updated_at_ms': updatedAtMs,
    };
  }
}
