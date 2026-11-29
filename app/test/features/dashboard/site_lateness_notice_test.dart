import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:gawda_app/core/error/app_failure.dart';
import 'package:gawda_app/core/error/result.dart';
import 'package:gawda_app/features/certificates/domain/certificate_periods.dart';
import 'package:gawda_app/features/dashboard/domain/entities/dashboard_totals.dart';
import 'package:gawda_app/features/dashboard/domain/repositories/dashboard_repository.dart';
import 'package:gawda_app/features/dashboard/presentation/widgets/site_lateness_notice.dart';
import 'package:gawda_app/l10n/gen/app_localizations_ar.dart';
import 'package:mocktail/mocktail.dart';

import '../../helpers/localized_app.dart';

class MockDashboardRepository extends Mock implements DashboardRepository {}

const _nov1 = PeriodRef(year: 2026, month: 11, half: 1);

PeriodLateness _late(Lateness lateness) => PeriodLateness(
  siteId: 's1',
  siteCode: 'A01',
  siteName: 'برج الشمال',
  dueOn: DateTime.utc(2026, 11, 18),
  lateness: lateness,
  submittedAt: lateness == Lateness.submittedLate ? DateTime(2026, 11, 19) : null,
  hasDraft: false,
);

void main() {
  final l10n = AppLocalizationsAr();
  late MockDashboardRepository repo;

  setUpAll(() => registerFallbackValue(_nov1));
  setUp(() => repo = MockDashboardRepository());

  Future<void> pumpNotice(WidgetTester tester, Result<List<PeriodLateness>> answer) async {
    when(() => repo.periodLateness(any())).thenAnswer((_) async => answer);
    await tester.pumpWidget(
      wrapLocalized(
        RepositoryProvider<DashboardRepository>.value(
          value: repo,
          child: Scaffold(body: SiteLatenessNotice(now: () => DateTime(2026, 11, 20))),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('asks about the period that most recently fell due', (tester) async {
    await pumpNotice(tester, const Right([]));

    verify(() => repo.periodLateness(_nov1)).called(1);
  });

  testWidgets('a certificate never submitted says so with its due day', (tester) async {
    await pumpNotice(tester, Right([_late(Lateness.notSubmitted)]));

    expect(
      find.text(l10n.siteLateNotSubmitted('١ : ١٥ نوفمبر 2026', '18 نوفمبر 2026')),
      findsOneWidget,
    );
  });

  testWidgets('a certificate submitted late says so with its due day', (tester) async {
    await pumpNotice(tester, Right([_late(Lateness.submittedLate)]));

    expect(
      find.text(l10n.siteLateSubmitted('١ : ١٥ نوفمبر 2026', '18 نوفمبر 2026')),
      findsOneWidget,
    );
  });

  testWidgets('a site on time sees nothing', (tester) async {
    await pumpNotice(tester, const Right([]));

    expect(find.byType(Card), findsNothing);
  });

  testWidgets('a failed read shows nothing rather than an error', (tester) async {
    // Lateness is information: it never replaces the dashboard with an error.
    await pumpNotice(tester, const Left(NetworkFailure()));

    expect(find.byType(Card), findsNothing);
    expect(find.text(l10n.errorNetwork), findsNothing);
  });
}
