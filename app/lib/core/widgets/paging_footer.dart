import 'package:flutter/material.dart';

import '../../l10n/gen/app_localizations.dart';
import '../error/app_failure.dart';
import '../error/failure_message.dart';
import '../theme/app_spacing.dart';

/// Shared footer of a paged list: the load-more button, the spinner while a
/// page is in flight, or the failure of the last attempt with a retry.
///
/// A failed extra page never replaces the rows already on screen, so the
/// message belongs here rather than in a full-page [ErrorView].
class PagingFooter extends StatelessWidget {
  const PagingFooter({
    super.key,
    required this.loadingMore,
    required this.onLoadMore,
    this.loadMoreError,
  });

  /// A page is in flight.
  final bool loadingMore;

  /// The last attempt's failure, if it failed.
  final AppFailure? loadMoreError;

  /// Asks for the next page (also used as the retry).
  final VoidCallback onLoadMore;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final spacing = theme.extension<AppSpacing>()!;
    final l10n = AppLocalizations.of(context);

    if (loadingMore) {
      return Center(
        child: Padding(
          padding: EdgeInsets.all(spacing.lg),
          child: const CircularProgressIndicator(),
        ),
      );
    }

    final failure = loadMoreError;
    if (failure != null) {
      return Center(
        child: Padding(
          padding: EdgeInsets.all(spacing.sm),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                failureMessage(failure, l10n),
                style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.error),
                textAlign: TextAlign.center,
              ),
              SizedBox(height: spacing.xs),
              TextButton(onPressed: onLoadMore, child: Text(l10n.retry)),
            ],
          ),
        ),
      );
    }

    return Center(
      child: TextButton(onPressed: onLoadMore, child: Text(l10n.loadMore)),
    );
  }
}
