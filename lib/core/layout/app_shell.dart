import 'package:flutter/material.dart';
import '../constants/app_sizes.dart';
import 'sidebar.dart';
import 'topbar.dart';
import 'footer.dart';

/// Layout principal de la aplicación (Sidebar + Topbar + Content + Footer)
class AppShell extends StatelessWidget {
  final Widget child;

  const AppShell({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [scheme.surface, scheme.primary],
          ),
        ),
        child: Row(
          children: [
            // Sidebar
            const Sidebar(),

            // Contenido principal
            Expanded(
              child: Column(
                children: [
                  // Topbar
                  const Topbar(),

                  // Contenido
                  Expanded(
                    child: Container(
                      padding: const EdgeInsets.all(AppSizes.paddingL),
                      child: child,
                    ),
                  ),

                  // Footer
                  const Footer(),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
