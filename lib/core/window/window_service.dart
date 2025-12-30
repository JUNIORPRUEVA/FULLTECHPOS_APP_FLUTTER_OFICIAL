import 'dart:io';

import 'package:flutter/material.dart' show Size, Color;
import 'package:window_manager/window_manager.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Servicio para controlar la ventana en aplicaciones Desktop
class WindowService {
  static bool _isInitialized = false;
  static bool _isFullScreen = false;

  /// Inicializar window_manager
  static Future<void> init() async {
    if (_isInitialized) return;

    await windowManager.ensureInitialized();

    // Configuración inicial de la ventana
    const windowOptions = WindowOptions(
      size: Size(1366, 768),
      minimumSize: Size(1024, 600),
      center: true,
      backgroundColor: Color(0xFF000000),
      skipTaskbar: false,
      titleBarStyle: TitleBarStyle.normal,
    );

    await windowManager.waitUntilReadyToShow(windowOptions, () async {
      await windowManager.show();
      await windowManager.focus();
    });

    // Cargar configuración guardada
    final prefs = await SharedPreferences.getInstance();
    final savedFullscreen = prefs.getBool('pos_fullscreen') ?? false;
    if (savedFullscreen) {
      await setFullScreen(true, savePreference: false);
    }

    _isInitialized = true;
  }

  static Future<void> applyBranding({
    required String businessName,
    String? logoPath,
  }) async {
    if (!_isInitialized) return;

    final title = businessName.trim().isNotEmpty
        ? businessName.trim()
        : 'MI NEGOCIO';
    await windowManager.setTitle(title);

    final candidate = (logoPath ?? '').trim();
    if (candidate.isNotEmpty && File(candidate).existsSync()) {
      try {
        await windowManager.setIcon(candidate);
      } catch (_) {
        // Ignorar si la plataforma o el formato no es compatible.
      }
    }
  }

  /// Activar/desactivar pantalla completa
  static Future<void> setFullScreen(
    bool value, {
    bool savePreference = true,
  }) async {
    if (!_isInitialized) return;

    _isFullScreen = value;
    await windowManager.setFullScreen(value);

    if (value) {
      // En fullscreen, ocultar título pero mantener en taskbar
      await windowManager.setTitleBarStyle(TitleBarStyle.hidden);
      await windowManager.setResizable(false);
    } else {
      // Normal: mostrar título y permitir redimensionar
      await windowManager.setTitleBarStyle(TitleBarStyle.normal);
      await windowManager.setResizable(true);
    }

    // Guardar preferencia
    if (savePreference) {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool('pos_fullscreen', value);
    }
  }

  /// Alternar pantalla completa
  static Future<void> toggleFullScreen() async {
    await setFullScreen(!_isFullScreen);
  }

  /// Obtener estado de pantalla completa
  static bool isFullScreen() => _isFullScreen;

  /// Establecer ventana siempre visible (opcional)
  static Future<void> setAlwaysOnTop(bool value) async {
    if (!_isInitialized) return;
    await windowManager.setAlwaysOnTop(value);
  }

  /// Prevenir cierre de ventana (opcional)
  static Future<void> setPreventClose(bool value) async {
    if (!_isInitialized) return;
    await windowManager.setPreventClose(value);
  }

  /// Mostrar/ocultar ventana
  static Future<void> show() async {
    if (!_isInitialized) return;
    await windowManager.show();
  }

  /// Minimizar ventana
  static Future<void> minimize() async {
    if (!_isInitialized) return;
    await windowManager.minimize();
  }

  /// Maximizar ventana
  static Future<void> maximize() async {
    if (!_isInitialized) return;
    await windowManager.maximize();
  }

  /// Restaurar tamaño ventana
  static Future<void> restore() async {
    if (!_isInitialized) return;
    await windowManager.restore();
  }

  /// Cerrar aplicación
  static Future<void> close() async {
    if (!_isInitialized) return;
    await windowManager.close();
  }
}
