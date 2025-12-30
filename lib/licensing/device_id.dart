import 'package:shared_preferences/shared_preferences.dart';
import 'package:uuid/uuid.dart';
import 'license_storage.dart';

/// Servicio para gestionar el ID único del dispositivo
class DeviceIdManager {
  static const String _deviceIdKey = 'device_id';

  /// Obtiene o genera el ID del dispositivo
  /// Si ya existe guardado, lo devuelve
  /// Si no existe, genera uno nuevo, lo guarda y lo devuelve
  static Future<String> getDeviceId() async {
    try {
      // Intentar cargar desde license_storage
      final savedDeviceId = await LicenseStorage.loadDeviceId();
      if (savedDeviceId != null && savedDeviceId.isNotEmpty) {
        return savedDeviceId;
      }

      // Si no existe, intentar desde preferences directamente
      final prefs = await SharedPreferences.getInstance();
      final existingId = prefs.getString(_deviceIdKey);
      if (existingId != null && existingId.isNotEmpty) {
        return existingId;
      }

      // Generar nuevo ID usando UUID v4
      const uuid = Uuid();
      final newDeviceId = uuid.v4();

      // Guardar el nuevo ID
      await prefs.setString(_deviceIdKey, newDeviceId);

      return newDeviceId;
    } catch (e) {
      throw Exception('Error al obtener o generar el ID del dispositivo: $e');
    }
  }

  /// Obtiene el ID del dispositivo actual sin generarlo si no existe
  static Future<String?> getCurrentDeviceId() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      return prefs.getString(_deviceIdKey);
    } catch (e) {
      throw Exception('Error al obtener el ID del dispositivo: $e');
    }
  }
}
