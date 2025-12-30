/// Configuración centralizada de API y endpoints
class ApiConfig {
  ApiConfig._(); // Constructor privado para prevenir instanciación

  /// URL base del servidor backend
  /// Ajusta esto según tu entorno (desarrollo, producción, etc.)
  static const String baseUrl = 'https://api.fulltech.com';

  /// Timeout para peticiones HTTP (en segundos)
  static const int requestTimeout = 30;

  /// Path de la API de licencias
  static const String licensesPath = '/api/licenses';

  /// Endpoints completos
  static String get activateLicenseUrl => '$baseUrl$licensesPath/activate';
  static String get checkLicenseUrl => '$baseUrl$licensesPath/check';
}
