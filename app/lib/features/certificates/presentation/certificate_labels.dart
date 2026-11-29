import 'package:flutter/material.dart';

import '../../../core/theme/app_status_colors.dart';
import '../../../l10n/gen/app_localizations.dart';
import '../domain/certificate_periods.dart';
import '../domain/entities/attachment_kind.dart';
import '../domain/entities/certificate_status.dart';

/// Arabic label for a certificate status (never the raw enum name).
String certificateStatusLabel(CertificateStatus status, AppLocalizations l10n) => switch (status) {
  CertificateStatus.draft => l10n.statusDraft,
  CertificateStatus.inReview => l10n.statusInReview,
  CertificateStatus.returned => l10n.statusReturned,
  CertificateStatus.awaitingSignature => l10n.statusAwaitingSignature,
  CertificateStatus.approved => l10n.statusApproved,
};

/// Status colours from [AppStatusColors] (PROJECT_PLAN section 11): green for
/// approved, yellow for anything still in the review path, red for returned,
/// grey for a draft that has not been submitted yet.
({Color container, Color on}) certificateStatusColors(ThemeData theme, CertificateStatus status) {
  final colors = theme.extension<AppStatusColors>()!;
  return switch (status) {
    CertificateStatus.approved => (
      container: colors.approvedContainer,
      on: colors.approvedOnContainer,
    ),
    CertificateStatus.inReview || CertificateStatus.awaitingSignature => (
      container: colors.needsReviewContainer,
      on: colors.needsReviewOnContainer,
    ),
    CertificateStatus.returned => (
      container: colors.lateOrReturnedContainer,
      on: colors.lateOrReturnedOnContainer,
    ),
    CertificateStatus.draft => (
      container: colors.archivedContainer,
      on: colors.archivedOnContainer,
    ),
  };
}

/// Arabic label for an attachment kind.
String attachmentKindLabel(AttachmentKind kind, AppLocalizations l10n) => switch (kind) {
  AttachmentKind.initial => l10n.attachmentKindInitial,
  AttachmentKind.signed => l10n.attachmentKindSigned,
};

/// `YYYY-MM (النصف N)` for a certificate period.
String periodLabel(int year, int month, int half, AppLocalizations l10n) =>
    l10n.periodLabel(year, month.toString().padLeft(2, '0'), half);

/// The date a certificate is stored under for a picked period: day 1 for the
/// first half, day 16 for the second. The database derives the period back
/// from this date, so both days land inside the half they stand for.
DateTime canonicalPeriodDate(PeriodRef period) =>
    DateTime(period.year, period.month, period.half == 1 ? 1 : 16);

/// `١ : ١٥ نوفمبر 2026` or `١٦ : آخر الشهر نوفمبر 2026` — the period as a site
/// user reads it on the entry form.
String periodPickerLabel(PeriodRef period, AppLocalizations l10n) {
  final month = _monthName(period.month, l10n);
  final year = period.year.toString();
  return period.half == 1
      ? l10n.periodHalfFirstLabel(month, year)
      : l10n.periodHalfSecondLabel(month, year);
}

/// `18 نوفمبر 2026`: a calendar day with the Arabic month name and Western
/// digits (Q10).
String arabicDayLabel(DateTime day, AppLocalizations l10n) =>
    '${day.day} ${_monthName(day.month, l10n)} ${day.year}';

String _monthName(int month, AppLocalizations l10n) => switch (month) {
  1 => l10n.monthName1,
  2 => l10n.monthName2,
  3 => l10n.monthName3,
  4 => l10n.monthName4,
  5 => l10n.monthName5,
  6 => l10n.monthName6,
  7 => l10n.monthName7,
  8 => l10n.monthName8,
  9 => l10n.monthName9,
  10 => l10n.monthName10,
  11 => l10n.monthName11,
  12 => l10n.monthName12,
  _ => throw ArgumentError.value(month, 'month', 'must be 1 to 12'),
};

/// Site users may edit a certificate and add files only while it is a draft
/// or was returned (mirrors the database guards). They never delete a
/// certificate or remove a file: that needs the owner's permission (Q21).
bool isEditableStatus(CertificateStatus status) =>
    status == CertificateStatus.draft || status == CertificateStatus.returned;
