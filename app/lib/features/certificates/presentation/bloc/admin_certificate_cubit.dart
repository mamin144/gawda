import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:fpdart/fpdart.dart';

import '../../../../core/error/app_failure.dart';
import '../../../cumulative/domain/entities/site_cumulative_total.dart';
import '../../../cumulative/domain/repositories/cumulative_repository.dart';
import '../../../sites/domain/entities/site.dart';
import '../../../sites/domain/repositories/sites_repository.dart';
import '../../domain/entities/attachment.dart';
import '../../domain/entities/certificate.dart';
import '../../domain/repositories/certificates_repository.dart';

/// One certificate under admin review, with its attachments and its site.
sealed class AdminCertificateState {
  const AdminCertificateState();
}

final class AdminCertificateLoading extends AdminCertificateState {
  const AdminCertificateLoading();

  @override
  bool operator ==(Object other) => other is AdminCertificateLoading;

  @override
  int get hashCode => (AdminCertificateLoading).hashCode;
}

final class AdminCertificateLoaded extends AdminCertificateState {
  const AdminCertificateLoaded({
    required this.certificate,
    this.attachments = const [],
    this.site,
    this.siteTotals,
    this.actionError,
    this.actionInFlight = false,
  });

  final Certificate certificate;
  final List<Attachment> attachments;

  /// The certificate's site, or null when the caller cannot see it in the
  /// site list (RLS); the page then shows the id-less header.
  final Site? site;

  /// The certificate's site totals, for the declared-total variance row; null
  /// when RLS hides them or the read fails, and the row is then left out.
  final SiteCumulativeTotal? siteTotals;

  /// The last action's failure, kept so the page can show it once.
  final AppFailure? actionError;

  /// An action (approve, return, reopen) is in flight.
  final bool actionInFlight;

  AdminCertificateLoaded copyWith({
    Certificate? certificate,
    List<Attachment>? attachments,
    Site? site,
    SiteCumulativeTotal? siteTotals,
    AppFailure? actionError,
    bool clearActionError = false,
    bool? actionInFlight,
  }) => AdminCertificateLoaded(
    certificate: certificate ?? this.certificate,
    attachments: attachments ?? this.attachments,
    site: site ?? this.site,
    siteTotals: siteTotals ?? this.siteTotals,
    actionError: clearActionError ? null : (actionError ?? this.actionError),
    actionInFlight: actionInFlight ?? this.actionInFlight,
  );

  @override
  bool operator ==(Object other) =>
      other is AdminCertificateLoaded &&
      other.certificate == certificate &&
      listEquals(other.attachments, attachments) &&
      other.site == site &&
      other.siteTotals == siteTotals &&
      other.actionError == actionError &&
      other.actionInFlight == actionInFlight;

  @override
  int get hashCode => Object.hash(
    certificate,
    Object.hashAll(attachments),
    site,
    siteTotals,
    actionError,
    actionInFlight,
  );
}

final class AdminCertificateError extends AdminCertificateState {
  const AdminCertificateError(this.failure);

  final AppFailure failure;

  @override
  bool operator ==(Object other) => other is AdminCertificateError && other.failure == failure;

  @override
  int get hashCode => Object.hash(AdminCertificateError, failure);
}

/// Admin review of a single certificate: load it, approve it for signing,
/// return it with a note, reopen it with a reason, and sign attachment URLs.
///
/// Every transition is enforced by the database guards; a `Left` is shown to
/// the admin and leaves the certificate on screen untouched.
class AdminCertificateCubit extends Cubit<AdminCertificateState> {
  AdminCertificateCubit(this._certs, this._sites, this._cumulative)
    : super(const AdminCertificateLoading());

  final CertificatesRepository _certs;
  final SitesRepository _sites;
  final CumulativeRepository _cumulative;

  String? _id;

  /// Loads [id] with its attachments and its site.
  Future<void> open(String id) async {
    _id = id;
    emit(const AdminCertificateLoading());
    final certificate = await _certs.getById(id);
    if (isClosed) {
      return;
    }
    if (certificate case Left(value: final failure)) {
      emit(AdminCertificateError(failure));
      return;
    }
    final attachments = await _certs.listAttachments(id);
    if (isClosed) {
      return;
    }
    if (attachments case Left(value: final failure)) {
      emit(AdminCertificateError(failure));
      return;
    }
    final record = certificate.getOrElse((_) => throw StateError('checked above'));
    final sites = await _sites.list();
    if (isClosed) {
      return;
    }
    final visible = sites.getOrElse((_) => const <Site>[]);
    // Information for the variance row only: a failed read never blocks the
    // review, it just leaves the row out.
    final totals = await _cumulative.siteTotals(siteId: record.siteId);
    if (isClosed) {
      return;
    }
    final rows = totals.getOrElse((_) => const <SiteCumulativeTotal>[]);
    emit(
      AdminCertificateLoaded(
        certificate: record,
        attachments: attachments.getOrElse((_) => const <Attachment>[]),
        site: visible.where((site) => site.id == record.siteId).firstOrNull,
        siteTotals: rows.where((row) => row.siteId == record.siteId).firstOrNull,
      ),
    );
  }

  /// Moves an in-review certificate to awaiting signature.
  Future<bool> approveForSigning() => _act((id) => _certs.approveForSigning(id));

  /// Returns an in-review certificate to the site user with a required note.
  Future<bool> returnWithNote(String note) => _act((id) => _certs.returnWithNote(id, note));

  /// Reopens an approved certificate with a required reason.
  Future<bool> reopen(String reason) => _act((id) => _certs.reopen(id, reason));

  /// A fresh signed URL for [attachment]. Never cached: the URL expires after
  /// five minutes, so a cached one would hand the admin a dead link.
  Future<String?> signedUrlFor(Attachment attachment) async {
    final result = await _certs.signedUrl(attachment.storagePath);
    if (isClosed) {
      return null;
    }
    switch (result) {
      case Left(value: final failure):
        if (state case final AdminCertificateLoaded loaded) {
          emit(loaded.copyWith(actionError: failure));
        }
        return null;
      case Right(value: final url):
        return url;
    }
  }

  Future<bool> _act(Future<Either<AppFailure, Certificate>> Function(String id) run) async {
    final id = _id;
    if (id == null || state is! AdminCertificateLoaded) {
      return false;
    }
    final loaded = state as AdminCertificateLoaded;
    emit(loaded.copyWith(actionInFlight: true, clearActionError: true));
    final result = await run(id);
    if (isClosed) {
      return false;
    }
    switch (result) {
      case Left(value: final failure):
        emit(loaded.copyWith(actionError: failure));
        return false;
      case Right(value: final updated):
        // The transition RPC returns the new row, so show it straight away:
        // re-reading it could fail and hide a transition that succeeded.
        emit(
          AdminCertificateLoaded(
            certificate: updated,
            attachments: loaded.attachments,
            site: loaded.site,
            siteTotals: loaded.siteTotals,
          ),
        );
        await _refreshAttachments(id);
        return true;
    }
  }

  /// Re-reads the attachments after a successful transition. A failure here is
  /// reported as an action error, never as a page error: the transition itself
  /// went through and the certificate on screen is the row the RPC returned.
  Future<void> _refreshAttachments(String id) async {
    final attachments = await _certs.listAttachments(id);
    if (isClosed || state is! AdminCertificateLoaded) {
      return;
    }
    final loaded = state as AdminCertificateLoaded;
    switch (attachments) {
      case Left(value: final failure):
        emit(loaded.copyWith(actionError: failure));
      case Right(value: final list):
        emit(loaded.copyWith(attachments: list));
    }
  }
}
