/// Modelo de información de licencia
class LicenseInfo {
  final String licenseKey;
  final String tipo; // DEMO, BASIC, PROFESSIONAL, etc.
  final String fechaInicio;
  final String fechaFin;
  final String estado; // ACTIVA, VENCIDA, BLOQUEADA, etc.
  final int maxDispositivos;
  final int usados;

  LicenseInfo({
    required this.licenseKey,
    required this.tipo,
    required this.fechaInicio,
    required this.fechaFin,
    required this.estado,
    required this.maxDispositivos,
    required this.usados,
  });

  /// Crea una instancia de LicenseInfo desde un mapa JSON
  factory LicenseInfo.fromJson(Map<String, dynamic> json) {
    return LicenseInfo(
      licenseKey: json['license_key'] as String? ?? '',
      tipo: json['tipo'] as String? ?? 'DEMO',
      fechaInicio: json['fecha_inicio'] as String? ?? '',
      fechaFin: json['fecha_fin'] as String? ?? '',
      estado: json['estado'] as String? ?? 'DESCONOCIDO',
      maxDispositivos: json['max_dispositivos'] as int? ?? 1,
      usados: json['usados'] as int? ?? 0,
    );
  }

  /// Convierte la instancia a un mapa JSON para almacenamiento
  Map<String, dynamic> toJson() {
    return {
      'license_key': licenseKey,
      'tipo': tipo,
      'fecha_inicio': fechaInicio,
      'fecha_fin': fechaFin,
      'estado': estado,
      'max_dispositivos': maxDispositivos,
      'usados': usados,
    };
  }

  @override
  String toString() {
    return 'LicenseInfo(tipo: $tipo, estado: $estado, '
        'fechaInicio: $fechaInicio, fechaFin: $fechaFin)';
  }
}

/// Resultado detallado de una verificación de licencia.
///
/// El backend devuelve un campo `code` que se usa para decidir el flujo:
/// - OK
/// - EXPIRED, BLOCKED, BLOCKED_OR_EXPIRED
/// - MAX_DEVICES_REACHED, NOT_FOUND, etc.
class LicenseCheckResult {
  final bool ok;
  final String code;
  final String? message;
  final LicenseInfo? license;

  const LicenseCheckResult({
    required this.ok,
    required this.code,
    this.message,
    this.license,
  });
}

/// Excepción personalizada para errores de licencia
class LicenseException implements Exception {
  final String code;
  final String message;

  LicenseException({
    required this.code,
    required this.message,
  });

  @override
  String toString() => 'LicenseException($code): $message';
}
