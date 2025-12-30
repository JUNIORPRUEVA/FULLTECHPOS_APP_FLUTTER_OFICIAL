import 'dart:convert';
import 'package:http/http.dart' as http;
import '../core/constants/api_config.dart' as api_config;
import 'license_models.dart';

/// Servicio HTTP para comunicarse con la API de licencias
class LicenseApiService {
  final http.Client client;

  LicenseApiService({http.Client? client}) : client = client ?? http.Client();

  /// Endpoint base para licencias
  String get _licenseBaseUrl => '${api_config.ApiConfig.baseUrl}/api/licenses';

  /// Activa una licencia en el servidor
  /// 
  /// Parámetros:
  /// - [licenseKey]: Clave de la licencia a activar
  /// - [deviceId]: ID único del dispositivo
  /// 
  /// Retorna: [LicenseInfo] con los datos de la licencia activada
  /// 
  /// Lanza [LicenseException] si hay error
  Future<LicenseInfo> activate(String licenseKey, String deviceId) async {
    try {
      final body = {
        'license_key': licenseKey,
        'device_id': deviceId,
      };

      final response = await client.post(
        Uri.parse('$_licenseBaseUrl/activate'),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
        body: jsonEncode(body),
      ).timeout(
        const Duration(seconds: 30),
        onTimeout: () => throw LicenseException(
          code: 'TIMEOUT',
          message: 'La solicitud tardó demasiado. Verifica tu conexión.',
        ),
      );

      final responseJson = jsonDecode(response.body) as Map<String, dynamic>;

      // Verificar si la respuesta es exitosa
      if (response.statusCode == 200 && responseJson['ok'] == true) {
        // Agregar la license_key al JSON antes de convertir a LicenseInfo
        responseJson['license_key'] = licenseKey;
        return LicenseInfo.fromJson(responseJson);
      }

      // Manejar errores
      final errorCode = responseJson['code'] as String? ?? 'UNKNOWN_ERROR';
      final message = _getErrorMessage(errorCode);

      throw LicenseException(
        code: errorCode,
        message: message,
      );
    } on LicenseException {
      rethrow;
    } catch (e) {
      throw LicenseException(
        code: 'NETWORK_ERROR',
        message: 'Error de conexión: $e',
      );
    }
  }

  /// Verifica el estado de una licencia
  /// 
  /// Parámetros:
  /// - [licenseKey]: Clave de la licencia a verificar
  /// - [deviceId]: ID único del dispositivo
  /// 
  /// Retorna: [LicenseInfo] si la licencia es válida
  /// 
  /// Lanza [LicenseException] si hay error
  Future<LicenseInfo> check(String licenseKey, String deviceId) async {
    final result = await checkDetailed(licenseKey, deviceId);

    if (result.ok && result.code == 'OK' && result.license != null) {
      return result.license!;
    }

    final message = _getErrorMessage(result.code);
    throw LicenseException(
      code: result.code,
      message: message,
    );
  }

  /// Verifica el estado de una licencia y devuelve el `code` del backend.
  ///
  /// No lanza excepción por códigos de negocio (EXPIRED/BLOCKED/NOT_FOUND/etc.).
  /// Solo lanza por errores de red/timeout o respuesta inválida.
  Future<LicenseCheckResult> checkDetailed(
    String licenseKey,
    String deviceId,
  ) async {
    try {
      final body = {
        'license_key': licenseKey,
        'device_id': deviceId,
      };

      final response = await client.post(
        Uri.parse('$_licenseBaseUrl/check'),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
        body: jsonEncode(body),
      ).timeout(
        const Duration(seconds: 30),
        onTimeout: () => throw LicenseException(
          code: 'TIMEOUT',
          message: 'La solicitud tardó demasiado. Verifica tu conexión.',
        ),
      );

      final responseJson = jsonDecode(response.body) as Map<String, dynamic>;

      final code = (responseJson['code'] as String?)?.trim().isNotEmpty == true
          ? (responseJson['code'] as String).trim()
          : 'UNKNOWN_ERROR';

      final ok = responseJson['ok'] == true;

      // Intentar construir LicenseInfo si el backend incluyó datos.
      // Esto permite mostrar fechas/tipo en pantallas informativas.
      LicenseInfo? info;
      try {
        final withKey = <String, dynamic>{
          ...responseJson,
          'license_key': licenseKey,
        };
        info = LicenseInfo.fromJson(withKey);
      } catch (_) {
        info = null;
      }

      return LicenseCheckResult(
        ok: ok,
        code: code,
        message: responseJson['message'] as String?,
        license: info,
      );
    } on LicenseException {
      rethrow;
    } catch (e) {
      throw LicenseException(
        code: 'NETWORK_ERROR',
        message: 'Error de conexión: $e',
      );
    }
  }

  /// Genera mensajes de error amigables en español según el código de error
  static String _getErrorMessage(String code) {
    return switch (code) {
      'NOT_FOUND' =>
        'Licencia no encontrada. Verifica la clave o contáctanos.',
      'MAX_DEVICES_REACHED' =>
        'Esta licencia ya alcanzó el número máximo de equipos permitidos.',
      'BLOCKED_OR_EXPIRED' || 'BLOCKED' =>
        'Licencia bloqueada o vencida. Escríbenos para revisarla.',
      'ACTIVATION_NOT_FOUND' =>
        'La activación no existe. Verifica los datos e intenta nuevamente.',
      'TIMEOUT' => 'La solicitud tardó demasiado. Verifica tu conexión.',
      'NETWORK_ERROR' =>
        'Error de conexión. Verifica tu acceso a internet.',
      _ => 'Error al activar la licencia. Revisa tu conexión o intenta de nuevo.',
    };
  }
}
