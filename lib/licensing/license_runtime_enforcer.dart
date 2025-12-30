import 'dart:async';

import 'package:flutter/material.dart';

import '../features/auth/data/auth_repository.dart';
import 'demo_expired_screen.dart';
import 'device_id.dart';
import 'license_api_service.dart';
import 'license_storage.dart';

class LicenseRuntimeEnforcer extends StatefulWidget {
  final Widget child;

  /// How often to re-check the license while the user is inside the app.
  ///
  /// This is intentionally short to "block immediately" if the backend
  /// switches the license to expired/blocked while the app is running.
  final Duration interval;

  const LicenseRuntimeEnforcer({
    super.key,
    required this.child,
    this.interval = const Duration(seconds: 15),
  });

  @override
  State<LicenseRuntimeEnforcer> createState() => _LicenseRuntimeEnforcerState();
}

class _LicenseRuntimeEnforcerState extends State<LicenseRuntimeEnforcer>
    with WidgetsBindingObserver {
  final _apiService = LicenseApiService();

  Timer? _timer;
  bool _isEnforcing = false;

  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addObserver(this);

    _timer = Timer.periodic(widget.interval, (_) {
      _checkAndEnforce();
    });

    // One immediate check to catch changes right after entering.
    _checkAndEnforce();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _timer?.cancel();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      _checkAndEnforce();
    }
  }

  Future<void> _checkAndEnforce() async {
    if (_isEnforcing) return;

    final savedLicenseKey = await LicenseStorage.loadLicenseKey();
    if (savedLicenseKey == null || savedLicenseKey.trim().isEmpty) return;

    try {
      final deviceId = await DeviceIdManager.getDeviceId();
      final result = await _apiService.checkDetailed(savedLicenseKey, deviceId);

      final code = result.code;
      if (code == 'EXPIRED' || code == 'BLOCKED' || code == 'BLOCKED_OR_EXPIRED') {
        _isEnforcing = true;

        // 1) Logout completo
        await AuthRepository.logout();

        // 2) Limpiar licencia cacheada (pero preservando la clave para re-check)
        await LicenseStorage.clearLicense();

        if (!mounted) return;

        // 3) Bloquear navegación inmediatamente
        await Navigator.of(context).pushAndRemoveUntil(
          MaterialPageRoute<void>(
            builder: (_) => DemoExpiredScreen(
              licenseInfo: result.license,
              code: code,
            ),
          ),
          (_) => false,
        );
      }
    } catch (_) {
      // Importante: no bloquear por errores de red/timeout.
      // Solo se bloquea si el backend devuelve un código explícito.
    }
  }

  @override
  Widget build(BuildContext context) {
    return widget.child;
  }
}
