import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_status_colors.dart';
import '../../../../l10n/gen/app_localizations.dart';
import '../../domain/money_minor_units.dart';
import 'money_text.dart';

/// Shown in the middle of the ring when there is no share to show: nothing has
/// been tested yet, or a figure did not arrive as an exact decimal.
const String kCollectionRateUnavailableGlyph = '—';

/// How much of what was tested for has been collected, drawn as a ring.
///
/// The ring is decoration over figures that are already on the screen: the
/// percent, both amounts and their labels are all text, so the chart carries no
/// meaning that colour alone conveys. Nothing here is computed from the ring —
/// the amounts are the exact decimal text PostgreSQL produced, and the percent
/// is derived in integer minor units for display only.
class CollectionRateRing extends StatelessWidget {
  const CollectionRateRing({
    super.key,
    required this.testsTotal,
    required this.collectedTotal,
    required this.remaining,
    this.diameter = 132,
  });

  /// `CF`: everything tested for, as exact decimal text.
  final String testsTotal;

  /// `CG`: everything collected, as exact decimal text.
  final String collectedTotal;

  /// Their signed difference, as exact decimal text.
  final String remaining;

  final double diameter;

  /// `null` when there is nothing to take a share of, or when an amount is not
  /// an exact decimal — a dashboard degrades to a dash rather than throwing on
  /// one malformed row.
  int? get _percent {
    try {
      return collectionPercent(
        collectedMinor: amountToSignedMinorUnits(collectedTotal),
        testsMinor: amountToSignedMinorUnits(testsTotal),
      );
    } on FormatException {
      return null;
    }
  }

  bool get _isOverpaid => remaining.trim().startsWith('-');

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final spacing = theme.extension<AppSpacing>()!;
    final statusColors = theme.extension<AppStatusColors>()!;
    final l10n = AppLocalizations.of(context);
    final percent = _percent;

    final centre = percent == null
        ? kCollectionRateUnavailableGlyph
        : l10n.collectionRatePercent(percent);

    return Card(
      child: Padding(
        padding: EdgeInsets.all(spacing.lg),
        child: Wrap(
          spacing: spacing.xl,
          runSpacing: spacing.lg,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            Semantics(
              container: true,
              label: percent == null
                  ? l10n.collectionRateNone
                  : '${l10n.collectionRate} ${l10n.collectionRatePercent(percent)}',
              child: ExcludeSemantics(
                child: SizedBox(
                  width: diameter,
                  height: diameter,
                  child: CustomPaint(
                    painter: _RingPainter(
                      // 150% fills the ring; the marker beside it says why.
                      fraction: percent == null ? 0 : (percent / 100).clamp(0.0, 1.0),
                      track: theme.colorScheme.surfaceContainerHighest,
                      fill: _isOverpaid
                          ? statusColors.needsReviewOnContainer
                          : theme.colorScheme.primary,
                      stroke: 14,
                      clockwise: Directionality.of(context) == TextDirection.ltr,
                    ),
                    child: Center(
                      child: Text(
                        centre,
                        style: theme.textTheme.headlineMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
            Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(l10n.collectionRate, style: theme.textTheme.titleMedium),
                SizedBox(height: spacing.sm),
                _LegendRow(
                  filled: true,
                  color: _isOverpaid
                      ? statusColors.needsReviewOnContainer
                      : theme.colorScheme.primary,
                  label: l10n.totalCollected,
                  amount: collectedTotal,
                ),
                SizedBox(height: spacing.xs),
                _LegendRow(
                  filled: false,
                  color: theme.colorScheme.outline,
                  label: l10n.totalRemaining,
                  amount: remaining,
                ),
                if (_isOverpaid) ...[
                  SizedBox(height: spacing.sm),
                  Text(
                    l10n.overpaidMarker,
                    style: theme.textTheme.labelMedium?.copyWith(
                      color: statusColors.needsReviewOnContainer,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// One legend entry. The marker is filled or outlined as well as coloured, so
/// the two series stay apart without relying on colour.
class _LegendRow extends StatelessWidget {
  const _LegendRow({
    required this.filled,
    required this.color,
    required this.label,
    required this.amount,
  });

  final bool filled;
  final Color color;
  final String label;
  final String amount;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final spacing = theme.extension<AppSpacing>()!;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 12,
          height: 12,
          decoration: BoxDecoration(
            color: filled ? color : Colors.transparent,
            border: Border.all(color: color, width: 2),
            borderRadius: BorderRadius.circular(3),
          ),
        ),
        SizedBox(width: spacing.sm),
        Text(
          label,
          style: theme.textTheme.labelLarge?.copyWith(color: theme.colorScheme.onSurfaceVariant),
        ),
        SizedBox(width: spacing.sm),
        MoneyText(amount, style: theme.textTheme.titleSmall),
      ],
    );
  }
}

class _RingPainter extends CustomPainter {
  const _RingPainter({
    required this.fraction,
    required this.track,
    required this.fill,
    required this.stroke,
    required this.clockwise,
  });

  final double fraction;
  final Color track;
  final Color fill;
  final double stroke;

  /// An Arabic screen reads right to left, so the arc grows that way too.
  final bool clockwise;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Rect.fromLTWH(
      stroke / 2,
      stroke / 2,
      size.width - stroke,
      size.height - stroke,
    );
    final base = Paint()
      ..color = track
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke;
    canvas.drawArc(rect, 0, math.pi * 2, false, base);

    if (fraction <= 0) return;
    final arc = Paint()
      ..color = fill
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke
      ..strokeCap = StrokeCap.round;
    final sweep = math.pi * 2 * fraction;
    canvas.drawArc(rect, -math.pi / 2, clockwise ? sweep : -sweep, false, arc);
  }

  @override
  bool shouldRepaint(_RingPainter old) =>
      old.fraction != fraction ||
      old.track != track ||
      old.fill != fill ||
      old.stroke != stroke ||
      old.clockwise != clockwise;
}
