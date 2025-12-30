import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import 'license_models.dart';

/// Servicio para almacenar y recuperar información de licencia localmente
class LicenseStorage {
  static const String _licenseKey = 'license_info';
  static const String _licenseKeyOnly = 'license_key_only';
  static const String _deviceIdKey = 'device_id';

  /// Guarda la información de licencia y el ID del dispositivo
  static Future<void> saveLicense(LicenseInfo info, String deviceId) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final jsonString = jsonEncode(info.toJson());
      await prefs.setString(_licenseKey, jsonString);
      await prefs.setString(_licenseKeyOnly, info.licenseKey);
      await prefs.setString(_deviceIdKey, deviceId);
    } catch (e) {
      throw Exception('Error al guardar la licencia: $e');
    }
  }

  /// Carga únicamente la clave de licencia guardada.
  ///
  /// Esto permite seguir consultando `/api/licenses/check` aunque el JSON completo
  /// haya sido limpiado (por ejemplo, cuando la demo expira).
  static Future<String?> loadLicenseKey() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final keyOnly = prefs.getString(_licenseKeyOnly);
      if (keyOnly != null && keyOnly.trim().isNotEmpty) {
        return keyOnly;
      }

      final license = await loadLicense();
      if (license == null) return null;
      return license.licenseKey;
    } catch (e) {
      throw Exception('Error al cargar la clave de licencia: $e');
    }
  }

  /// Carga la información de licencia guardada
  /// Devuelve null si no hay licencia guardada
  static Future<LicenseInfo?> loadLicense() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final jsonString = prefs.getString(_licenseKey);
      
      if (jsonString == null) {
        return null;
      }

      final json = jsonDecode(jsonString) as Map<String, dynamic>;
      return LicenseInfo.fromJson(json);
    } catch (e) {
      throw Exception('Error al cargar la licencia: $e');
    }
  }

  /// Carga el ID del dispositivo guardado
  static Future<String?> loadDeviceId() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      return prefs.getString(_deviceIdKey);
    } catch (e) {
      throw Exception('Error al cargar el ID del dispositivo: $e');
    }
  }

  /// Limpia los datos de licencia guardados
  static Future<void> clearLicense() async {
    try {
      final prefs = await SharedPreferences.getInstance();

      // Migración defensiva: si venimos de una versión vieja que solo guardaba
      // `license_info`, preservar la clave antes de eliminar el JSON.
      final existingKeyOnly = prefs.getString(_licenseKeyOnly);
      if (existingKeyOnly == null || existingKeyOnly.trim().isEmpty) {
        final jsonString = prefs.getString(_licenseKey);
        if (jsonString != null && jsonString.trim().isNotEmpty) {
          try {
            final json = jsonDecode(jsonString) as Map<String, dynamic>;
            final keyFromJson = json['license_key'] as String?;
            if (keyFromJson != null && keyFromJson.trim().isNotEmpty) {
              await prefs.setString(_licenseKeyOnly, keyFromJson);
            }
          } catch (_) {
            // Ignorar: si el JSON está corrupto, igual se elimina.
          }
        }
      }

      await prefs.remove(_licenseKey);
      // No eliminar el device_id, se reutiliza
    } catch (e) {
      throw Exception('Error al limpiar la licencia: $e');
    }
  }

  /// Limpia completamente los datos de licencia y device ID
  static Future<void> clearAll() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove(_licenseKey);
      await prefs.remove(_licenseKeyOnly);
      await prefs.remove(_deviceIdKey);
    } catch (e) {
      throw Exception('Error al limpiar datos de licencia: $e');
    }
  }
}
