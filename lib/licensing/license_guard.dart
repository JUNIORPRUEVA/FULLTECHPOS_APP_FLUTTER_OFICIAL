import 'package:flutter/material.dart';
import '../core/shortcuts/app_shortcuts.dart';
import '../features/auth/data/auth_repository.dart';
import 'device_id.dart';
import 'license_api_service.dart';
import 'license_models.dart';
import 'demo_expired_screen.dart';
import 'license_screen.dart';
import 'license_runtime_enforcer.dart';
import 'license_storage.dart';

/// Servicio de guardia para verificar la validez de la licencia al iniciar la app
class LicenseGuard {
  static final _apiService = LicenseApiService();

  /// Construye el widget inicial de la aplicación
  /// 
  /// Verifica si existe una licencia válida guardada:
  /// - Si no hay licencia: devuelve LicenseScreen para que el usuario active
  /// - Si hay licencia: verifica su validez con el servidor
  ///   - Si es válida: devuelve el widget proporcionado (normalmente HomeScreen)
  ///   - Si no es válida: limpia la licencia y devuelve LicenseScreen
  /// 
  /// Parámetro [homeWidget]: Widget a mostrar si la licencia es válida (ej: HomeScreen)
  static Future<Widget> buildStartupWidget(Widget homeWidget) async {
    try {
      // Intentar cargar clave de licencia guardada
      final savedLicenseKey = await LicenseStorage.loadLicenseKey();

      // Si no hay licencia guardada, mostrar pantalla de activación
      if (savedLicenseKey == null || savedLicenseKey.trim().isEmpty) {
        return AppShortcuts(
          child: LicenseScreen(
            onLicenseActivated: (license) {
              // El callback permite navegar después de activar
              // Esto será manejado por el NavigatorObserver o GoRouter
            },
          ),
        );
      }

      // Hay licencia guardada, verificar su validez con el servidor
      try {
        // Obtener el ID del dispositivo
        final deviceId = await DeviceIdManager.getDeviceId();

        // Verificar la licencia con el servidor (usando `code` del backend)
        final checkResult = await _apiService.checkDetailed(
          savedLicenseKey,
          deviceId,
        );

        if (checkResult.code == 'OK') {
          // Guardar snapshot local (opcional) y permitir entrar
          if (checkResult.license != null) {
            await LicenseStorage.saveLicense(checkResult.license!, deviceId);
          }
          return AppShortcuts(child: LicenseRuntimeEnforcer(child: homeWidget));
        }

        // Si la demo está vencida o la licencia está bloqueada
        if (checkResult.code == 'EXPIRED' ||
            checkResult.code == 'BLOCKED' ||
            checkResult.code == 'BLOCKED_OR_EXPIRED') {
          // 1) Logout completo de sesión
          await AuthRepository.logout();

          // 2) Limpiar datos de licencia cacheados localmente
          await LicenseStorage.clearLicense();

          // 3) Mostrar pantalla final de demo sin permitir acceso al sistema
          return AppShortcuts(
            child: DemoExpiredScreen(
              licenseInfo: checkResult.license,
              code: checkResult.code,
            ),
          );
        }

        // Para otros códigos: no permitir entrar al sistema
        await LicenseStorage.clearLicense();
        return AppShortcuts(
          child: LicenseScreen(
            onLicenseActivated: (license) {},
          ),
        );
      } on LicenseException {
        // Error al verificar la licencia (NOT_FOUND, BLOCKED, etc.)
        // Limpiar la licencia local y mostrar pantalla de activación
        await LicenseStorage.clearLicense();

        return AppShortcuts(
          child: LicenseScreen(
            onLicenseActivated: (license) {},
          ),
        );
      }
    } catch (e) {
      // Error inesperado (problemas con shared_preferences, etc.)
      // Mostrar pantalla de activación como fallback seguro
      return AppShortcuts(
        child: LicenseScreen(
          onLicenseActivated: (license) {},
        ),
      );
    }
  }
}
