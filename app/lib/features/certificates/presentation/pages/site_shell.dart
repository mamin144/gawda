import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../l10n/gen/app_localizations.dart';
import '../../../auth/presentation/bloc/session_cubit.dart';
import '../../../cumulative/domain/repositories/cumulative_repository.dart';
import '../../../cumulative/presentation/bloc/site_collection_cubit.dart';
import '../../../cumulative/presentation/pages/site_collection_entry_body.dart';
import '../../../sites/domain/repositories/sites_repository.dart';
import '../../domain/repositories/certificates_repository.dart';
import '../bloc/certificate_cubit.dart';
import 'certificate_entry_page.dart';
import 'site_dashboard_page.dart';
import 'site_records_page.dart';

const kTestsTabKey = Key('entry-tab-tests');
const kCollectionsTabKey = Key('entry-tab-collections');

/// Site-user shell: bottom navigation over Dashboard / Entry / Records /
/// Account. Owns the [CertificateCubit] shared by all tabs, and the
/// [SiteCollectionCubit] behind the entry tab's two forms.
class SiteShell extends StatelessWidget {
  const SiteShell({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(
          create: (context) => CertificateCubit(
            context.read<CertificatesRepository>(),
            context.read<SitesRepository>(),
          )..loadSitesAndRecords(),
        ),
        BlocProvider(
          create: (context) => SiteCollectionCubit(context.read<CumulativeRepository>())..load(),
        ),
      ],
      child: const _ShellView(),
    );
  }
}

class _ShellView extends StatefulWidget {
  const _ShellView();

  @override
  State<_ShellView> createState() => _ShellViewState();
}

class _ShellViewState extends State<_ShellView> {
  int _index = 0;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      body: IndexedStack(
        index: _index,
        children: [
          const SiteDashboardPage(),
          const _EntryTab(),
          SiteRecordsPage(onOpen: () => setState(() => _index = 1)),
          const _AccountTab(),
        ],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: (i) => setState(() => _index = i),
        destinations: [
          NavigationDestination(
            icon: const Icon(Icons.dashboard_outlined),
            label: l10n.siteTabDashboard,
          ),
          NavigationDestination(icon: const Icon(Icons.edit_note), label: l10n.siteTabEntry),
          NavigationDestination(icon: const Icon(Icons.list_alt), label: l10n.siteTabRecords),
          NavigationDestination(icon: const Icon(Icons.person_outline), label: l10n.siteTabAccount),
        ],
      ),
    );
  }
}

/// One entry page, two forms: الاختبارات (a certificate) and التحصيلات (a
/// letter from the finance authority).
class _EntryTab extends StatelessWidget {
  const _EntryTab();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final hasOpen = context.select<CertificateCubit, bool>(
      (c) => c.state is CertificateLoaded && (c.state as CertificateLoaded).certificate != null,
    );
    // The inclusive tests total per site: the figure a declared tests total
    // is compared against (approved plus under review).
    final computedTestsTotals = context.select<SiteCollectionCubit, Map<String, String>>(
      (c) => switch (c.state) {
        SiteCollectionLoaded(:final sites) => {
          for (final site in sites) site.siteId: site.testsTotalInclusive,
        },
        _ => const {},
      },
    );
    return DefaultTabController(
      length: 2,
      child: BlocListener<CertificateCubit, CertificateState>(
        // A certificate that changes status (submitted, returned) moves the
        // inclusive total, so the figures are read again.
        listenWhen: (prev, curr) => _statusOf(prev) != _statusOf(curr),
        listener: (context, _) => context.read<SiteCollectionCubit>().refreshTotals(),
        child: Scaffold(
          appBar: AppBar(
            title: Text(l10n.siteTabEntry),
            actions: [
              if (hasOpen)
                IconButton(
                  icon: const Icon(Icons.add),
                  tooltip: l10n.certificateNew,
                  onPressed: context.read<CertificateCubit>().newCertificate,
                ),
            ],
            bottom: TabBar(
              tabs: [
                Tab(key: kTestsTabKey, text: l10n.entryTabTests),
                Tab(key: kCollectionsTabKey, text: l10n.entryTabCollections),
              ],
            ),
          ),
          body: TabBarView(
            children: [
              CertificateEntryBody(computedTestsTotals: computedTestsTotals),
              const SiteCollectionEntryBody(),
            ],
          ),
        ),
      ),
    );
  }

  static Object? _statusOf(CertificateState state) =>
      state is CertificateLoaded ? (state.certificate?.id, state.certificate?.status) : null;
}

class _AccountTab extends StatelessWidget {
  const _AccountTab();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final state = context.watch<SessionCubit>().state;
    final user = state is SessionAuthenticated ? state.user : null;
    return Scaffold(
      appBar: AppBar(title: Text(l10n.siteTabAccount)),
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(user == null ? '' : l10n.welcomeUser(user.fullName)),
            const SizedBox(height: 24),
            FilledButton(
              onPressed: () => context.read<SessionCubit>().signOut(),
              child: Text(l10n.logoutButton),
            ),
          ],
        ),
      ),
    );
  }
}
