import 'package:go_router/go_router.dart';
import '../core/session/session_manager.dart';
import '../core/layout/app_shell.dart';
import '../features/auth/ui/splash_page.dart';
import '../features/auth/ui/login_page.dart';
import '../features/auth/data/auth_repository.dart';
import '../features/clients/ui/clients_page.dart';
import '../features/products/ui/products_page.dart';
import '../features/products/ui/add_stock_page.dart';
import '../features/sales/ui/sales_page.dart';
import '../features/sales/ui/sales_list_page.dart';
import '../features/sales/ui/quotes_page.dart';
import '../features/sales/ui/returns_list_page.dart';
import '../features/sales/ui/credits_page.dart';
import '../features/cash/ui/cash_box_page.dart';
import '../features/loans/ui/loans_page.dart';
import '../features/settings/ui/settings_page.dart';
import '../features/settings/ui/printer_settings_page.dart';
import '../features/reports/ui/reports_page.dart';
import '../features/tools/ui/tools_page.dart';
import '../features/tools/ui/ncf_page.dart';
import '../features/account/ui/account_page.dart';
import '../features/purchases/ui/purchase_orders_list_page.dart';
import '../features/purchases/ui/purchase_order_create_manual_page.dart';
import '../features/purchases/ui/purchase_order_create_auto_page.dart';
import '../features/purchases/ui/purchase_order_receive_page.dart';

/// Router de la aplicación con go_router
class AppRouter {
  AppRouter._();

  static final GoRouter router = GoRouter(
    initialLocation: '/sales', // Inicia directamente en ventas
    redirect: (context, state) async {
      final isLoggedIn = await SessionManager.isLoggedIn();
      final isOnSplash = state.uri.path == '/splash';
      final isOnLogin = state.uri.path == '/login';

      // Si está en splash, dejar pasar
      if (isOnSplash) return null;

      // Si no está logueado y no está en login, redirigir a login
      if (!isLoggedIn && !isOnLogin) return '/login';

      // Si está logueado y está en login, redirigir a ventas (primera opción del menú)
      if (isLoggedIn && isOnLogin) return '/sales';

      // Verificar permisos para rutas protegidas
      if (isLoggedIn && !isOnLogin && !isOnSplash) {
        final permissions = await AuthRepository.getCurrentPermissions();
        final isAdmin = await AuthRepository.isAdmin();
        final path = state.uri.path;

        // Si es admin, tiene acceso a todo
        if (isAdmin) return null;

        // Verificar permisos por ruta
        if (path == '/products' && !permissions.canViewProducts) {
          return '/sales';
        }
        if (path == '/clients' && !permissions.canViewClients) {
          return '/sales';
        }
        if (path == '/loans' && !permissions.canViewLoans) {
          return '/sales';
        }
        if (path == '/reports' && !permissions.canViewReports) {
          return '/sales';
        }
        if (path == '/tools' && !permissions.canAccessTools) {
          return '/sales';
        }
        if (path == '/settings' && !permissions.canAccessSettings) {
          return '/sales';
        }
        if (path == '/cash' &&
            !permissions.canOpenCash &&
            !permissions.canCloseCash) {
          return '/sales';
        }
        if (path == '/returns' && !permissions.canProcessReturns) {
          return '/sales';
        }
        if (path == '/returns-list' && !permissions.canProcessReturns) {
          return '/sales';
        }

        // Compras / Órdenes de compra: reusa permiso existente de inventario
        if (path.startsWith('/purchases') && !permissions.canAdjustStock) {
          return '/sales';
        }
      }

      return null;
    },
    routes: [
      // Rutas sin layout (splash y login)
      GoRoute(path: '/splash', builder: (context, state) => const SplashPage()),
      GoRoute(path: '/login', builder: (context, state) => const LoginPage()),

      // Rutas con layout (todas las demás)
      ShellRoute(
        builder: (context, state, child) => AppShell(child: child),
        routes: [
          // Orden del menú: Ventas, Catálogo, Clientes, Servicios, Reportes, Herramientas, Config, Usuario
          GoRoute(
            path: '/sales',
            builder: (context, state) => const SalesPage(),
          ),
          GoRoute(
            path:
                '/products', // Ruta sigue siendo /products pero label es "Catálogo"
            builder: (context, state) => const ProductsPage(),
          ),
          GoRoute(
            path: '/products/add-stock/:productId',
            builder: (context, state) {
              final productId = int.parse(
                state.pathParameters['productId'] ?? '0',
              );
              return AddStockPage(productId: productId);
            },
          ),
          GoRoute(
            path: '/clients',
            builder: (context, state) => const ClientsPage(),
          ),
          GoRoute(
            path: '/loans',
            builder: (context, state) => const LoansPage(),
          ),
          GoRoute(
            path: '/reports',
            builder: (context, state) => const ReportsPage(),
          ),
          GoRoute(
            path: '/tools',
            builder: (context, state) => const ToolsPage(),
          ),
          GoRoute(path: '/ncf', builder: (context, state) => const NcfPage()),
          GoRoute(
            path: '/settings',
            builder: (context, state) => const SettingsPage(),
          ),
          GoRoute(
            path: '/settings/printer',
            builder: (context, state) => const PrinterSettingsPage(),
          ),
          GoRoute(
            path: '/account',
            builder: (context, state) => const AccountPage(),
          ),

          // Rutas de ventas
          GoRoute(
            path: '/sales-list',
            builder: (context, state) => const SalesListPage(),
          ),
          GoRoute(
            path: '/quotes',
            builder: (context, state) => const QuotesPage(),
          ),
          GoRoute(
            path: '/quotes-list',
            builder: (context, state) => const QuotesPage(),
          ),
          GoRoute(
            path: '/returns',
            builder: (context, state) => const ReturnsListPage(),
          ),
          GoRoute(
            path: '/returns-list',
            builder: (context, state) => const ReturnsListPage(),
          ),
          GoRoute(
            path: '/credits',
            builder: (context, state) => const CreditsPage(),
          ),
          GoRoute(
            path: '/credits-list',
            builder: (context, state) => const CreditsPage(),
          ),
          GoRoute(
            path: '/cash',
            builder: (context, state) => const CashBoxPage(),
          ),

          // Compras / Órdenes de compra
          GoRoute(
            path: '/purchases',
            builder: (context, state) => const PurchaseOrdersListPage(),
          ),
          GoRoute(
            path: '/purchases/new',
            builder: (context, state) => const PurchaseOrderCreateManualPage(),
          ),
          GoRoute(
            path: '/purchases/edit/:id',
            builder: (context, state) {
              final id = int.tryParse(state.pathParameters['id'] ?? '');
              return PurchaseOrderCreateManualPage(orderId: id);
            },
          ),
          GoRoute(
            path: '/purchases/auto',
            builder: (context, state) => const PurchaseOrderCreateAutoPage(),
          ),
          GoRoute(
            path: '/purchases/receive/:id',
            builder: (context, state) {
              final id = int.tryParse(state.pathParameters['id'] ?? '');
              return PurchaseOrderReceivePage(orderId: id ?? 0);
            },
          ),
        ],
      ),
    ],
  );
}
