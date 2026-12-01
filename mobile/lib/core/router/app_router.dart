import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../features/account/presentation/account_screen.dart';
import '../../features/appointments/presentation/appointments_screen.dart';
import '../../features/auth/application/session_controller.dart';
import '../../features/auth/presentation/login_screen.dart';
import '../../features/auth/presentation/pin_screen.dart';
import '../../features/auth/presentation/splash_screen.dart';
import '../../features/branches/presentation/branch_editor_screen.dart';
import '../../features/branches/presentation/branches_screen.dart';
import '../../features/catalog/data/catalog_repository.dart';
import '../../features/catalog/presentation/catalog_entries_screen.dart';
import '../../features/catalog/presentation/catalog_screen.dart';
import '../../features/catalog/presentation/service_editor_screen.dart';
import '../../features/customers/presentation/customer_editor_screen.dart';
import '../../features/customers/presentation/customers_screen.dart';
import '../../features/devices/presentation/devices_screen.dart';
import '../../features/expenses/presentation/expenses_screen.dart';
import '../../features/home/presentation/app_shell.dart';
import '../../features/home/presentation/home_screen.dart';
import '../../features/home/presentation/home_sections.dart';
import '../../features/inventory/presentation/inventory_screen.dart';
import '../../features/inventory/presentation/stock_issue_screen.dart';
import '../../features/offers/presentation/offers_screen.dart';
import '../../features/staff_affairs/presentation/staff_affairs_screen.dart';
import '../../features/orders/presentation/check_in_screen.dart';
import '../../features/orders/presentation/checkout_screen.dart';
import '../../features/orders/presentation/order_screen.dart';
import '../../features/orders/presentation/queue_screen.dart';
import '../../features/roles/presentation/role_editor_screen.dart';
import '../../features/roles/presentation/roles_screen.dart';
import '../../features/settings/presentation/settings_screen.dart';
import '../../features/reports/presentation/daily_sales_screen.dart';
import '../../features/reports/presentation/financial_reports_screen.dart';
import '../../features/reports/presentation/management_report_screens.dart';
import '../../features/reports/presentation/reports_screen.dart';
import '../../features/shifts/presentation/shift_screen.dart';
import '../../features/staff/presentation/staff_editor_screen.dart';
import '../../features/staff/presentation/staff_screen.dart';
import '../auth/route_permissions.dart';

final routerProvider = Provider<GoRouter>((ref) {
  final sessionChanges = ValueNotifier<int>(0);
  ref.listen(sessionProvider, (_, _) => sessionChanges.value++);
  ref.onDispose(sessionChanges.dispose);

  return GoRouter(
    initialLocation: '/',
    refreshListenable: sessionChanges,
    redirect: (context, state) {
      final session = ref.read(sessionProvider);
      final location = state.matchedLocation;

      if (!session.hasValue) {
        return location == '/splash' ? null : '/splash';
      }

      final me = session.value;

      // The PIN screen serves both signed-out devices and signed-in staff handing over.
      if (location == '/pin') {
        return null;
      }
      if (me == null) {
        return location == '/login' ? null : '/login';
      }
      if (location == '/login' || location == '/splash') {
        return '/';
      }

      // PermissionGuard: sections the user may not open fall back to home (the server would refuse anyway).
      return canOpen(state.uri.path, me) ? null : '/';
    },
    routes: [
      GoRoute(path: '/splash', builder: (_, _) => const SplashScreen()),
      GoRoute(path: '/login', builder: (_, _) => const LoginScreen()),
      GoRoute(path: '/pin', builder: (_, _) => const PinScreen()),
      // Every signed-in screen, framed to the screen's size (a side menu on tablets and large screens).
      ShellRoute(
        builder: (_, state, child) => AppShell(location: state.uri.path, child: child),
        routes: [
          GoRoute(path: '/', builder: (_, _) => const HomeScreen()),
          GoRoute(
            path: '/roles',
            builder: (_, _) => const RolesScreen(),
            routes: [
              GoRoute(path: 'new', builder: (_, _) => const RoleEditorScreen()),
              GoRoute(
                path: ':roleId',
                builder: (_, state) => RoleEditorScreen(roleId: int.parse(state.pathParameters['roleId']!)),
              ),
            ],
          ),
          GoRoute(
            path: '/staff',
            builder: (_, _) => const StaffScreen(),
            routes: [
              GoRoute(path: 'new', builder: (_, _) => const StaffEditorScreen()),
              GoRoute(
                path: ':staffId',
                builder: (_, state) => StaffEditorScreen(staffId: state.pathParameters['staffId']),
              ),
            ],
          ),
          GoRoute(
            path: '/queue',
            builder: (_, _) => const QueueScreen(),
            routes: [
              GoRoute(
                path: 'new',
                builder: (_, state) => CheckInScreen(branchId: state.uri.queryParameters['branch']!),
              ),
              GoRoute(
                path: 'today',
                builder: (_, state) => QueueTodayScreen(branchId: state.uri.queryParameters['branch']),
              ),
              GoRoute(
                path: ':orderId',
                builder: (_, state) => OrderScreen(orderId: state.pathParameters['orderId']!),
              ),
            ],
          ),
          GoRoute(
            path: '/checkout/:orderId',
            builder: (_, state) => CheckoutScreen(orderId: state.pathParameters['orderId']!),
          ),
          GoRoute(
            path: '/shift',
            builder: (_, state) => ShiftScreen(branchId: state.uri.queryParameters['branch']),
          ),
          GoRoute(path: '/inventory', builder: (_, _) => const InventoryScreen()),
          GoRoute(
            path: '/stock-issue',
            builder: (_, state) => StockIssueScreen(branchId: state.uri.queryParameters['branch']),
          ),
          GoRoute(path: '/staff-affairs', builder: (_, _) => const StaffAffairsScreen()),
          GoRoute(path: '/offers', builder: (_, _) => const OffersScreen()),
          GoRoute(path: '/expenses', builder: (_, _) => const ExpensesScreen()),
          GoRoute(
            path: '/reports',
            builder: (_, _) => const ReportsScreen(),
            routes: [
              GoRoute(path: 'daily', builder: (_, _) => const DailySalesScreen()),
              GoRoute(path: 'cash', builder: (_, _) => const CashControlScreen()),
              GoRoute(path: 'operations', builder: (_, _) => const OperationsReportScreen()),
              GoRoute(path: 'customers', builder: (_, _) => const CustomersReportScreen()),
            ],
          ),
          GoRoute(path: '/finance', builder: (_, _) => const FinancialReportsScreen()),
          GoRoute(path: '/appointments', builder: (_, _) => const AppointmentsScreen()),
          GoRoute(
            path: '/more/:groupId',
            builder: (_, state) => SectionGroupScreen(groupId: state.pathParameters['groupId']!),
          ),
          GoRoute(path: '/devices', builder: (_, _) => const DevicesScreen()),
          GoRoute(path: '/settings', builder: (_, _) => const SettingsScreen()),
          GoRoute(path: '/account', builder: (_, _) => const AccountScreen()),
          GoRoute(
            path: '/customers',
            builder: (_, _) => const CustomersScreen(),
            routes: [
              GoRoute(path: 'new', builder: (_, _) => const CustomerEditorScreen()),
              GoRoute(
                path: ':customerId',
                builder: (_, state) => CustomerEditorScreen(customerId: state.pathParameters['customerId']),
              ),
            ],
          ),
          GoRoute(
            path: '/catalog',
            builder: (_, _) => const CatalogScreen(),
            routes: [
              GoRoute(
                path: 'sizes',
                builder: (_, _) => const CatalogEntriesScreen(kind: CatalogEntryKind.vehicleSize),
              ),
              GoRoute(
                path: 'categories',
                builder: (_, _) => const CatalogEntriesScreen(kind: CatalogEntryKind.serviceCategory),
              ),
              GoRoute(path: 'services/new', builder: (_, _) => const ServiceEditorScreen()),
              GoRoute(
                path: 'services/:serviceId',
                builder: (_, state) => ServiceEditorScreen(serviceId: state.pathParameters['serviceId']),
              ),
            ],
          ),
          GoRoute(
            path: '/branches',
            builder: (_, _) => const BranchesScreen(),
            routes: [
              GoRoute(path: 'new', builder: (_, _) => const BranchEditorScreen()),
              GoRoute(
                path: ':branchId',
                builder: (_, state) => BranchEditorScreen(branchId: state.pathParameters['branchId']),
              ),
            ],
          ),
        ],
      ),
    ],
  );
});
