import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:nilkas/features/clients/data/client_model.dart';
import 'package:nilkas/features/clients/data/clients_repository.dart';
import 'package:nilkas/core/db/app_db.dart';
import 'package:path_provider_platform_interface/path_provider_platform_interface.dart';
import 'dart:io';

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
    // Inicializar FFI para pruebas
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
  });

  setUp(() async {
    await AppDb.resetForTests();
    await AppDb.database; // Forzar creación limpia por prueba
  });

  tearDown(() async {
    // In-memory database automatically cleaned up
  });

  group('CRUD Operations', () {
    test('create() debe crear un cliente correctamente', () async {
      final client = ClientModel(
        nombre: 'Juan Pérez',
        telefono: '809-555-1234',
        direccion: 'Calle Principal #123',
        rnc: '123-45678-9',
        cedula: '001-1234567-8',
        isActive: true,
        hasCredit: false,
        createdAtMs: DateTime.now().millisecondsSinceEpoch,
        updatedAtMs: DateTime.now().millisecondsSinceEpoch,
      );

      final id = await ClientsRepository.create(client);

      expect(id, greaterThan(0));

      final created = await ClientsRepository.getById(id);
      expect(created, isNotNull);
      expect(created!.nombre, equals('Juan Pérez'));
      expect(created.telefono, equals('809-555-1234'));
      expect(created.isActive, isTrue);
      expect(created.hasCredit, isFalse);
    });

    test('update() debe actualizar un cliente existente', () async {
      final client = ClientModel(
        nombre: 'María García',
        telefono: '809-555-5678',
        isActive: true,
        hasCredit: false,
        createdAtMs: DateTime.now().millisecondsSinceEpoch,
        updatedAtMs: DateTime.now().millisecondsSinceEpoch,
      );

      final id = await ClientsRepository.create(client);
      final updated = client.copyWith(
        id: id,
        nombre: 'María García Pérez',
        hasCredit: true,
      );

      final result = await ClientsRepository.update(updated);

      expect(result, greaterThan(0));

      final retrieved = await ClientsRepository.getById(id);
      expect(retrieved!.nombre, equals('María García Pérez'));
      expect(retrieved.hasCredit, isTrue);
    });

    test('delete() debe marcar cliente como eliminado (soft delete)', () async {
      final client = ClientModel(
        nombre: 'Carlos López',
        isActive: true,
        hasCredit: false,
        createdAtMs: DateTime.now().millisecondsSinceEpoch,
        updatedAtMs: DateTime.now().millisecondsSinceEpoch,
      );

      final id = await ClientsRepository.create(client);
      await ClientsRepository.delete(id);

      final deleted = await ClientsRepository.getById(id);
      expect(deleted, isNotNull);
      expect(deleted!.isDeleted, isTrue);
      expect(deleted.deletedAtMs, isNotNull);
    });

    test('restore() debe restaurar un cliente eliminado', () async {
      final client = ClientModel(
        nombre: 'Ana Rodríguez',
        isActive: true,
        hasCredit: false,
        createdAtMs: DateTime.now().millisecondsSinceEpoch,
        updatedAtMs: DateTime.now().millisecondsSinceEpoch,
      );

      final id = await ClientsRepository.create(client);
      await ClientsRepository.delete(id);
      await ClientsRepository.restore(id);

      final restored = await ClientsRepository.getById(id);
      expect(restored, isNotNull);
      expect(restored!.isDeleted, isFalse);
      expect(restored.deletedAtMs, isNull);
    });
  });

  group('Toggle Operations', () {
    test('toggleActive() debe cambiar el estado activo', () async {
      final client = ClientModel(
        nombre: 'Pedro Martínez',
        isActive: true,
        hasCredit: false,
        createdAtMs: DateTime.now().millisecondsSinceEpoch,
        updatedAtMs: DateTime.now().millisecondsSinceEpoch,
      );

      final id = await ClientsRepository.create(client);

      await ClientsRepository.toggleActive(id, false);
      var updated = await ClientsRepository.getById(id);
      expect(updated!.isActive, isFalse);

      await ClientsRepository.toggleActive(id, true);
      updated = await ClientsRepository.getById(id);
      expect(updated!.isActive, isTrue);
    });

    test('toggleCredit() debe cambiar el estado de crédito', () async {
      final client = ClientModel(
        nombre: 'Luisa Fernández',
        isActive: true,
        hasCredit: false,
        createdAtMs: DateTime.now().millisecondsSinceEpoch,
        updatedAtMs: DateTime.now().millisecondsSinceEpoch,
      );

      final id = await ClientsRepository.create(client);

      await ClientsRepository.toggleCredit(id, true);
      var updated = await ClientsRepository.getById(id);
      expect(updated!.hasCredit, isTrue);

      await ClientsRepository.toggleCredit(id, false);
      updated = await ClientsRepository.getById(id);
      expect(updated!.hasCredit, isFalse);
    });
  });

  group('Filtering and Search', () {
    setUp(() async {
      // Crear datos de prueba
      await ClientsRepository.create(ClientModel(
        nombre: 'Cliente Activo 1',
        telefono: '809-111-1111',
        isActive: true,
        hasCredit: true,
        createdAtMs: DateTime(2024, 1, 1).millisecondsSinceEpoch,
        updatedAtMs: DateTime(2024, 1, 1).millisecondsSinceEpoch,
      ));

      await ClientsRepository.create(ClientModel(
        nombre: 'Cliente Activo 2',
        telefono: '809-222-2222',
        isActive: true,
        hasCredit: false,
        createdAtMs: DateTime(2024, 2, 1).millisecondsSinceEpoch,
        updatedAtMs: DateTime(2024, 2, 1).millisecondsSinceEpoch,
      ));

      await ClientsRepository.create(ClientModel(
        nombre: 'Cliente Inactivo',
        telefono: '809-333-3333',
        isActive: false,
        hasCredit: false,
        createdAtMs: DateTime(2024, 3, 1).millisecondsSinceEpoch,
        updatedAtMs: DateTime(2024, 3, 1).millisecondsSinceEpoch,
      ));

      final deletedId = await ClientsRepository.create(ClientModel(
        nombre: 'Cliente Eliminado',
        telefono: '809-444-4444',
        isActive: true,
        hasCredit: false,
        createdAtMs: DateTime(2024, 4, 1).millisecondsSinceEpoch,
        updatedAtMs: DateTime(2024, 4, 1).millisecondsSinceEpoch,
      ));
      await ClientsRepository.delete(deletedId);
    });

    test('list() debe retornar todos los clientes activos por defecto', () async {
      final clients = await ClientsRepository.list();
      expect(clients.length, equals(3));
      expect(clients.every((c) => !c.isDeleted), isTrue);
    });

    test('list() con query debe filtrar por nombre', () async {
      final clients = await ClientsRepository.list(query: 'Activo 1');
      expect(clients.length, equals(1));
      expect(clients.first.nombre, equals('Cliente Activo 1'));
    });

    test('list() con query debe filtrar por teléfono', () async {
      final clients = await ClientsRepository.list(query: '809-222');
      expect(clients.length, equals(1));
      expect(clients.first.telefono, equals('809-222-2222'));
    });

    test('list() con isActive=true debe retornar solo activos', () async {
      final clients = await ClientsRepository.list(isActive: true);
      expect(clients.length, equals(2));
      expect(clients.every((c) => c.isActive), isTrue);
    });

    test('list() con isActive=false debe retornar solo inactivos', () async {
      final clients = await ClientsRepository.list(isActive: false);
      expect(clients.length, equals(1));
      expect(clients.first.isActive, isFalse);
    });

    test('list() con hasCredit=true debe retornar solo con crédito', () async {
      final clients = await ClientsRepository.list(hasCredit: true);
      expect(clients.length, equals(1));
      expect(clients.first.hasCredit, isTrue);
    });

    test('list() con hasCredit=false debe retornar solo sin crédito', () async {
      final clients = await ClientsRepository.list(hasCredit: false);
      expect(clients.length, equals(2));
      expect(clients.every((c) => !c.hasCredit), isTrue);
    });

    test('list() con rango de fechas debe filtrar correctamente', () async {
      final from = DateTime(2024, 1, 15).millisecondsSinceEpoch;
      final to = DateTime(2024, 2, 15).millisecondsSinceEpoch;

      final clients = await ClientsRepository.list(
        createdFromMs: from,
        createdToMs: to,
      );

      expect(clients.length, equals(1));
      expect(clients.first.nombre, equals('Cliente Activo 2'));
    });

    test('list() con includeDeleted=true debe incluir eliminados', () async {
      final clients = await ClientsRepository.list(includeDeleted: true);
      expect(clients.length, equals(4));
      expect(clients.any((c) => c.isDeleted), isTrue);
    });

    test('list() con orderBy=old debe ordenar de más antiguo a reciente', () async {
      final clients = await ClientsRepository.list(orderBy: 'old');
      expect(clients.length, greaterThan(1));
      expect(
        clients.first.createdAtMs <= clients.last.createdAtMs,
        isTrue,
      );
    });

    test('list() con orderBy=name debe ordenar alfabéticamente', () async {
      final clients = await ClientsRepository.list(orderBy: 'name');
      expect(clients.length, greaterThan(1));

      // Verificar orden alfabético
      for (var i = 0; i < clients.length - 1; i++) {
        expect(
          clients[i].nombre.compareTo(clients[i + 1].nombre) <= 0,
          isTrue,
        );
      }
    });

    test('list() con múltiples filtros debe aplicarlos todos', () async {
      final clients = await ClientsRepository.list(
        query: 'Activo',
        isActive: true,
        hasCredit: false,
      );

      expect(clients.length, equals(1));
      expect(clients.first.nombre, equals('Cliente Activo 2'));
      expect(clients.first.isActive, isTrue);
      expect(clients.first.hasCredit, isFalse);
    });

    test('list() con limit debe limitar resultados', () async {
      final clients = await ClientsRepository.list(limit: 2);
      expect(clients.length, equals(2));
    });
  });

  group('Búsquedas específicas', () {
    test('getById() debe retornar cliente por ID', () async {
      final client = ClientModel(
        nombre: 'Test Cliente',
        isActive: true,
        hasCredit: false,
        createdAtMs: DateTime.now().millisecondsSinceEpoch,
        updatedAtMs: DateTime.now().millisecondsSinceEpoch,
      );

      final id = await ClientsRepository.create(client);
      final found = await ClientsRepository.getById(id);

      expect(found, isNotNull);
      expect(found!.id, equals(id));
      expect(found.nombre, equals('Test Cliente'));
    });

    test('getById() debe retornar null si no existe', () async {
      final found = await ClientsRepository.getById(99999);
      expect(found, isNull);
    });

    test('getByPhone() debe retornar cliente por teléfono', () async {
      final client = ClientModel(
        nombre: 'Test Phone',
        telefono: '809-999-9999',
        isActive: true,
        hasCredit: false,
        createdAtMs: DateTime.now().millisecondsSinceEpoch,
        updatedAtMs: DateTime.now().millisecondsSinceEpoch,
      );

      await ClientsRepository.create(client);
      final found = await ClientsRepository.getByPhone('809-999-9999');

      expect(found, isNotNull);
      expect(found!.telefono, equals('809-999-9999'));
    });

    test('getByPhone() debe retornar null si no existe', () async {
      final found = await ClientsRepository.getByPhone('555-555-5555');
      expect(found, isNull);
    });
  });
}
