import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:fpdart/fpdart.dart';

import '../../../../core/error/app_failure.dart';
import '../../domain/entities/quality_grand_total.dart';
import '../../domain/entities/site_cumulative_total.dart';
import '../../domain/repositories/cumulative_repository.dart';

/// The cumulative dashboard screen state.
sealed class CumulativeState {
  const CumulativeState();
}

final class CumulativeInitial extends CumulativeState {
  const CumulativeInitial();
}

final class CumulativeLoading extends CumulativeState {
  const CumulativeLoading();
}

final class CumulativeLoaded extends CumulativeState {
  const CumulativeLoaded({required this.grandTotal, required this.rows});

  /// The one figure the owner signs off on, summed in PostgreSQL.
  final QualityGrandTotal grandTotal;

  /// One row per site the caller may see, ordered by site code.
  final List<SiteCumulativeTotal> rows;

  @override
  bool operator ==(Object other) =>
      other is CumulativeLoaded && other.grandTotal == grandTotal && listEquals(other.rows, rows);

  @override
  int get hashCode => Object.hash(CumulativeLoaded, grandTotal, Object.hashAll(rows));
}

final class CumulativeFailed extends CumulativeState {
  const CumulativeFailed(this.failure);

  final AppFailure failure;

  @override
  bool operator ==(Object other) => other is CumulativeFailed && other.failure == failure;

  @override
  int get hashCode => Object.hash(CumulativeFailed, failure);
}

/// Reads the grand total and the per-site rows together: the dashboard is only
/// meaningful when both arrive, so one failure fails the screen.
class CumulativeDashboardCubit extends Cubit<CumulativeState> {
  CumulativeDashboardCubit(this._repository) : super(const CumulativeInitial());

  final CumulativeRepository _repository;

  /// Discards the answer of a read that a newer one has already superseded.
  int _requestId = 0;

  /// First read: the screen has nothing to show, so it shows the loading view.
  Future<void> load() => _read(showLoading: true);

  /// Re-read after a change: the figures on screen stay until the new ones land.
  Future<void> refresh() => _read(showLoading: false);

  Future<void> _read({required bool showLoading}) async {
    final requestId = ++_requestId;
    if (showLoading) emit(const CumulativeLoading());

    final grandTotalFuture = _repository.grandTotal();
    final rowsFuture = _repository.siteTotals();
    final grandTotalResult = await grandTotalFuture;
    final rowsResult = await rowsFuture;
    if (requestId != _requestId || isClosed) return;

    switch ((grandTotalResult, rowsResult)) {
      case (Left(value: final failure), _):
        emit(CumulativeFailed(failure));
      case (_, Left(value: final failure)):
        emit(CumulativeFailed(failure));
      case (Right(value: final grandTotal), Right(value: final rows)):
        emit(CumulativeLoaded(grandTotal: grandTotal, rows: rows));
    }
  }
}
