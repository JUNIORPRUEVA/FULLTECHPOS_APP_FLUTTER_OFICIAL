import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'dart:async';
import 'dart:io';
import '../features/settings/providers/theme_provider.dart';
import '../features/settings/providers/business_settings_provider.dart';
import '../core/window/window_service.dart';
import '../licensing/license_guard.dart';
import '../licensing/license_api_service.dart';
import 'router.dart';

/// Aplicación principal LOS NILKAS POS
class LosNilkasApp extends ConsumerStatefulWidget {
  final LicenseApiService licenseApiService;

  const LosNilkasApp({
    super.key,
    required this.licenseApiService,
  });

  @override
  ConsumerState<LosNilkasApp> createState() => _LosNilkasAppState();
}

class _LosNilkasAppState extends ConsumerState<LosNilkasApp> {
  late Future<Widget> _startupWidgetFuture;

  @override
  void initState() {
    super.initState();
    // Preparar el startup widget (verificar licencia)
    _startupWidgetFuture = LicenseGuard.buildStartupWidget(
      const _PosHomeApp(),
    );
  }

  @override
  Widget build(BuildContext context) {
    // Observar el tema dinámico
    final themeData = ref.watch(themeDataProvider);
    final businessSettings = ref.watch(businessSettingsProvider);

    // Sincronizar barra de título e icono de la ventana nativa
    ref.listen(businessSettingsProvider, (previous, next) {
      if (!(Platform.isWindows || Platform.isLinux || Platform.isMacOS)) return;
      unawaited(
        WindowService.applyBranding(
          businessName: next.businessName,
          logoPath: next.logoPath,
        ),
      );
    });

    return MaterialApp(
      title: businessSettings.businessName.isNotEmpty
          ? businessSettings.businessName
          : 'FULLTECH POS',
      debugShowCheckedModeBanner: false,
      theme: themeData,
      home: FutureBuilder<Widget>(
        future: _startupWidgetFuture,
        builder: (context, snapshot) {
          // Mientras se carga la licencia
          if (snapshot.connectionState == ConnectionState.waiting) {
            return Scaffold(
              body: Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    CircularProgressIndicator(
                      color: Theme.of(context).primaryColor,
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'FULLTECH POS',
                      style: Theme.of(context).textTheme.headlineSmall,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Verificando licencia...',
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ],
                ),
              ),
            );
          }

          // Error al verificar licencia
          if (snapshot.hasError) {
            return Scaffold(
              body: Center(
                child: Padding(
                  padding: const EdgeInsets.all(24.0),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(
                        Icons.error_outline,
                        size: 48,
                        color: Colors.red,
                      ),
                      const SizedBox(height: 16),
                      Text(
                        'Error al iniciar',
                        style: Theme.of(context).textTheme.headlineSmall,
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 8),
                      Text(
                        snapshot.error.toString(),
                        style: Theme.of(context).textTheme.bodySmall,
                        textAlign: TextAlign.center,
                      ),
                    ],
                  ),
                ),
              ),
            );
          }

          // Mostrar el widget corresponde (LicenseScreen o App)
          return snapshot.data ?? const SizedBox.shrink();
        },
      ),
    );
  }
}

/// Widget interno que contiene la aplicación POS principal con router
class _PosHomeApp extends ConsumerWidget {
  const _PosHomeApp();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final themeData = ref.watch(themeDataProvider);

    return MaterialApp.router(
      title: 'FULLTECH POS',
      debugShowCheckedModeBanner: false,
      theme: themeData,
      routerConfig: AppRouter.router,
    );
  }
}
