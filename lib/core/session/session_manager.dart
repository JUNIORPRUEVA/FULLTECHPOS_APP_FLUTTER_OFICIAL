import 'dart:async';

import 'package:shared_preferences/shared_preferences.dart';

/// Maneja la sesión del usuario usando SharedPreferences
class SessionManager {
  SessionManager._();

  static final StreamController<void> _changesController =
      StreamController<void>.broadcast();

  /// Stream que emite cuando cambia la sesión (login/logout/perfil).
  static Stream<void> get changes => _changesController.stream;

  static void _notifyChanged() {
    if (!_changesController.isClosed) {
      _changesController.add(null);
    }
  }

  static const String _keyLoggedIn = 'logged_in';
  static const String _keyUserId = 'logged_user_id';
  static const String _keyUsername = 'logged_user';
  static const String _keyDisplayName = 'logged_display_name';
  static const String _keyRole = 'logged_role';
  static const String _keyPermissions = 'logged_permissions';

  /// Verifica si hay un usuario logueado
  static Future<bool> isLoggedIn() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_keyLoggedIn) ?? false;
  }

  /// Obtiene el ID del usuario logueado
  static Future<int?> userId() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getInt(_keyUserId);
  }

  /// Obtiene el nombre de usuario logueado
  static Future<String?> username() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_keyUsername);
  }

  /// Obtiene el nombre para mostrar del usuario
  static Future<String?> displayName() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_keyDisplayName);
  }

  /// Obtiene el rol del usuario
  static Future<String?> role() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_keyRole);
  }

  /// Obtiene los permisos del usuario (JSON string)
  static Future<String?> permissions() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_keyPermissions);
  }

  /// Verifica si el usuario actual es admin
  static Future<bool> isAdmin() async {
    final userRole = await role();
    return userRole == 'admin';
  }

  /// Inicia sesión con un usuario
  static Future<void> login({
    required int userId,
    required String username,
    required String displayName,
    required String role,
    String? permissions,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_keyLoggedIn, true);
    await prefs.setInt(_keyUserId, userId);
    await prefs.setString(_keyUsername, username);
    await prefs.setString(_keyDisplayName, displayName);
    await prefs.setString(_keyRole, role);
    if (permissions != null) {
      await prefs.setString(_keyPermissions, permissions);
    } else {
      // Evitar que queden permisos viejos guardados de una sesión anterior.
      await prefs.remove(_keyPermissions);
    }

    _notifyChanged();
  }

  /// Actualiza solo el nombre para mostrar del usuario actual
  static Future<void> setDisplayName(String displayName) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_keyDisplayName, displayName);
    _notifyChanged();
  }

  /// Cierra la sesión
  static Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_keyLoggedIn);
    await prefs.remove(_keyUserId);
    await prefs.remove(_keyUsername);
    await prefs.remove(_keyDisplayName);
    await prefs.remove(_keyRole);
    await prefs.remove(_keyPermissions);

    _notifyChanged();
  }
}
