// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Arabic (`ar`).
class AppLocalizationsAr extends AppLocalizations {
  AppLocalizationsAr([String locale = 'ar']) : super(locale);

  @override
  String get appTitle => 'نظام متابعة الجودة المالية للمواقع';

  @override
  String get loginTitle => 'تسجيل الدخول';

  @override
  String get emailLabel => 'البريد الإلكتروني';

  @override
  String get passwordLabel => 'كلمة المرور';

  @override
  String get loginButton => 'دخول';

  @override
  String get logoutButton => 'تسجيل الخروج';

  @override
  String get fieldRequired => 'هذا الحقل مطلوب';

  @override
  String get invalidEmail => 'أدخل بريدًا إلكترونيًا صحيحًا';

  @override
  String get errorInvalidCredentials => 'البريد الإلكتروني أو كلمة المرور غير صحيحة';

  @override
  String get errorNetwork => 'تعذر الاتصال بالخادم. تحقق من اتصالك بالإنترنت';

  @override
  String get errorServer => 'حدث خطأ في الخادم. حاول مرة أخرى لاحقًا';

  @override
  String get errorUnexpected => 'حدث خطأ غير متوقع';

  @override
  String get errorAccountInactive => 'هذا الحساب غير مفعّل. تواصل مع المسؤول';

  @override
  String get errorConfig => 'إعدادات التطبيق غير مكتملة. تواصل مع المسؤول';

  @override
  String get loading => 'جارٍ التحميل...';

  @override
  String get emptyDefault => 'لا توجد بيانات';

  @override
  String get retry => 'إعادة المحاولة';

  @override
  String get adminHomeTitle => 'لوحة المسؤول';

  @override
  String get siteHomeTitle => 'لوحة الموقع';

  @override
  String welcomeUser(String name) {
    return 'مرحبًا، $name';
  }

  @override
  String get navOverview => 'نظرة عامة';

  @override
  String get navSites => 'المواقع';

  @override
  String get navUsers => 'المستخدمون';

  @override
  String get navReview => 'المراجعة';

  @override
  String get navRecords => 'السجلات';

  @override
  String get navAudit => 'سجل التغييرات';

  @override
  String get reviewQueueTitle => 'قائمة المراجعة';

  @override
  String get reviewQueueEmpty => 'لا توجد شهادات بانتظار المراجعة';

  @override
  String get loadMore => 'تحميل المزيد';

  @override
  String get errorSessionExpired => 'انتهت الجلسة. سجّل الدخول مرة أخرى';

  @override
  String get errorDuplicate => 'هذه القيمة مستخدمة من قبل';

  @override
  String get errorForbidden => 'ليست لديك صلاحية لتنفيذ هذا الإجراء';

  @override
  String get errorBusinessRule => 'لا يمكن تنفيذ هذا الإجراء وفق قواعد النظام';

  @override
  String get errorHasSites => 'لا يمكن ترقية مستخدم مرتبط بمواقع إلى مسؤول. أزل ربط المواقع أولًا';

  @override
  String get errorAlreadyDeleted => 'تم حذف هذا العنصر من قبل';

  @override
  String get errorInvalidTransition => 'لا يمكن تنفيذ هذا الإجراء في الحالة الحالية للشهادة';

  @override
  String get errorNotFound => 'العنصر غير موجود';

  @override
  String get errorReturnNoteRequired => 'يجب كتابة ملاحظة الإرجاع';

  @override
  String get errorReopenReasonRequired => 'يجب كتابة سبب إعادة الفتح';

  @override
  String fieldTooLong(int max) {
    return 'يجب ألا يزيد عن $max حرفًا';
  }

  @override
  String get cancel => 'إلغاء';

  @override
  String get save => 'حفظ';

  @override
  String get sitesSearchHint => 'ابحث بالرمز أو الاسم';

  @override
  String get sitesFilterActive => 'النشطة';

  @override
  String get sitesFilterArchived => 'المؤرشفة';

  @override
  String get sitesFilterAll => 'الكل';

  @override
  String get sitesEmptyActive => 'لا توجد مواقع نشطة. أضف موقعًا جديدًا';

  @override
  String get sitesEmptyArchived => 'لا توجد مواقع مؤرشفة';

  @override
  String get sitesEmptyAll => 'لا توجد مواقع بعد. أضف موقعًا جديدًا';

  @override
  String get sitesEmptySearch => 'لا توجد مواقع مطابقة للبحث';

  @override
  String get siteActive => 'نشط';

  @override
  String get siteArchived => 'مؤرشف';

  @override
  String get siteAdd => 'إضافة موقع';

  @override
  String get siteAddTitle => 'إضافة موقع جديد';

  @override
  String get siteEditTitle => 'تعديل الموقع';

  @override
  String get siteCodeLabel => 'رمز الموقع';

  @override
  String get siteNameLabel => 'اسم الموقع';

  @override
  String get siteCodeDuplicate => 'رمز الموقع مستخدم لموقع آخر';

  @override
  String get siteCodeLocked => 'لا يمكن تغيير رمز الموقع بعد تسجيل شهادات عليه';

  @override
  String get siteActions => 'خيارات الموقع';

  @override
  String get siteEdit => 'تعديل';

  @override
  String get siteArchive => 'أرشفة';

  @override
  String get siteRestore => 'استعادة';

  @override
  String get siteArchiveConfirmTitle => 'أرشفة الموقع؟';

  @override
  String siteArchiveConfirmBody(String name) {
    return 'سينتقل الموقع «$name» إلى قائمة المواقع المؤرشفة. يمكنك استعادته لاحقًا.';
  }

  @override
  String get usersSearchHint => 'ابحث بالاسم أو البريد الإلكتروني';

  @override
  String get usersEmpty => 'لا يوجد مستخدمون بعد. ادعُ مستخدمًا جديدًا';

  @override
  String get usersEmptySearch => 'لا يوجد مستخدمون مطابقون للبحث';

  @override
  String get userInvite => 'دعوة مستخدم';

  @override
  String get userInviteTitle => 'دعوة مستخدم جديد';

  @override
  String get userEditTitle => 'تعديل المستخدم';

  @override
  String get userRoleLabel => 'الدور';

  @override
  String get userRoleAdmin => 'مسؤول';

  @override
  String get userRoleSiteUser => 'مستخدم موقع';

  @override
  String userSiteCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count موقع',
      many: '$count موقعًا',
      few: '$count مواقع',
      two: 'موقعان',
      one: 'موقع واحد',
      zero: 'لا مواقع',
    );
    return '$_temp0';
  }

  @override
  String get userActive => 'نشط';

  @override
  String get userInactive => 'غير نشط';

  @override
  String get userInvitePending => 'دعوة معلّقة';

  @override
  String get userFullNameLabel => 'الاسم الكامل';

  @override
  String get userSitesLabel => 'المواقع';

  @override
  String get userNoSites => 'لا مواقع مسندة';

  @override
  String get userActiveLabel => 'الحساب مفعّل';

  @override
  String get userSelfEditHint => 'لا يمكنك تغيير دورك أو تعطيل حسابك من هنا';

  @override
  String get userExists => 'هذا البريد الإلكتروني مسجّل من قبل';

  @override
  String get inviteInvalidSites => 'بعض المواقع المختارة غير صالحة. أعد المحاولة';

  @override
  String get inviteNotConfigured => 'خدمة الدعوات غير مهيأة. تواصل مع مسؤول النظام';

  @override
  String get lastAdminError => 'لا يمكن تعطيل آخر مسؤول أو تغيير دوره';

  @override
  String get certificateDate => 'تاريخ الشهادة';

  @override
  String get certificateAmount => 'المبلغ';

  @override
  String get certificateNotes => 'ملاحظات';

  @override
  String get certificateStatus => 'الحالة';

  @override
  String get certificateReturnedNote => 'ملاحظة الإرجاع';

  @override
  String get certificateSaveDraft => 'حفظ مسودة';

  @override
  String get certificateSubmit => 'إرسال';

  @override
  String get certificateSignedCopy => 'رفع النسخة الموقّعة';

  @override
  String get attachmentUpload => 'المرفقات';

  @override
  String get attachmentPickImage => 'صورة';

  @override
  String get attachmentPickFile => 'ملف';

  @override
  String get attachmentTooLarge => 'حجم الملف يتجاوز 2 ميجا';

  @override
  String get attachmentDuplicate => 'هذا الملف مرفوع من قبل';

  @override
  String get siteTabDashboard => 'الرئيسية';

  @override
  String get siteTabEntry => 'إدخال';

  @override
  String get siteTabRecords => 'السجلات';

  @override
  String get siteTabAccount => 'حسابي';

  @override
  String get certificatePeriod => 'فترة الشهادة';

  @override
  String get noCertificates => 'لا توجد شهادات بعد';

  @override
  String get certificateRecords => 'سجل الشهادات';

  @override
  String get certificateNew => 'شهادة جديدة';

  @override
  String get statusDraft => 'مسودة';

  @override
  String get statusInReview => 'قيد المراجعة';

  @override
  String get statusReturned => 'مُعادة للتعديل';

  @override
  String get statusAwaitingSignature => 'بانتظار التوقيع';

  @override
  String get statusApproved => 'معتمدة';

  @override
  String periodLabel(int year, String month, int half) {
    return '$year-$month (النصف $half)';
  }

  @override
  String periodHalfFirstLabel(String month, String year) {
    return '١ : ١٥ $month $year';
  }

  @override
  String periodHalfSecondLabel(String month, String year) {
    return '١٦ : آخر الشهر $month $year';
  }

  @override
  String get certificatePeriodPicker => 'فترة الشهادة';

  @override
  String get monthName1 => 'يناير';

  @override
  String get monthName2 => 'فبراير';

  @override
  String get monthName3 => 'مارس';

  @override
  String get monthName4 => 'أبريل';

  @override
  String get monthName5 => 'مايو';

  @override
  String get monthName6 => 'يونيو';

  @override
  String get monthName7 => 'يوليو';

  @override
  String get monthName8 => 'أغسطس';

  @override
  String get monthName9 => 'سبتمبر';

  @override
  String get monthName10 => 'أكتوبر';

  @override
  String get monthName11 => 'نوفمبر';

  @override
  String get monthName12 => 'ديسمبر';

  @override
  String get attachmentPickCamera => 'الكاميرا';

  @override
  String get attachmentPickGallery => 'المعرض';

  @override
  String get attachmentKindInitial => 'مرفق أولي';

  @override
  String get attachmentKindSigned => 'نسخة موقّعة';

  @override
  String get attachmentTypeNotAllowed => 'نوع الملف غير مسموح. المسموح: PDF أو JPG أو PNG';

  @override
  String get attachmentUploading => 'جارٍ رفع الملف...';

  @override
  String get attachmentRemove => 'حذف المرفق';

  @override
  String get attachmentRemoveConfirmTitle => 'حذف المرفق؟';

  @override
  String attachmentRemoveConfirmBody(String name) {
    return 'سيتم حذف «$name» من هذه الشهادة.';
  }

  @override
  String get certificateDelete => 'حذف الشهادة';

  @override
  String get certificateDeleteConfirmTitle => 'حذف الشهادة؟';

  @override
  String get certificateDeleteConfirmBody => 'سيتم حذف هذه المسودة ومرفقاتها.';

  @override
  String get certificateDraftSaved => 'تم حفظ المسودة';

  @override
  String get certificateAmountInvalid => 'أدخل مبلغًا صحيحًا بحد أقصى منزلتين عشريتين';

  @override
  String get deleteButton => 'حذف';

  @override
  String get actionApproveForSigning => 'موافقة مبدئية';

  @override
  String get actionReturn => 'إرجاع بملاحظة';

  @override
  String get actionReopen => 'إعادة فتح';

  @override
  String get returnDialogTitle => 'إرجاع الشهادة بملاحظة';

  @override
  String get returnNoteLabel => 'ملاحظة الإرجاع';

  @override
  String get reopenDialogTitle => 'إعادة فتح الشهادة';

  @override
  String get reopenReasonLabel => 'سبب إعادة الفتح';

  @override
  String get attachmentsTitle => 'المرفقات';

  @override
  String get attachmentOpen => 'فتح الملف';

  @override
  String get attachmentPreviewFailed => 'تعذر عرض الصورة';

  @override
  String get attachmentOpenFailed => 'تعذر فتح الملف على هذا الجهاز';

  @override
  String get certificateApproved => 'تمت الموافقة المبدئية على الشهادة';

  @override
  String get certificateReturned => 'تم إرجاع الشهادة إلى الموقع';

  @override
  String get certificateReopened => 'تمت إعادة فتح الشهادة';

  @override
  String get adminRecordsTitle => 'سجلات الشهادات';

  @override
  String get recordsSearchHint => 'ابحث برمز الموقع أو اسمه';

  @override
  String get recordsEmpty => 'لا توجد شهادات مسجّلة';

  @override
  String get recordsEmptySearch => 'لا توجد نتائج مطابقة للتصفية';

  @override
  String get filterSite => 'الموقع';

  @override
  String get filterPeriod => 'الفترة';

  @override
  String get filterStatus => 'الحالة';

  @override
  String get filterAll => 'الكل';

  @override
  String get filtersClear => 'مسح عوامل التصفية';

  @override
  String get auditTitle => 'سجل التغييرات';

  @override
  String get auditEmpty => 'لا توجد تغييرات مسجّلة';

  @override
  String get auditActorUnknown => 'مستخدم غير معروف';

  @override
  String get auditChangedFields => 'الحقول المتغيرة';

  @override
  String get auditReason => 'السبب';

  @override
  String get auditBefore => 'قبل';

  @override
  String get auditAfter => 'بعد';

  @override
  String get auditValueEmpty => '—';

  @override
  String get auditEntityCertificate => 'شهادة';

  @override
  String get auditEntityAttachment => 'مرفق';

  @override
  String get auditEntitySite => 'موقع';

  @override
  String get auditEntityProfile => 'مستخدم';

  @override
  String get auditActionSubmitCertificate => 'تقديم شهادة';

  @override
  String get auditActionReturnCertificate => 'إعادة شهادة للتعديل';

  @override
  String get auditActionApproveForSigning => 'اعتماد للتوقيع';

  @override
  String get auditActionReopenCertificate => 'إعادة فتح شهادة';

  @override
  String get auditActionDeleteCertificate => 'حذف شهادة';

  @override
  String get auditActionFinalizeWithSignedCopy => 'إرفاق النسخة الموقّعة';

  @override
  String get auditActionRemoveAttachment => 'حذف مرفق';

  @override
  String get auditActionRecordInitialFileDeleted => 'تسجيل حذف الملف الأولي';

  @override
  String get auditActionSiteCreated => 'إنشاء موقع';

  @override
  String get auditActionSiteUpdated => 'تعديل موقع';

  @override
  String get auditActionProfileUpdated => 'تعديل ملف مستخدم';

  @override
  String get auditActionAuditUserCreated => 'إنشاء مستخدم';

  @override
  String get auditActionUserSiteAdded => 'إضافة مستخدم إلى موقع';

  @override
  String get auditActionUserSiteRemoved => 'إزالة مستخدم من موقع';

  @override
  String get auditFieldId => 'المعرّف';

  @override
  String get auditFieldStatus => 'الحالة';

  @override
  String get auditFieldReturnNote => 'ملاحظة الإعادة';

  @override
  String get auditFieldDeletedAt => 'تاريخ الحذف';

  @override
  String get auditFieldDeleteReason => 'سبب الحذف';

  @override
  String get auditFieldSiteId => 'الموقع';

  @override
  String get auditFieldSiteIds => 'المواقع';

  @override
  String get auditFieldCertificateId => 'الشهادة';

  @override
  String get auditFieldStoragePath => 'مسار الملف';

  @override
  String get auditFieldSha256 => 'بصمة الملف';

  @override
  String get auditFieldRole => 'الدور';

  @override
  String get auditFieldFullName => 'الاسم الكامل';

  @override
  String get auditFieldIsActive => 'نشط';

  @override
  String get auditFieldCode => 'الكود';

  @override
  String get auditFieldName => 'الاسم';

  @override
  String get auditFieldArchivedAt => 'تاريخ الأرشفة';

  @override
  String get auditFieldCreatedAt => 'تاريخ الإنشاء';

  @override
  String get auditFieldUpdatedAt => 'تاريخ التعديل';

  @override
  String get auditFieldAmount => 'المبلغ';

  @override
  String get auditFieldCertificateDate => 'تاريخ الشهادة';

  @override
  String get auditFieldNotes => 'ملاحظات';

  @override
  String get auditFieldSubmittedAt => 'تاريخ التقديم';

  @override
  String get auditFieldLockedAt => 'تاريخ القفل';

  @override
  String get auditFieldKind => 'النوع';

  @override
  String get cumulativeTitle => 'الجودة المالية التراكمية';

  @override
  String get navCumulative => 'الجودة التراكمية';

  @override
  String get totalTests => 'إجمالي الاختبارات';

  @override
  String get totalCollected => 'إجمالي المحصل';

  @override
  String get totalRemaining => 'المتبقي';

  @override
  String get totalTestsInclusive => 'إجمالي الاختبارات شاملًا قيد المراجعة';

  @override
  String get totalRemainingInclusive => 'المتبقي شاملًا قيد المراجعة';

  @override
  String get exportCsv => 'تصدير CSV';

  @override
  String get exportSaved => 'تم حفظ الملف';

  @override
  String get exportCancelled => 'أُلغي الحفظ';

  @override
  String get pendingTests => 'قيد المراجعة';

  @override
  String get overpaidMarker => 'محصل بالزيادة';

  @override
  String get openingSettled => 'مسدد سابق';

  @override
  String get openingUnsettled => 'متبقي من الموازنة السابقة';

  @override
  String get siteCount => 'عدد المواقع';

  @override
  String get siteFinanceTitle => 'البيانات المالية للموقع';

  @override
  String get openingBalanceTitle => 'الرصيد الافتتاحي';

  @override
  String get cutoffDateLabel => 'تاريخ القطع';

  @override
  String get worksToCutoffLabel => 'أعمال حتى تاريخ القطع';

  @override
  String get settledFirstLabel => 'مسدد — الموازنة الأولى';

  @override
  String get settledSecondLabel => 'مسدد — الموازنة الثانية';

  @override
  String get sourceNoteLabel => 'مصدر البيانات';

  @override
  String get collectionsTitle => 'التحصيلات';

  @override
  String get collectionBucketLabel => 'بند التحصيل';

  @override
  String get collectionAmountLabel => 'مبلغ التحصيل';

  @override
  String get collectionDateLabel => 'تاريخ التحصيل';

  @override
  String get collectionReferenceLabel => 'رقم السند';

  @override
  String get collectionAddButton => 'إضافة تحصيل';

  @override
  String get collectionsEmpty => 'لا توجد تحصيلات مسجلة';

  @override
  String get collectionDeleteReason => 'سبب الحذف';

  @override
  String get collectionAmountInvalid =>
      'أدخل مبلغًا صحيحًا بحد أقصى منزلتين عشريتين، ويجوز أن يكون سالبًا';

  @override
  String get entryTabTests => 'الاختبارات';

  @override
  String get entryTabCollections => 'التحصيلات';

  @override
  String get declaredTestsTotalLabel => 'إجمالي الاختبارات حتى تاريخه';

  @override
  String get declaredCollectedTotalLabel => 'إجمالي ما تم تحصيله';

  @override
  String get computedBySystemLabel => 'حسب النظام';

  @override
  String declaredVarianceHint(String difference) {
    return 'الرقم المكتوب يختلف عن حسب النظام بمقدار $difference';
  }

  @override
  String get declaredFigureUnreadableHint =>
      'تعذّرت قراءة هذا الرقم، فلن يُحفظ. اكتبه بالأرقام فقط';

  @override
  String get declaredVarianceTitle => 'الإجمالي المكتوب مقابل حسب النظام';

  @override
  String get declaredVarianceMatches => 'مطابق لحسب النظام';

  @override
  String declaredVarianceDiffers(String difference) {
    return 'الفرق $difference';
  }

  @override
  String get declaredVarianceMissing => 'لم يكتب الموقع إجماليًا على الشهادة';

  @override
  String get declaredVarianceUnreadable => 'تعذّرت مقارنة الرقمين';

  @override
  String get letterDateLabel => 'تاريخ آخر جواب';

  @override
  String get letterAmountLabel => 'المبلغ المدفوع في الجواب';

  @override
  String get letterAttachmentLabel => 'مرفق الجواب';

  @override
  String get attachmentRequired => 'المرفق مطلوب';

  @override
  String get collectionRecorded => 'تم تسجيل التحصيل';

  @override
  String get errorAmountZero => 'المبلغ لا يمكن أن يكون صفرًا';

  @override
  String get errorSettledExceedsWorks =>
      'مجموع المسدد من الموازنتين لا يصح أن يزيد على إجمالي الأعمال حتى تاريخ الفصل';

  @override
  String get collectionRate => 'نسبة التحصيل';

  @override
  String collectionRatePercent(int percent) {
    return '$percent٪';
  }

  @override
  String get collectionRateNone => 'لا توجد نسبة تحصيل';

  @override
  String get topRemainingTitle => 'أعلى المواقع في المتبقي';

  @override
  String chartSiteSemantics(String site, String tests, String collected, String remaining) {
    return '$site: إجمالي الاختبارات $tests، إجمالي المحصل $collected، المتبقي $remaining';
  }

  @override
  String get dashboardTitle => 'لوحة الجودة المالية';

  @override
  String get dashboardPeriodSectionTitle => 'متابعة الفترة';

  @override
  String get dashboardStatusPanelTitle => 'الشهادات حسب الحالة';

  @override
  String get dashboardPeriodTotalsTitle => 'مبالغ شهادات الفترة لكل موقع';

  @override
  String get dashboardCertificateCount => 'عدد الشهادات';

  @override
  String get dashboardTotalAmount => 'مجموع المبالغ';

  @override
  String get dashboardNeedsAttentionTitle => 'تحتاج انتباه';

  @override
  String get dashboardNeedsAttentionEmpty => 'لا شيء يحتاج انتباهًا في هذه الفترة';

  @override
  String dashboardLateNotSubmitted(String date) {
    return 'لم تُرفع حتى موعد $date';
  }

  @override
  String siteLateNotSubmitted(String period, String date) {
    return 'شهادة فترة $period لم تُرفع وكان موعدها $date';
  }

  @override
  String siteLateSubmitted(String period, String date) {
    return 'رُفعت شهادة فترة $period بعد موعدها $date';
  }

  @override
  String dashboardLateSubmitted(String date) {
    return 'رُفعت متأخرة في $date';
  }
}
