import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../constants/app_colors.dart';
import '../constants/app_sizes.dart';
import '../session/session_manager.dart';
import '../session/ui_preferences.dart';
import '../../features/auth/data/auth_repository.dart';
import '../../features/settings/data/user_model.dart';
import '../../features/settings/providers/theme_provider.dart';
import '../../features/settings/providers/business_settings_provider.dart';
import '../../features/products/utils/catalog_pdf_launcher.dart';

/// Sidebar del layout principal con navegación (colapsable)
class Sidebar extends ConsumerStatefulWidget {
  const Sidebar({super.key});

  @override
  ConsumerState<Sidebar> createState() => _SidebarState();
}

class _SidebarState extends ConsumerState<Sidebar> {
  bool _isCollapsed = false;
  UserPermissions _permissions = UserPermissions.cashier();
  bool _isAdmin = false;

  @override
  void initState() {
    super.initState();
    _loadState();
  }

  Future<void> _loadState() async {
    final collapsed = await UiPreferences.isSidebarCollapsed();
    final permissions = await AuthRepository.getCurrentPermissions();
    final isAdmin = await AuthRepository.isAdmin();
    if (mounted) {
      setState(() {
        _isCollapsed = collapsed;
        _permissions = permissions;
        _isAdmin = isAdmin;
      });
    }
  }

  Future<void> _toggleSidebar() async {
    final newState = await UiPreferences.toggleSidebar();
    if (mounted) {
      setState(() => _isCollapsed = newState);
    }
  }

  @override
  Widget build(BuildContext context) {
    final themeSettings = ref.watch(themeProvider);
    final businessSettings = ref.watch(businessSettingsProvider);
    final logoFile =
        (businessSettings.logoPath != null &&
            File(businessSettings.logoPath!).existsSync())
        ? File(businessSettings.logoPath!)
        : null;
    final sidebarColor = themeSettings.sidebarColor;
    final sidebarTextColor = themeSettings.sidebarTextColor;
    final sidebarActiveColor = themeSettings.sidebarActiveColor;
    // Border color: ligeramente más claro que el sidebar
    final borderColor = Color.lerp(sidebarColor, Colors.white, 0.15)!;

    return AnimatedContainer(
      duration: const Duration(milliseconds: 250),
      curve: Curves.easeInOut,
      width: _isCollapsed ? 72 : AppSizes.sidebarWidth,
      decoration: BoxDecoration(
        color: sidebarColor,
        border: Border(right: BorderSide(color: borderColor, width: 2)),
      ),
      child: Column(
        children: [
          // Logo/Título + botón colapsar
          Container(
            height: AppSizes.topbarHeight,
            padding: const EdgeInsets.all(AppSizes.paddingM),
            decoration: BoxDecoration(
              border: Border(bottom: BorderSide(color: borderColor, width: 2)),
            ),
            child: _isCollapsed
                ? Center(
                    child: SizedBox(
                      width: 36,
                      height: 36,
                      child: IconButton(
                        onPressed: _toggleSidebar,
                        tooltip: 'Expandir menú',
                        padding: EdgeInsets.zero,
                        icon: logoFile != null
                            ? ClipRRect(
                                borderRadius: BorderRadius.circular(8),
                                child: Image.file(
                                  logoFile,
                                  width: 32,
                                  height: 32,
                                  fit: BoxFit.cover,
                                ),
                              )
                            : Icon(
                                Icons.menu,
                                color: sidebarActiveColor,
                                size: 18,
                              ),
                      ),
                    ),
                  )
                : Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Expanded(
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            if (logoFile != null) ...[
                              ClipRRect(
                                borderRadius: BorderRadius.circular(8),
                                child: Image.file(
                                  logoFile,
                                  width: 28,
                                  height: 28,
                                  fit: BoxFit.cover,
                                ),
                              ),
                              const SizedBox(width: 10),
                            ],
                            Expanded(
                              child: Text(
                                businessSettings.businessName.isNotEmpty
                                    ? businessSettings.businessName
                                    : 'MI NEGOCIO',
                                style: TextStyle(
                                  color: sidebarActiveColor,
                                  fontSize: 14,
                                  fontWeight: FontWeight.bold,
                                  letterSpacing: 1.0,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                textAlign: TextAlign.center,
                              ),
                            ),
                          ],
                        ),
                      ),
                      SizedBox(
                        width: 36,
                        height: 36,
                        child: IconButton(
                          icon: Icon(
                            Icons.menu_open,
                            color: sidebarActiveColor,
                            size: 18,
                          ),
                          padding: EdgeInsets.zero,
                          onPressed: _toggleSidebar,
                          tooltip: 'Colapsar menú',
                        ),
                      ),
                    ],
                  ),
          ),

          // Menú de navegación con verificación de permisos
          Expanded(
            child: ListView(
              padding: const EdgeInsets.symmetric(vertical: AppSizes.paddingM),
              children: [
                // Ventas - siempre visible si puede vender
                if (_isAdmin || _permissions.canSell)
                  _NavItem(
                    icon: Icons.shopping_cart,
                    label: 'Ventas',
                    route: '/sales',
                    isCollapsed: _isCollapsed,
                    sidebarColor: sidebarColor,
                    textColor: sidebarTextColor,
                    activeColor: sidebarActiveColor,
                  ),
                // Catálogo - visible si puede ver productos
                if (_isAdmin || _permissions.canViewProducts)
                  _NavItem(
                    icon: Icons.inventory_2,
                    label: 'Catálogo',
                    route: '/products',
                    isCollapsed: _isCollapsed,
                    sidebarColor: sidebarColor,
                    textColor: sidebarTextColor,
                    activeColor: sidebarActiveColor,
                  ),
                // Clientes - visible si puede ver clientes
                if (_isAdmin || _permissions.canViewClients)
                  _NavItem(
                    icon: Icons.people,
                    label: 'Clientes',
                    route: '/clients',
                    isCollapsed: _isCollapsed,
                    sidebarColor: sidebarColor,
                    textColor: sidebarTextColor,
                    activeColor: sidebarActiveColor,
                  ),
                // Préstamos - visible si puede ver préstamos
                if (_isAdmin || _permissions.canViewLoans)
                  _NavItem(
                    icon: Icons.handshake,
                    label: 'Préstamos',
                    route: '/loans',
                    isCollapsed: _isCollapsed,
                    sidebarColor: sidebarColor,
                    textColor: sidebarTextColor,
                    activeColor: sidebarActiveColor,
                  ),
                // Reportes - visible si puede ver reportes
                if (_isAdmin || _permissions.canViewReports)
                  _NavItem(
                    icon: Icons.bar_chart,
                    label: 'Reportes',
                    route: '/reports',
                    isCollapsed: _isCollapsed,
                    sidebarColor: sidebarColor,
                    textColor: sidebarTextColor,
                    activeColor: sidebarActiveColor,
                  ),

                // Compras / Órdenes de compra - visible si puede ajustar stock
                if (_isAdmin || _permissions.canAdjustStock)
                  _NavItem(
                    icon: Icons.shopping_bag_outlined,
                    label: 'Compras',
                    route: '/purchases',
                    isCollapsed: _isCollapsed,
                    sidebarColor: sidebarColor,
                    textColor: sidebarTextColor,
                    activeColor: sidebarActiveColor,
                  ),

                // Separador visual antes de Catálogo PDF/Herramientas
                if (_isAdmin || _permissions.canViewProducts)
                  Divider(
                    height: AppSizes.paddingL,
                    indent: AppSizes.paddingS,
                    endIndent: AppSizes.paddingS,
                    color: borderColor,
                  ),
                // Catálogo PDF (acceso directo) - antes de Herramientas y Configuración
                if (_isAdmin || _permissions.canViewProducts)
                  _NavItem(
                    icon: Icons.picture_as_pdf,
                    label: 'Catálogo PDF',
                    route: null,
                    onTap: () => CatalogPdfLauncher.openFromSidebar(context),
                    isCollapsed: _isCollapsed,
                    sidebarColor: sidebarColor,
                    textColor: sidebarTextColor,
                    activeColor: sidebarActiveColor,
                  ),
                // Herramientas - visible si puede acceder a herramientas
                if (_isAdmin || _permissions.canAccessTools)
                  _NavItem(
                    icon: Icons.construction,
                    label: 'Herramientas',
                    route: '/tools',
                    isCollapsed: _isCollapsed,
                    sidebarColor: sidebarColor,
                    textColor: sidebarTextColor,
                    activeColor: sidebarActiveColor,
                  ),
                Divider(
                  height: AppSizes.paddingL,
                  indent: AppSizes.paddingS,
                  endIndent: AppSizes.paddingS,
                  color: borderColor,
                ),
                // Configuración - visible si puede acceder a configuración
                if (_isAdmin || _permissions.canAccessSettings)
                  _NavItem(
                    icon: Icons.settings,
                    label: 'Configuración',
                    route: '/settings',
                    isCollapsed: _isCollapsed,
                    sidebarColor: sidebarColor,
                    textColor: sidebarTextColor,
                    activeColor: sidebarActiveColor,
                  ),
                // Usuario - siempre visible
                _NavItem(
                  icon: Icons.account_circle,
                  label: 'Usuario',
                  route: '/account',
                  isCollapsed: _isCollapsed,
                  sidebarColor: sidebarColor,
                  textColor: sidebarTextColor,
                  activeColor: sidebarActiveColor,
                ),
              ],
            ),
          ),

          // Botón de salir
          Padding(
            padding: EdgeInsets.all(
              _isCollapsed ? AppSizes.paddingS : AppSizes.paddingM,
            ),
            child: _isCollapsed
                ? IconButton(
                    icon: const Icon(Icons.logout, color: AppColors.error),
                    onPressed: () async {
                      await SessionManager.logout();
                      if (context.mounted) {
                        context.go('/login');
                      }
                    },
                    tooltip: 'Cerrar Sesión',
                  )
                : ElevatedButton.icon(
                    onPressed: () async {
                      await SessionManager.logout();
                      if (context.mounted) {
                        context.go('/login');
                      }
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.error,
                      foregroundColor: AppColors.textLight,
                      minimumSize: const Size(
                        double.infinity,
                        AppSizes.buttonHeight,
                      ),
                    ),
                    icon: const Icon(Icons.logout),
                    label: const Text('Cerrar Sesión'),
                  ),
          ),
        ],
      ),
    );
  }
}

/// Item de navegación del sidebar
class _NavItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final String? route;
  final VoidCallback? onTap;
  final bool isCollapsed;
  final Color sidebarColor;
  final Color textColor;
  final Color activeColor;

  const _NavItem({
    required this.icon,
    required this.label,
    required this.route,
    this.onTap,
    required this.isCollapsed,
    required this.sidebarColor,
    required this.textColor,
    required this.activeColor,
  });

  @override
  Widget build(BuildContext context) {
    final currentRoute = GoRouterState.of(context).uri.path;
    final isActive = route != null && currentRoute == route;
    final borderColor = Color.lerp(sidebarColor, Colors.white, 0.15)!;

    final item = Padding(
      padding: EdgeInsets.symmetric(
        horizontal: isCollapsed ? 4 : AppSizes.paddingM,
        vertical: isCollapsed ? 4 : AppSizes.paddingXS,
      ),
      child: Material(
        color: isActive ? borderColor : Colors.transparent,
        borderRadius: BorderRadius.circular(AppSizes.radiusM),
        child: InkWell(
          onTap: onTap ?? (route == null ? null : () => context.go(route!)),
          borderRadius: BorderRadius.circular(AppSizes.radiusM),
          child: Container(
            padding: EdgeInsets.symmetric(
              horizontal: isCollapsed ? 8 : AppSizes.paddingM,
              vertical: AppSizes.paddingM,
            ),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(AppSizes.radiusM),
              border: isActive
                  ? Border.all(color: activeColor, width: 2)
                  : null,
            ),
            child: isCollapsed
                ? Center(
                    child: Icon(
                      icon,
                      color: isActive ? activeColor : textColor,
                      size: AppSizes.iconM,
                    ),
                  )
                : Row(
                    children: [
                      Icon(
                        icon,
                        color: isActive ? activeColor : textColor,
                        size: AppSizes.iconM,
                      ),
                      const SizedBox(width: AppSizes.spaceM),
                      Expanded(
                        child: Text(
                          label,
                          style: TextStyle(
                            color: isActive ? activeColor : textColor,
                            fontSize: 15,
                            fontWeight: isActive
                                ? FontWeight.w600
                                : FontWeight.normal,
                          ),
                        ),
                      ),
                    ],
                  ),
          ),
        ),
      ),
    );

    // Si está colapsado, envolver en Tooltip
    if (isCollapsed) {
      return Tooltip(
        message: label,
        preferBelow: false,
        verticalOffset: 8,
        child: item,
      );
    }

    return item;
  }
}
