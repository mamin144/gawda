import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gawda_app/core/error/app_failure.dart';
import 'package:gawda_app/core/error/failure_message.dart';
import 'package:gawda_app/core/widgets/paging_footer.dart';
import 'package:gawda_app/l10n/gen/app_localizations_ar.dart';

import '../../helpers/localized_app.dart';

void main() {
  final l10n = AppLocalizationsAr();

  Future<int> pump(
    WidgetTester tester, {
    bool loadingMore = false,
    AppFailure? loadMoreError,
  }) async {
    var taps = 0;
    await tester.pumpWidget(
      wrapLocalized(
        Scaffold(
          body: PagingFooter(
            loadingMore: loadingMore,
            loadMoreError: loadMoreError,
            onLoadMore: () => taps += 1,
          ),
        ),
      ),
    );
    await tester.pump();
    return taps;
  }

  testWidgets('offers the load-more button when idle', (tester) async {
    await pump(tester);

    expect(find.text(l10n.loadMore), findsOneWidget);
    expect(find.byType(CircularProgressIndicator), findsNothing);
  });

  testWidgets('shows a spinner while a page is in flight', (tester) async {
    await pump(tester, loadingMore: true);

    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    expect(find.text(l10n.loadMore), findsNothing);
  });

  testWidgets('shows the failure and a retry when the extra page failed', (tester) async {
    await pump(tester, loadMoreError: const NetworkFailure());

    expect(find.text(failureMessage(const NetworkFailure(), l10n)), findsOneWidget);
    expect(find.text(l10n.retry), findsOneWidget);
    expect(find.byType(CircularProgressIndicator), findsNothing);
  });

  testWidgets('the retry asks for the page again', (tester) async {
    var taps = 0;
    await tester.pumpWidget(
      wrapLocalized(
        Scaffold(
          body: PagingFooter(
            loadingMore: false,
            loadMoreError: const NetworkFailure(),
            onLoadMore: () => taps += 1,
          ),
        ),
      ),
    );
    await tester.pump();

    await tester.tap(find.text(l10n.retry));
    await tester.pump();

    expect(taps, 1);
  });
}
