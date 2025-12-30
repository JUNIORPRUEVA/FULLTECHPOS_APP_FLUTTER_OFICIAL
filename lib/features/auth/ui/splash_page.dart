import 'dart:io';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_sizes.dart';
import '../../settings/providers/business_settings_provider.dart';

/// Pantalla de splash (carga inicial)
class SplashPage extends ConsumerStatefulWidget {
  const SplashPage({super.key});

  @override
  ConsumerState<SplashPage> createState() => _SplashPageState();
}

class _SplashPageState extends ConsumerState<SplashPage> {
  @override
  void initState() {
    super.initState();
    _init();
  }

  Future<void> _init() async {
    // Simular carga inicial
    await Future.delayed(const Duration(seconds: 2));

    if (mounted) {
      // El redirect del router se encargará de la navegación
      context.go('/clients');
    }
  }

  @override
  Widget build(BuildContext context) {
    final business = ref.watch(businessSettingsProvider);
    final businessName = business.businessName.isNotEmpty
        ? business.businessName
        : 'MI NEGOCIO';
    final logoPath = business.logoPath;
    final hasLogo = logoPath != null && File(logoPath).existsSync();

    return Scaffold(
      backgroundColor: AppColors.bgDark,
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [AppColors.bgDark, AppColors.teal900],
          ),
        ),
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // Logo de la app
              Container(
                width: 150,
                height: 150,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.gold.withOpacity(0.3),
                      blurRadius: 30,
                      spreadRadius: 5,
                    ),
                  ],
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(20),
                  child: hasLogo
                      ? Image.file(File(logoPath), fit: BoxFit.cover)
                      : Image.asset(
                          'assets/imagen/app.icon.png',
                          fit: BoxFit.cover,
                        ),
                ),
              ),
              const SizedBox(height: AppSizes.spaceL),
              // Título
              Text(
                '$businessName POS',
                style: const TextStyle(
                  color: AppColors.gold,
                  fontSize: 42,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 3,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: AppSizes.spaceXL * 2),

              // Loader
              const CircularProgressIndicator(color: AppColors.gold),
              const SizedBox(height: AppSizes.spaceL),
              const Text(
                'Cargando...',
                style: TextStyle(color: AppColors.textMuted, fontSize: 16),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
