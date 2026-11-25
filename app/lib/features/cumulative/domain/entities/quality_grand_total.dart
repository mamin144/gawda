import 'package:freezed_annotation/freezed_annotation.dart';

part 'quality_grand_total.freezed.dart';

/// The owner's `الجودة اجمالي` row: the three cumulative numbers summed by the
/// database over exactly the sites the caller may see, plus how many sites that
/// was and what is still pending.
///
/// Money is exact decimal text, never a `double`.
@freezed
abstract class QualityGrandTotal with _$QualityGrandTotal {
  const factory QualityGrandTotal({
    required int siteCount,
    required String testsTotal,
    required String collectedTotal,
    required String remaining,
    required String testsPending,
  }) = _QualityGrandTotal;

  const QualityGrandTotal._();

  /// Across every visible site, more was collected than tested for.
  bool get isOverpaid => remaining.startsWith('-');
}
