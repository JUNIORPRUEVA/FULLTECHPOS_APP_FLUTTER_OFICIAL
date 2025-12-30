import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:path_provider_platform_interface/path_provider_platform_interface.dart';
import 'dart:io';

import 'package:nilkas/core/db/app_db.dart';
import 'package:nilkas/features/products/data/categories_repository.dart';
import 'package:nilkas/features/products/data/products_repository.dart';
import 'package:nilkas/features/products/data/stock_repository.dart';
import 'package:nilkas/features/products/data/suppliers_repository.dart';
import 'package:nilkas/features/products/models/category_model.dart';
import 'package:nilkas/features/products/models/product_model.dart';
import 'package:nilkas/features/products/models/stock_movement_model.dart';
import 'package:nilkas/features/products/models/supplier_model.dart';

class _FakePathProvider extends PathProviderPlatform {
  @override
  Future<String?> getApplicationDocumentsPath() async {
    final dir = await Directory.systemTemp.createTemp('nilkas_test_docs');
    return dir.path;
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  PathProviderPlatform.instance = _FakePathProvider();

  setUpAll(() {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
  });

  late CategoriesRepository categoriesRepo;
  late SuppliersRepository suppliersRepo;
  late ProductsRepository productsRepo;
  late StockRepository stockRepo;

  setUp(() async {
    await AppDb.resetForTests();
    
    // Initialize repositories
    categoriesRepo = CategoriesRepository();
    suppliersRepo = SuppliersRepository();
    productsRepo = ProductsRepository();
    stockRepo = StockRepository();
    
    // Ensure database is initialized
    await AppDb.database;
  });

  tearDown(() async {
    // Limpieza por prueba se hace en setUp() via resetForTests()
  });

  group('Categories Repository Tests', () {
    test('Create and retrieve category', () async {
      final category = CategoryModel(
        name: 'Electrónicos',
        createdAtMs: DateTime.now().millisecondsSinceEpoch,
        updatedAtMs: DateTime.now().millisecondsSinceEpoch,
      );

      final id = await categoriesRepo.create(category);
      expect(id, greaterThan(0));

      final retrieved = await categoriesRepo.getById(id);
      expect(retrieved, isNotNull);
      expect(retrieved!.name, 'Electrónicos');
      expect(retrieved.isActive, true);
    });

    test('Update category', () async {
      final category = CategoryModel(
        name: 'Test Category',
        createdAtMs: DateTime.now().millisecondsSinceEpoch,
        updatedAtMs: DateTime.now().millisecondsSinceEpoch,
      );

      final id = await categoriesRepo.create(category);
      final retrieved = await categoriesRepo.getById(id);

      final updated = retrieved!.copyWith(name: 'Updated Category');
      await categoriesRepo.update(updated);

      final afterUpdate = await categoriesRepo.getById(id);
      expect(afterUpdate!.name, 'Updated Category');
    });

    test('Soft delete and restore category', () async {
      final category = CategoryModel(
        name: 'Delete Test',
        createdAtMs: DateTime.now().millisecondsSinceEpoch,
        updatedAtMs: DateTime.now().millisecondsSinceEpoch,
      );

      final id = await categoriesRepo.create(category);
      
      await categoriesRepo.softDelete(id);
      final deleted = await categoriesRepo.getById(id);
      expect(deleted!.isDeleted, true);

      await categoriesRepo.restore(id);
      final restored = await categoriesRepo.getById(id);
      expect(restored!.isDeleted, false);
    });

    test('Toggle active status', () async {
      final category = CategoryModel(
        name: 'Active Test',
        createdAtMs: DateTime.now().millisecondsSinceEpoch,
        updatedAtMs: DateTime.now().millisecondsSinceEpoch,
      );

      final id = await categoriesRepo.create(category);
      
      await categoriesRepo.toggleActive(id, false);
      final inactive = await categoriesRepo.getById(id);
      expect(inactive!.isActive, false);

      await categoriesRepo.toggleActive(id, true);
      final active = await categoriesRepo.getById(id);
      expect(active!.isActive, true);
    });
  });

  group('Suppliers Repository Tests', () {
    test('Create and retrieve supplier', () async {
      final supplier = SupplierModel(
        name: 'Proveedor ABC',
        phone: '809-555-1234',
        note: 'Proveedor de prueba',
        createdAtMs: DateTime.now().millisecondsSinceEpoch,
        updatedAtMs: DateTime.now().millisecondsSinceEpoch,
      );

      final id = await suppliersRepo.create(supplier);
      expect(id, greaterThan(0));

      final retrieved = await suppliersRepo.getById(id);
      expect(retrieved, isNotNull);
      expect(retrieved!.name, 'Proveedor ABC');
      expect(retrieved.phone, '809-555-1234');
    });

    test('Search suppliers', () async {
      await suppliersRepo.create(SupplierModel(
        name: 'Supplier One',
        phone: '111-111-1111',
        createdAtMs: DateTime.now().millisecondsSinceEpoch,
        updatedAtMs: DateTime.now().millisecondsSinceEpoch,
      ));

      await suppliersRepo.create(SupplierModel(
        name: 'Supplier Two',
        phone: '222-222-2222',
        createdAtMs: DateTime.now().millisecondsSinceEpoch,
        updatedAtMs: DateTime.now().millisecondsSinceEpoch,
      ));

      final results = await suppliersRepo.search('One');
      expect(results.length, 1);
      expect(results.first.name, 'Supplier One');
    });
  });

  group('Products Repository Tests', () {
    late int categoryId;
    late int supplierId;

    setUp(() async {
      // Create test category and supplier
      final category = CategoryModel(
        name: 'Test Category',
        createdAtMs: DateTime.now().millisecondsSinceEpoch,
        updatedAtMs: DateTime.now().millisecondsSinceEpoch,
      );
      categoryId = await categoriesRepo.create(category);

      final supplier = SupplierModel(
        name: 'Test Supplier',
        createdAtMs: DateTime.now().millisecondsSinceEpoch,
        updatedAtMs: DateTime.now().millisecondsSinceEpoch,
      );
      supplierId = await suppliersRepo.create(supplier);
    });

    test('Create product with unique code', () async {
      final product = ProductModel(
        code: 'PROD001',
        name: 'Producto Test',
        categoryId: categoryId,
        supplierId: supplierId,
        purchasePrice: 100.0,
        salePrice: 150.0,
        stock: 10.0,
        stockMin: 5.0,
        createdAtMs: DateTime.now().millisecondsSinceEpoch,
        updatedAtMs: DateTime.now().millisecondsSinceEpoch,
      );

      final id = await productsRepo.create(product);
      expect(id, greaterThan(0));

      final retrieved = await productsRepo.getById(id);
      expect(retrieved, isNotNull);
      expect(retrieved!.code, 'PROD001');
      expect(retrieved.profit, 50.0);
      expect(retrieved.profitPercentage, 50.0);
    });

    test('Duplicate code should throw error', () async {
      final product1 = ProductModel(
        code: 'DUP001',
        name: 'Product 1',
        purchasePrice: 100.0,
        salePrice: 150.0,
        createdAtMs: DateTime.now().millisecondsSinceEpoch,
        updatedAtMs: DateTime.now().millisecondsSinceEpoch,
      );

      await productsRepo.create(product1);

      final product2 = ProductModel(
        code: 'DUP001',
        name: 'Product 2',
        purchasePrice: 200.0,
        salePrice: 250.0,
        createdAtMs: DateTime.now().millisecondsSinceEpoch,
        updatedAtMs: DateTime.now().millisecondsSinceEpoch,
      );

      expect(
        () => productsRepo.create(product2),
        throwsA(isA<ArgumentError>()),
      );
    });

    test('Filter products by category', () async {
      final product1 = ProductModel(
        code: 'CAT001',
        name: 'Product in Category',
        categoryId: categoryId,
        purchasePrice: 100.0,
        salePrice: 150.0,
        createdAtMs: DateTime.now().millisecondsSinceEpoch,
        updatedAtMs: DateTime.now().millisecondsSinceEpoch,
      );

      final product2 = ProductModel(
        code: 'NOCAT001',
        name: 'Product without Category',
        purchasePrice: 100.0,
        salePrice: 150.0,
        createdAtMs: DateTime.now().millisecondsSinceEpoch,
        updatedAtMs: DateTime.now().millisecondsSinceEpoch,
      );

      await productsRepo.create(product1);
      await productsRepo.create(product2);

      final filtered = await productsRepo.getAll(
        filters: ProductFilters(categoryId: categoryId),
      );

      expect(filtered.length, 1);
      expect(filtered.first.code, 'CAT001');
    });

    test('Get low stock products', () async {
      final lowStockProduct = ProductModel(
        code: 'LOW001',
        name: 'Low Stock Product',
        stock: 3.0,
        stockMin: 5.0,
        purchasePrice: 100.0,
        salePrice: 150.0,
        createdAtMs: DateTime.now().millisecondsSinceEpoch,
        updatedAtMs: DateTime.now().millisecondsSinceEpoch,
      );

      await productsRepo.create(lowStockProduct);

      final lowStockProducts = await productsRepo.getLowStock();
      expect(lowStockProducts.length, greaterThan(0));
      expect(lowStockProducts.any((p) => p.code == 'LOW001'), true);
    });

    test('Get out of stock products', () async {
      final outOfStockProduct = ProductModel(
        code: 'OUT001',
        name: 'Out of Stock Product',
        stock: 0.0,
        stockMin: 5.0,
        purchasePrice: 100.0,
        salePrice: 150.0,
        createdAtMs: DateTime.now().millisecondsSinceEpoch,
        updatedAtMs: DateTime.now().millisecondsSinceEpoch,
      );

      await productsRepo.create(outOfStockProduct);

      final outOfStockProducts = await productsRepo.getOutOfStock();
      expect(outOfStockProducts.length, greaterThan(0));
      expect(outOfStockProducts.any((p) => p.code == 'OUT001'), true);
    });

    test('Calculate inventory metrics', () async {
      final product1 = ProductModel(
        code: 'METRIC001',
        name: 'Product 1',
        stock: 10.0,
        purchasePrice: 100.0,
        salePrice: 150.0,
        createdAtMs: DateTime.now().millisecondsSinceEpoch,
        updatedAtMs: DateTime.now().millisecondsSinceEpoch,
      );

      final product2 = ProductModel(
        code: 'METRIC002',
        name: 'Product 2',
        stock: 5.0,
        purchasePrice: 200.0,
        salePrice: 300.0,
        createdAtMs: DateTime.now().millisecondsSinceEpoch,
        updatedAtMs: DateTime.now().millisecondsSinceEpoch,
      );

      await productsRepo.create(product1);
      await productsRepo.create(product2);

      final totalValue = await productsRepo.calculateTotalInventoryValue();
      final totalRevenue = await productsRepo.calculateTotalPotentialRevenue();
      final totalProfit = await productsRepo.calculateTotalPotentialProfit();

      expect(totalValue, greaterThan(0));
      expect(totalRevenue, greaterThan(totalValue));
      expect(totalProfit, greaterThan(0));
    });
  });

  group('Stock Repository Tests', () {
    late int productId;

    setUp(() async {
      // Create test product
      final product = ProductModel(
        code: 'STOCK001',
        name: 'Stock Test Product',
        stock: 100.0,
        stockMin: 10.0,
        purchasePrice: 100.0,
        salePrice: 150.0,
        createdAtMs: DateTime.now().millisecondsSinceEpoch,
        updatedAtMs: DateTime.now().millisecondsSinceEpoch,
      );

      productId = await productsRepo.create(product);
    });

    test('Record stock input', () async {
      await stockRepo.recordInput(
        productId: productId,
        quantity: 50.0,
        note: 'Purchase from supplier',
      );

      final product = await productsRepo.getById(productId);
      expect(product!.stock, 150.0);

      final movements = await stockRepo.getByProductId(productId);
      expect(movements.length, 1);
      expect(movements.first.type, StockMovementType.input);
      expect(movements.first.quantity, 50.0);
    });

    test('Record stock output', () async {
      await stockRepo.recordOutput(
        productId: productId,
        quantity: 30.0,
        note: 'Sale',
      );

      final product = await productsRepo.getById(productId);
      expect(product!.stock, 70.0);

      final movements = await stockRepo.getByProductId(productId);
      expect(movements.length, 1);
      expect(movements.first.type, StockMovementType.output);
    });

    test('Set stock to specific value', () async {
      await stockRepo.setStock(
        productId: productId,
        newStock: 250.0,
        note: 'Inventory adjustment',
      );

      final product = await productsRepo.getById(productId);
      expect(product!.stock, 250.0);

      final movements = await stockRepo.getByProductId(productId);
      expect(movements.length, 1);
      expect(movements.first.type, StockMovementType.adjust);
    });

    test('Prevent negative stock on output', () async {
      expect(
        () => stockRepo.recordOutput(
          productId: productId,
          quantity: 150.0,
          note: 'Too much',
        ),
        throwsA(isA<ArgumentError>()),
      );
    });

    test('Transaction safety - stock update and movement creation', () async {
      final initialStock = (await productsRepo.getById(productId))!.stock;
      
      try {
        await stockRepo.adjustStock(
          productId: productId,
          type: StockMovementType.input,
          quantity: 25.0,
          note: 'Test transaction',
        );
      } catch (e) {
        // Should not fail
        fail('Transaction should not fail');
      }

      final finalStock = (await productsRepo.getById(productId))!.stock;
      final movements = await stockRepo.getByProductId(productId);

      expect(finalStock, initialStock + 25.0);
      expect(movements.length, 1);
    });
  });
}
