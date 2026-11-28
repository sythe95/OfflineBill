import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:offline_bill/features/backup/presentation/backup_restore_screen.dart';
import 'package:offline_bill/features/business_profile/presentation/profile_setup_screen.dart';
import 'package:offline_bill/features/customers/presentation/customer_form_screen.dart';
import 'package:offline_bill/features/customers/presentation/customers_list_screen.dart';
import 'package:offline_bill/features/customers/presentation/customer_statement_screen.dart';
import 'package:offline_bill/features/dashboard/presentation/home_screen.dart';
import 'package:offline_bill/features/invoices/presentation/invoice_detail_screen.dart';
import 'package:offline_bill/features/invoices/presentation/invoice_editor_screen.dart';
import 'package:offline_bill/features/invoices/presentation/invoice_pdf_preview_screen.dart';
import 'package:offline_bill/features/invoices/presentation/invoice_review_screen.dart';
import 'package:offline_bill/features/invoices/presentation/invoices_list_screen.dart';
import 'package:offline_bill/features/services/presentation/service_form_screen.dart';
import 'package:offline_bill/features/services/presentation/services_list_screen.dart';
import 'package:offline_bill/features/settings/presentation/help_guide_screen.dart';
import 'package:offline_bill/features/settings/presentation/settings_screen.dart';

final GlobalKey<NavigatorState> _rootNavigatorKey =
    GlobalKey<NavigatorState>(debugLabel: 'rootNavigator');

/// Application route configuration using GoRouter.
final GoRouter appRouter = GoRouter(
  navigatorKey: _rootNavigatorKey,
  initialLocation: '/home',
  routes: <RouteBase>[
    StatefulShellRoute.indexedStack(
      builder: (context, state, navigationShell) {
        return AppNavigationScaffold(navigationShell: navigationShell);
      },
      branches: <StatefulShellBranch>[
        // Branch 0: Home
        StatefulShellBranch(
          routes: <RouteBase>[
            GoRoute(
              path: '/home',
              name: 'home',
              builder: (context, state) => const HomeScreen(),
            ),
          ],
        ),
        // Branch 1: Invoices
        StatefulShellBranch(
          routes: <RouteBase>[
            GoRoute(
              path: '/invoices',
              name: 'invoices',
              builder: (context, state) => const InvoicesListScreen(),
            ),
          ],
        ),
        // Branch 2: Customers
        StatefulShellBranch(
          routes: <RouteBase>[
            GoRoute(
              path: '/customers',
              name: 'customers',
              builder: (context, state) => const CustomersListScreen(),
            ),
          ],
        ),
        // Branch 3: Items
        StatefulShellBranch(
          routes: <RouteBase>[
            GoRoute(
              path: '/items',
              name: 'items',
              builder: (context, state) => const ServicesListScreen(),
            ),
            GoRoute(
              path: '/services',
              redirect: (context, state) => '/items',
            ),
          ],
        ),
      ],
    ),
    // Pushed routes for Customers
    GoRoute(
      path: '/customers/:id/statement',
      name: 'customer-statement',
      parentNavigatorKey: _rootNavigatorKey,
      builder: (context, state) => CustomerStatementScreen(
        customerId: state.pathParameters['id']!,
      ),
    ),
    GoRoute(
      path: '/customers/new',
      name: 'new-customer',
      parentNavigatorKey: _rootNavigatorKey,
      builder: (context, state) => const CustomerFormScreen(),
    ),
    GoRoute(
      path: '/customers/:id',
      name: 'edit-customer',
      parentNavigatorKey: _rootNavigatorKey,
      builder: (context, state) => CustomerFormScreen(
        customerId: state.pathParameters['id'],
      ),
    ),
    // Pushed routes for Items
    GoRoute(
      path: '/items/new',
      name: 'new-item',
      parentNavigatorKey: _rootNavigatorKey,
      builder: (context, state) => const ServiceFormScreen(),
    ),
    GoRoute(
      path: '/items/:id',
      name: 'edit-item',
      parentNavigatorKey: _rootNavigatorKey,
      builder: (context, state) => ServiceFormScreen(
        serviceId: state.pathParameters['id'],
      ),
    ),
    GoRoute(
      path: '/services/new',
      redirect: (context, state) => '/items/new',
    ),
    GoRoute(
      path: '/services/:id',
      redirect: (context, state) => '/items/${state.pathParameters['id']}',
    ),
    // Pushed routes for Invoices
    GoRoute(
      path: '/invoices/new',
      name: 'new-invoice',
      parentNavigatorKey: _rootNavigatorKey,
      builder: (context, state) => const InvoiceEditorScreen(),
    ),
    GoRoute(
      path: '/invoices/review',
      name: 'review-invoice',
      parentNavigatorKey: _rootNavigatorKey,
      builder: (context, state) => const InvoiceReviewScreen(),
    ),
    GoRoute(
      path: '/invoices/:id/edit',
      name: 'edit-invoice',
      parentNavigatorKey: _rootNavigatorKey,
      builder: (context, state) => InvoiceEditorScreen(
        invoiceId: state.pathParameters['id'],
      ),
    ),
    GoRoute(
      path: '/invoices/:id/pdf',
      name: 'invoice-pdf',
      parentNavigatorKey: _rootNavigatorKey,
      builder: (context, state) => InvoicePdfPreviewScreen(
        invoiceId: state.pathParameters['id']!,
      ),
    ),
    GoRoute(
      path: '/invoices/:id',
      name: 'invoice-detail',
      parentNavigatorKey: _rootNavigatorKey,
      builder: (context, state) => InvoiceDetailScreen(
        invoiceId: state.pathParameters['id']!,
      ),
    ),
    // Pushed route: Settings
    GoRoute(
      path: '/settings',
      name: 'settings',
      parentNavigatorKey: _rootNavigatorKey,
      builder: (context, state) => const SettingsScreen(),
    ),
    // Pushed route: Backup & Restore
    GoRoute(
      path: '/settings/backup',
      name: 'backup-restore',
      parentNavigatorKey: _rootNavigatorKey,
      builder: (context, state) => const BackupRestoreScreen(),
    ),
    // Pushed route: Help & User Guide
    GoRoute(
      path: '/settings/help',
      name: 'help-guide',
      parentNavigatorKey: _rootNavigatorKey,
      builder: (context, state) => const HelpGuideScreen(),
    ),
    // Pushed route: Profile Setup
    GoRoute(
      path: '/setup-profile',
      name: 'setup-profile',
      parentNavigatorKey: _rootNavigatorKey,
      builder: (context, state) => const ProfileSetupScreen(),
    ),
  ],
);

/// Shell scaffold providing persistent four-destination bottom navigation
/// and top app bar with settings affordance.
class AppNavigationScaffold extends StatelessWidget {
  const AppNavigationScaffold({
    required this.navigationShell,
    super.key,
  });

  final StatefulNavigationShell navigationShell;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: navigationShell,
      bottomNavigationBar: NavigationBar(
        selectedIndex: navigationShell.currentIndex,
        onDestinationSelected: (index) {
          navigationShell.goBranch(
            index,
            initialLocation: index == navigationShell.currentIndex,
          );
        },
        destinations: const <NavigationDestination>[
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home),
            label: 'Home',
          ),
          NavigationDestination(
            icon: Icon(Icons.receipt_long_outlined),
            selectedIcon: Icon(Icons.receipt_long),
            label: 'Invoices',
          ),
          NavigationDestination(
            icon: Icon(Icons.people_outline),
            selectedIcon: Icon(Icons.people),
            label: 'Customers',
          ),
          NavigationDestination(
            icon: Icon(Icons.inventory_2_outlined),
            selectedIcon: Icon(Icons.inventory_2),
            label: 'Items',
          ),
        ],
      ),
    );
  }
}
