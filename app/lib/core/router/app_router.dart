import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../features/admin/presentation/admin_shell.dart';
import '../../features/audit/presentation/pages/audit_log_page.dart';
import '../../features/auth/domain/entities/app_user.dart';
import '../../features/auth/domain/repositories/auth_repository.dart';
import '../../features/auth/presentation/bloc/login_cubit.dart';
import '../../features/auth/presentation/bloc/session_cubit.dart';
import '../../features/auth/presentation/pages/login_page.dart';
import '../../features/certificates/presentation/pages/admin_certificate_page.dart';
import '../../features/certificates/presentation/pages/admin_records_page.dart';
import '../../features/certificates/presentation/pages/review_queue_page.dart';
import '../../features/certificates/presentation/pages/site_shell.dart';
import '../../features/cumulative/presentation/pages/cumulative_dashboard_page.dart';
import '../../features/dashboard/presentation/widgets/period_section.dart';
import '../../features/cumulative/presentation/pages/site_finance_page.dart';
import '../../features/sites/presentation/pages/sites_page.dart';
import '../../features/users/presentation/pages/users_page.dart';
import '../widgets/loading_view.dart';

/// Pure redirect logic, unit-tested without a router or widget tree.
/// Role comes from the session (sourced from `profiles`), never from the URL.
String? resolveRedirect({required SessionState session, required String location}) =>
    switch (session) {
      SessionUnknown() => location == '/splash' ? null : '/splash',
      SessionUnauthenticated() || SessionInactive() => location == '/login' ? null : '/login',
      SessionAuthenticated(:final user) => _authenticatedRedirect(user.role, location),
    };

String? _authenticatedRedirect(UserRole role, String location) {
  final home = role == UserRole.admin ? '/admin' : '/site';
  if (location == '/splash' || location == '/login') {
    return home;
  }
  if (_isUnder(location, '/admin') && role != UserRole.admin) {
    return '/site';
  }
  if (_isUnder(location, '/site') && role != UserRole.siteUser) {
    return '/admin';
  }
  return null;
}

/// Segment-prefix match: `/admin` and `/admin/...`, never `/administrator`.
bool _isUnder(String location, String root) => location == root || location.startsWith('$root/');

/// Re-runs router redirects whenever the session changes.
GoRouter buildRouter(SessionCubit cubit) => GoRouter(
  initialLocation: '/splash',
  refreshListenable: GoRouterRefreshStream(cubit.stream),
  redirect: (context, state) =>
      resolveRedirect(session: cubit.state, location: state.matchedLocation),
  routes: [
    GoRoute(path: '/splash', builder: (context, state) => const LoadingView()),
    GoRoute(
      path: '/login',
      builder: (context, state) => BlocProvider(
        create: (context) => LoginCubit(context.read<AuthRepository>()),
        child: const LoginPage(),
      ),
    ),
    ShellRoute(
      builder: (context, state, child) => AdminShell(child: child),
      routes: [
        // The cumulative figures are what an approver lands on, so they are
        // the admin root rather than a page behind it. The per-site drill-down
        // sits under its own segment: a ':siteId' child of '/admin' would
        // swallow '/admin/sites'.
        GoRoute(
          path: '/admin',
          builder: (context, state) => const CumulativeDashboardPage(footer: PeriodSection()),
        ),
        GoRoute(
          path: '/admin/finance/:siteId',
          builder: (context, state) => SiteFinancePage(siteId: state.pathParameters['siteId']!),
        ),
        GoRoute(path: '/admin/sites', builder: (context, state) => const SitesPage()),
        GoRoute(path: '/admin/users', builder: (context, state) => const UsersPage()),
        GoRoute(
          path: '/admin/review',
          builder: (context, state) => const ReviewQueuePage(),
          routes: [
            GoRoute(
              path: ':id',
              builder: (context, state) =>
                  AdminCertificatePage(certificateId: state.pathParameters['id']!),
            ),
          ],
        ),
        GoRoute(path: '/admin/records', builder: (context, state) => const AdminRecordsPage()),
        GoRoute(path: '/admin/audit', builder: (context, state) => const AuditLogPage()),
      ],
    ),
    GoRoute(path: '/site', builder: (context, state) => const SiteShell()),
  ],
);

/// Adapts a cubit stream to the [Listenable] API `go_router` expects.
class GoRouterRefreshStream extends ChangeNotifier {
  GoRouterRefreshStream(Stream<dynamic> stream) {
    _subscription = stream.asBroadcastStream().listen((_) => notifyListeners());
  }

  late final StreamSubscription<dynamic> _subscription;

  @override
  void dispose() {
    unawaited(_subscription.cancel());
    super.dispose();
  }
}
