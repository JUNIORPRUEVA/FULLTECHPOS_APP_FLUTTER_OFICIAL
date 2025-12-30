import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'core/db/db_init.dart';
import 'core/window/window_service.dart';
import 'app/app.dart';
import 'core/services/app_configuration_service.dart';
import 'features/settings/data/business_settings_repository.dart';
import 'licensing/license_api_service.dart';

void main() async {
  // Asegurar que Flutter está inicializado
  WidgetsFlutterBinding.ensureInitialized();

  // Inicializar SharedPreferences (necesario para el módulo de licencias)
  await SharedPreferences.getInstance();

  // Inicializar base de datos para Windows/Linux/macOS
  DbInit.ensureInitialized();

  // Cargar configuración del negocio y sincronizar servicio global
  final businessSettings = await BusinessSettingsRepository().loadSettings();
  appConfigService.initialize(businessSettings);

  // Inicializar Window Manager (solo en Windows/Desktop)
  if (Platform.isWindows || Platform.isLinux || Platform.isMacOS) {
    await WindowService.init();
    await WindowService.applyBranding(
      businessName: businessSettings.businessName,
      logoPath: businessSettings.logoPath,
    );
  }

  // Crear instancia global de LicenseApiService para inyección de dependencias
  final licenseApiService = LicenseApiService();

  // Ejecutar la aplicación con ProviderScope
  runApp(
    ProviderScope(
      child: LosNilkasApp(licenseApiService: licenseApiService),
    ),
  );
}
