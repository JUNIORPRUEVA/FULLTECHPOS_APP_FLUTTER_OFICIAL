/// Validador y normalizador de números telefónicos para República Dominicana
class PhoneValidator {
  /// Códigos de área válidos en República Dominicana
  static const List<String> _validAreaCodes = [
    '809', // Original RD
    '829', // Claro
    '849', // Orange
    '858', // Altacel
    '878', // Indotel
    '953', // Claro (movil)
    '950', // Claro (movil)
  ];

  /// Valida que el número de teléfono tenga el formato correcto para RD
  /// Acepta formatos como: 8095551234, (809) 555-1234, 809-555-1234, +1-809-555-1234, etc.
  static bool isValidRDPhone(String phone) {
    if (phone.isEmpty) return false;

    // Remover espacios, guiones, paréntesis
    final cleaned = phone
        .replaceAll(RegExp(r'[\s\-().]'), '')
        .replaceAll('+', '');

    // Si comienza con 1 (código país), removerlo
    String normalizedPhone = cleaned;
    if (cleaned.startsWith('1') && cleaned.length > 10) {
      normalizedPhone = cleaned.substring(1);
    }

    // Debe tener exactamente 10 dígitos (3 de código + 7 locales)
    if (normalizedPhone.length != 10) return false;

    // Debe ser todo números
    if (!RegExp(r'^[0-9]+$').hasMatch(normalizedPhone)) return false;

    // Verificar que comience con un código de área válido
    final areaCode = normalizedPhone.substring(0, 3);
    return _validAreaCodes.contains(areaCode);
  }

  /// Normaliza el número telefónico al formato internacional +1XXXXXXXXXX
  /// Si el número es válido, retorna el número normalizado con +1
  /// Si no es válido, retorna null
  static String? normalizeRDPhone(String phone) {
    if (!isValidRDPhone(phone)) return null;

    // Remover espacios, guiones, paréntesis
    final cleaned = phone
        .replaceAll(RegExp(r'[\s\-().]'), '')
        .replaceAll('+', '');

    // Si comienza con 1 (código país), removerlo
    String normalizedPhone = cleaned;
    if (cleaned.startsWith('1') && cleaned.length > 10) {
      normalizedPhone = cleaned.substring(1);
    }

    // Retornar con formato +1
    return '+1$normalizedPhone';
  }

  /// Obtiene el formato legible del teléfono (809) 555-1234
  static String? formatRDPhone(String phone) {
    final normalized = normalizeRDPhone(phone);
    if (normalized == null) return null;

    // Remover el +1 del inicio
    final digits = normalized.substring(2);

    // Formato: (809) 555-1234
    return '(${digits.substring(0, 3)}) ${digits.substring(3, 6)}-${digits.substring(6)}';
  }

  /// Extrae solo los dígitos del teléfono sin el +1
  static String? extractDigits(String phone) {
    final normalized = normalizeRDPhone(phone);
    if (normalized == null) return null;
    return normalized.substring(2); // Remover +1
  }
}
