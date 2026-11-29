import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_ar.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'gen/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale) : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate = _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[Locale('ar')];

  /// No description provided for @appTitle.
  ///
  /// In ar, this message translates to:
  /// **'نظام متابعة الجودة المالية للمواقع'**
  String get appTitle;

  /// No description provided for @loginTitle.
  ///
  /// In ar, this message translates to:
  /// **'تسجيل الدخول'**
  String get loginTitle;

  /// No description provided for @emailLabel.
  ///
  /// In ar, this message translates to:
  /// **'البريد الإلكتروني'**
  String get emailLabel;

  /// No description provided for @passwordLabel.
  ///
  /// In ar, this message translates to:
  /// **'كلمة المرور'**
  String get passwordLabel;

  /// No description provided for @loginButton.
  ///
  /// In ar, this message translates to:
  /// **'دخول'**
  String get loginButton;

  /// No description provided for @logoutButton.
  ///
  /// In ar, this message translates to:
  /// **'تسجيل الخروج'**
  String get logoutButton;

  /// No description provided for @fieldRequired.
  ///
  /// In ar, this message translates to:
  /// **'هذا الحقل مطلوب'**
  String get fieldRequired;

  /// No description provided for @invalidEmail.
  ///
  /// In ar, this message translates to:
  /// **'أدخل بريدًا إلكترونيًا صحيحًا'**
  String get invalidEmail;

  /// No description provided for @errorInvalidCredentials.
  ///
  /// In ar, this message translates to:
  /// **'البريد الإلكتروني أو كلمة المرور غير صحيحة'**
  String get errorInvalidCredentials;

  /// No description provided for @errorNetwork.
  ///
  /// In ar, this message translates to:
  /// **'تعذر الاتصال بالخادم. تحقق من اتصالك بالإنترنت'**
  String get errorNetwork;

  /// No description provided for @errorServer.
  ///
  /// In ar, this message translates to:
  /// **'حدث خطأ في الخادم. حاول مرة أخرى لاحقًا'**
  String get errorServer;

  /// No description provided for @errorUnexpected.
  ///
  /// In ar, this message translates to:
  /// **'حدث خطأ غير متوقع'**
  String get errorUnexpected;

  /// No description provided for @errorAccountInactive.
  ///
  /// In ar, this message translates to:
  /// **'هذا الحساب غير مفعّل. تواصل مع المسؤول'**
  String get errorAccountInactive;

  /// No description provided for @errorConfig.
  ///
  /// In ar, this message translates to:
  /// **'إعدادات التطبيق غير مكتملة. تواصل مع المسؤول'**
  String get errorConfig;

  /// No description provided for @loading.
  ///
  /// In ar, this message translates to:
  /// **'جارٍ التحميل...'**
  String get loading;

  /// No description provided for @emptyDefault.
  ///
  /// In ar, this message translates to:
  /// **'لا توجد بيانات'**
  String get emptyDefault;

  /// No description provided for @retry.
  ///
  /// In ar, this message translates to:
  /// **'إعادة المحاولة'**
  String get retry;

  /// No description provided for @adminHomeTitle.
  ///
  /// In ar, this message translates to:
  /// **'لوحة المسؤول'**
  String get adminHomeTitle;

  /// No description provided for @siteHomeTitle.
  ///
  /// In ar, this message translates to:
  /// **'لوحة الموقع'**
  String get siteHomeTitle;

  /// No description provided for @welcomeUser.
  ///
  /// In ar, this message translates to:
  /// **'مرحبًا، {name}'**
  String welcomeUser(String name);

  /// No description provided for @navOverview.
  ///
  /// In ar, this message translates to:
  /// **'نظرة عامة'**
  String get navOverview;

  /// No description provided for @navSites.
  ///
  /// In ar, this message translates to:
  /// **'المواقع'**
  String get navSites;

  /// No description provided for @navUsers.
  ///
  /// In ar, this message translates to:
  /// **'المستخدمون'**
  String get navUsers;

  /// No description provided for @navReview.
  ///
  /// In ar, this message translates to:
  /// **'المراجعة'**
  String get navReview;

  /// No description provided for @navRecords.
  ///
  /// In ar, this message translates to:
  /// **'السجلات'**
  String get navRecords;

  /// No description provided for @navAudit.
  ///
  /// In ar, this message translates to:
  /// **'سجل التغييرات'**
  String get navAudit;

  /// No description provided for @reviewQueueTitle.
  ///
  /// In ar, this message translates to:
  /// **'قائمة المراجعة'**
  String get reviewQueueTitle;

  /// No description provided for @reviewQueueEmpty.
  ///
  /// In ar, this message translates to:
  /// **'لا توجد شهادات بانتظار المراجعة'**
  String get reviewQueueEmpty;

  /// No description provided for @loadMore.
  ///
  /// In ar, this message translates to:
  /// **'تحميل المزيد'**
  String get loadMore;

  /// No description provided for @errorSessionExpired.
  ///
  /// In ar, this message translates to:
  /// **'انتهت الجلسة. سجّل الدخول مرة أخرى'**
  String get errorSessionExpired;

  /// No description provided for @errorDuplicate.
  ///
  /// In ar, this message translates to:
  /// **'هذه القيمة مستخدمة من قبل'**
  String get errorDuplicate;

  /// No description provided for @errorForbidden.
  ///
  /// In ar, this message translates to:
  /// **'ليست لديك صلاحية لتنفيذ هذا الإجراء'**
  String get errorForbidden;

  /// No description provided for @errorBusinessRule.
  ///
  /// In ar, this message translates to:
  /// **'لا يمكن تنفيذ هذا الإجراء وفق قواعد النظام'**
  String get errorBusinessRule;

  /// No description provided for @errorHasSites.
  ///
  /// In ar, this message translates to:
  /// **'لا يمكن ترقية مستخدم مرتبط بمواقع إلى مسؤول. أزل ربط المواقع أولًا'**
  String get errorHasSites;

  /// No description provided for @errorAlreadyDeleted.
  ///
  /// In ar, this message translates to:
  /// **'تم حذف هذا العنصر من قبل'**
  String get errorAlreadyDeleted;

  /// No description provided for @errorInvalidTransition.
  ///
  /// In ar, this message translates to:
  /// **'لا يمكن تنفيذ هذا الإجراء في الحالة الحالية للشهادة'**
  String get errorInvalidTransition;

  /// No description provided for @errorNotFound.
  ///
  /// In ar, this message translates to:
  /// **'العنصر غير موجود'**
  String get errorNotFound;

  /// No description provided for @errorReturnNoteRequired.
  ///
  /// In ar, this message translates to:
  /// **'يجب كتابة ملاحظة الإرجاع'**
  String get errorReturnNoteRequired;

  /// No description provided for @errorReopenReasonRequired.
  ///
  /// In ar, this message translates to:
  /// **'يجب كتابة سبب إعادة الفتح'**
  String get errorReopenReasonRequired;

  /// No description provided for @fieldTooLong.
  ///
  /// In ar, this message translates to:
  /// **'يجب ألا يزيد عن {max} حرفًا'**
  String fieldTooLong(int max);

  /// No description provided for @cancel.
  ///
  /// In ar, this message translates to:
  /// **'إلغاء'**
  String get cancel;

  /// No description provided for @save.
  ///
  /// In ar, this message translates to:
  /// **'حفظ'**
  String get save;

  /// No description provided for @sitesSearchHint.
  ///
  /// In ar, this message translates to:
  /// **'ابحث بالرمز أو الاسم'**
  String get sitesSearchHint;

  /// No description provided for @sitesFilterActive.
  ///
  /// In ar, this message translates to:
  /// **'النشطة'**
  String get sitesFilterActive;

  /// No description provided for @sitesFilterArchived.
  ///
  /// In ar, this message translates to:
  /// **'المؤرشفة'**
  String get sitesFilterArchived;

  /// No description provided for @sitesFilterAll.
  ///
  /// In ar, this message translates to:
  /// **'الكل'**
  String get sitesFilterAll;

  /// No description provided for @sitesEmptyActive.
  ///
  /// In ar, this message translates to:
  /// **'لا توجد مواقع نشطة. أضف موقعًا جديدًا'**
  String get sitesEmptyActive;

  /// No description provided for @sitesEmptyArchived.
  ///
  /// In ar, this message translates to:
  /// **'لا توجد مواقع مؤرشفة'**
  String get sitesEmptyArchived;

  /// No description provided for @sitesEmptyAll.
  ///
  /// In ar, this message translates to:
  /// **'لا توجد مواقع بعد. أضف موقعًا جديدًا'**
  String get sitesEmptyAll;

  /// No description provided for @sitesEmptySearch.
  ///
  /// In ar, this message translates to:
  /// **'لا توجد مواقع مطابقة للبحث'**
  String get sitesEmptySearch;

  /// No description provided for @siteActive.
  ///
  /// In ar, this message translates to:
  /// **'نشط'**
  String get siteActive;

  /// No description provided for @siteArchived.
  ///
  /// In ar, this message translates to:
  /// **'مؤرشف'**
  String get siteArchived;

  /// No description provided for @siteAdd.
  ///
  /// In ar, this message translates to:
  /// **'إضافة موقع'**
  String get siteAdd;

  /// No description provided for @siteAddTitle.
  ///
  /// In ar, this message translates to:
  /// **'إضافة موقع جديد'**
  String get siteAddTitle;

  /// No description provided for @siteEditTitle.
  ///
  /// In ar, this message translates to:
  /// **'تعديل الموقع'**
  String get siteEditTitle;

  /// No description provided for @siteCodeLabel.
  ///
  /// In ar, this message translates to:
  /// **'رمز الموقع'**
  String get siteCodeLabel;

  /// No description provided for @siteNameLabel.
  ///
  /// In ar, this message translates to:
  /// **'اسم الموقع'**
  String get siteNameLabel;

  /// No description provided for @siteCodeDuplicate.
  ///
  /// In ar, this message translates to:
  /// **'رمز الموقع مستخدم لموقع آخر'**
  String get siteCodeDuplicate;

  /// No description provided for @siteCodeLocked.
  ///
  /// In ar, this message translates to:
  /// **'لا يمكن تغيير رمز الموقع بعد تسجيل شهادات عليه'**
  String get siteCodeLocked;

  /// No description provided for @siteActions.
  ///
  /// In ar, this message translates to:
  /// **'خيارات الموقع'**
  String get siteActions;

  /// No description provided for @siteEdit.
  ///
  /// In ar, this message translates to:
  /// **'تعديل'**
  String get siteEdit;

  /// No description provided for @siteArchive.
  ///
  /// In ar, this message translates to:
  /// **'أرشفة'**
  String get siteArchive;

  /// No description provided for @siteRestore.
  ///
  /// In ar, this message translates to:
  /// **'استعادة'**
  String get siteRestore;

  /// No description provided for @siteArchiveConfirmTitle.
  ///
  /// In ar, this message translates to:
  /// **'أرشفة الموقع؟'**
  String get siteArchiveConfirmTitle;

  /// No description provided for @siteArchiveConfirmBody.
  ///
  /// In ar, this message translates to:
  /// **'سينتقل الموقع «{name}» إلى قائمة المواقع المؤرشفة. يمكنك استعادته لاحقًا.'**
  String siteArchiveConfirmBody(String name);

  /// No description provided for @usersSearchHint.
  ///
  /// In ar, this message translates to:
  /// **'ابحث بالاسم أو البريد الإلكتروني'**
  String get usersSearchHint;

  /// No description provided for @usersEmpty.
  ///
  /// In ar, this message translates to:
  /// **'لا يوجد مستخدمون بعد. ادعُ مستخدمًا جديدًا'**
  String get usersEmpty;

  /// No description provided for @usersEmptySearch.
  ///
  /// In ar, this message translates to:
  /// **'لا يوجد مستخدمون مطابقون للبحث'**
  String get usersEmptySearch;

  /// No description provided for @userInvite.
  ///
  /// In ar, this message translates to:
  /// **'دعوة مستخدم'**
  String get userInvite;

  /// No description provided for @userInviteTitle.
  ///
  /// In ar, this message translates to:
  /// **'دعوة مستخدم جديد'**
  String get userInviteTitle;

  /// No description provided for @userEditTitle.
  ///
  /// In ar, this message translates to:
  /// **'تعديل المستخدم'**
  String get userEditTitle;

  /// No description provided for @userRoleLabel.
  ///
  /// In ar, this message translates to:
  /// **'الدور'**
  String get userRoleLabel;

  /// No description provided for @userRoleAdmin.
  ///
  /// In ar, this message translates to:
  /// **'مسؤول'**
  String get userRoleAdmin;

  /// No description provided for @userRoleSiteUser.
  ///
  /// In ar, this message translates to:
  /// **'مستخدم موقع'**
  String get userRoleSiteUser;

  /// No description provided for @userSiteCount.
  ///
  /// In ar, this message translates to:
  /// **'{count, plural, zero{لا مواقع} one{موقع واحد} two{موقعان} few{{count} مواقع} many{{count} موقعًا} other{{count} موقع}}'**
  String userSiteCount(int count);

  /// No description provided for @userActive.
  ///
  /// In ar, this message translates to:
  /// **'نشط'**
  String get userActive;

  /// No description provided for @userInactive.
  ///
  /// In ar, this message translates to:
  /// **'غير نشط'**
  String get userInactive;

  /// No description provided for @userInvitePending.
  ///
  /// In ar, this message translates to:
  /// **'دعوة معلّقة'**
  String get userInvitePending;

  /// No description provided for @userFullNameLabel.
  ///
  /// In ar, this message translates to:
  /// **'الاسم الكامل'**
  String get userFullNameLabel;

  /// No description provided for @userSitesLabel.
  ///
  /// In ar, this message translates to:
  /// **'المواقع'**
  String get userSitesLabel;

  /// No description provided for @userNoSites.
  ///
  /// In ar, this message translates to:
  /// **'لا مواقع مسندة'**
  String get userNoSites;

  /// No description provided for @userActiveLabel.
  ///
  /// In ar, this message translates to:
  /// **'الحساب مفعّل'**
  String get userActiveLabel;

  /// No description provided for @userSelfEditHint.
  ///
  /// In ar, this message translates to:
  /// **'لا يمكنك تغيير دورك أو تعطيل حسابك من هنا'**
  String get userSelfEditHint;

  /// No description provided for @userExists.
  ///
  /// In ar, this message translates to:
  /// **'هذا البريد الإلكتروني مسجّل من قبل'**
  String get userExists;

  /// No description provided for @inviteInvalidSites.
  ///
  /// In ar, this message translates to:
  /// **'بعض المواقع المختارة غير صالحة. أعد المحاولة'**
  String get inviteInvalidSites;

  /// No description provided for @inviteNotConfigured.
  ///
  /// In ar, this message translates to:
  /// **'خدمة الدعوات غير مهيأة. تواصل مع مسؤول النظام'**
  String get inviteNotConfigured;

  /// No description provided for @lastAdminError.
  ///
  /// In ar, this message translates to:
  /// **'لا يمكن تعطيل آخر مسؤول أو تغيير دوره'**
  String get lastAdminError;

  /// No description provided for @certificateDate.
  ///
  /// In ar, this message translates to:
  /// **'تاريخ الشهادة'**
  String get certificateDate;

  /// No description provided for @certificateAmount.
  ///
  /// In ar, this message translates to:
  /// **'المبلغ'**
  String get certificateAmount;

  /// No description provided for @certificateNotes.
  ///
  /// In ar, this message translates to:
  /// **'ملاحظات'**
  String get certificateNotes;

  /// No description provided for @certificateStatus.
  ///
  /// In ar, this message translates to:
  /// **'الحالة'**
  String get certificateStatus;

  /// No description provided for @certificateReturnedNote.
  ///
  /// In ar, this message translates to:
  /// **'ملاحظة الإرجاع'**
  String get certificateReturnedNote;

  /// No description provided for @certificateSaveDraft.
  ///
  /// In ar, this message translates to:
  /// **'حفظ مسودة'**
  String get certificateSaveDraft;

  /// No description provided for @certificateSubmit.
  ///
  /// In ar, this message translates to:
  /// **'إرسال'**
  String get certificateSubmit;

  /// No description provided for @certificateSignedCopy.
  ///
  /// In ar, this message translates to:
  /// **'رفع النسخة الموقّعة'**
  String get certificateSignedCopy;

  /// No description provided for @attachmentUpload.
  ///
  /// In ar, this message translates to:
  /// **'المرفقات'**
  String get attachmentUpload;

  /// No description provided for @attachmentPickImage.
  ///
  /// In ar, this message translates to:
  /// **'صورة'**
  String get attachmentPickImage;

  /// No description provided for @attachmentPickFile.
  ///
  /// In ar, this message translates to:
  /// **'ملف'**
  String get attachmentPickFile;

  /// No description provided for @attachmentTooLarge.
  ///
  /// In ar, this message translates to:
  /// **'حجم الملف يتجاوز 2 ميجا'**
  String get attachmentTooLarge;

  /// No description provided for @attachmentDuplicate.
  ///
  /// In ar, this message translates to:
  /// **'هذا الملف مرفوع من قبل'**
  String get attachmentDuplicate;

  /// No description provided for @siteTabDashboard.
  ///
  /// In ar, this message translates to:
  /// **'الرئيسية'**
  String get siteTabDashboard;

  /// No description provided for @siteTabEntry.
  ///
  /// In ar, this message translates to:
  /// **'إدخال'**
  String get siteTabEntry;

  /// No description provided for @siteTabRecords.
  ///
  /// In ar, this message translates to:
  /// **'السجلات'**
  String get siteTabRecords;

  /// No description provided for @siteTabAccount.
  ///
  /// In ar, this message translates to:
  /// **'حسابي'**
  String get siteTabAccount;

  /// No description provided for @certificatePeriod.
  ///
  /// In ar, this message translates to:
  /// **'فترة الشهادة'**
  String get certificatePeriod;

  /// No description provided for @noCertificates.
  ///
  /// In ar, this message translates to:
  /// **'لا توجد شهادات بعد'**
  String get noCertificates;

  /// No description provided for @certificateRecords.
  ///
  /// In ar, this message translates to:
  /// **'سجل الشهادات'**
  String get certificateRecords;

  /// No description provided for @certificateNew.
  ///
  /// In ar, this message translates to:
  /// **'شهادة جديدة'**
  String get certificateNew;

  /// No description provided for @statusDraft.
  ///
  /// In ar, this message translates to:
  /// **'مسودة'**
  String get statusDraft;

  /// No description provided for @statusInReview.
  ///
  /// In ar, this message translates to:
  /// **'قيد المراجعة'**
  String get statusInReview;

  /// No description provided for @statusReturned.
  ///
  /// In ar, this message translates to:
  /// **'مُعادة للتعديل'**
  String get statusReturned;

  /// No description provided for @statusAwaitingSignature.
  ///
  /// In ar, this message translates to:
  /// **'بانتظار التوقيع'**
  String get statusAwaitingSignature;

  /// No description provided for @statusApproved.
  ///
  /// In ar, this message translates to:
  /// **'معتمدة'**
  String get statusApproved;

  /// No description provided for @periodLabel.
  ///
  /// In ar, this message translates to:
  /// **'{year}-{month} (النصف {half})'**
  String periodLabel(int year, String month, int half);

  /// No description provided for @periodHalfFirstLabel.
  ///
  /// In ar, this message translates to:
  /// **'١ : ١٥ {month} {year}'**
  String periodHalfFirstLabel(String month, String year);

  /// No description provided for @periodHalfSecondLabel.
  ///
  /// In ar, this message translates to:
  /// **'١٦ : آخر الشهر {month} {year}'**
  String periodHalfSecondLabel(String month, String year);

  /// No description provided for @certificatePeriodPicker.
  ///
  /// In ar, this message translates to:
  /// **'فترة الشهادة'**
  String get certificatePeriodPicker;

  /// No description provided for @monthName1.
  ///
  /// In ar, this message translates to:
  /// **'يناير'**
  String get monthName1;

  /// No description provided for @monthName2.
  ///
  /// In ar, this message translates to:
  /// **'فبراير'**
  String get monthName2;

  /// No description provided for @monthName3.
  ///
  /// In ar, this message translates to:
  /// **'مارس'**
  String get monthName3;

  /// No description provided for @monthName4.
  ///
  /// In ar, this message translates to:
  /// **'أبريل'**
  String get monthName4;

  /// No description provided for @monthName5.
  ///
  /// In ar, this message translates to:
  /// **'مايو'**
  String get monthName5;

  /// No description provided for @monthName6.
  ///
  /// In ar, this message translates to:
  /// **'يونيو'**
  String get monthName6;

  /// No description provided for @monthName7.
  ///
  /// In ar, this message translates to:
  /// **'يوليو'**
  String get monthName7;

  /// No description provided for @monthName8.
  ///
  /// In ar, this message translates to:
  /// **'أغسطس'**
  String get monthName8;

  /// No description provided for @monthName9.
  ///
  /// In ar, this message translates to:
  /// **'سبتمبر'**
  String get monthName9;

  /// No description provided for @monthName10.
  ///
  /// In ar, this message translates to:
  /// **'أكتوبر'**
  String get monthName10;

  /// No description provided for @monthName11.
  ///
  /// In ar, this message translates to:
  /// **'نوفمبر'**
  String get monthName11;

  /// No description provided for @monthName12.
  ///
  /// In ar, this message translates to:
  /// **'ديسمبر'**
  String get monthName12;

  /// No description provided for @attachmentPickCamera.
  ///
  /// In ar, this message translates to:
  /// **'الكاميرا'**
  String get attachmentPickCamera;

  /// No description provided for @attachmentPickGallery.
  ///
  /// In ar, this message translates to:
  /// **'المعرض'**
  String get attachmentPickGallery;

  /// No description provided for @attachmentKindInitial.
  ///
  /// In ar, this message translates to:
  /// **'مرفق أولي'**
  String get attachmentKindInitial;

  /// No description provided for @attachmentKindSigned.
  ///
  /// In ar, this message translates to:
  /// **'نسخة موقّعة'**
  String get attachmentKindSigned;

  /// No description provided for @attachmentTypeNotAllowed.
  ///
  /// In ar, this message translates to:
  /// **'نوع الملف غير مسموح. المسموح: PDF أو JPG أو PNG'**
  String get attachmentTypeNotAllowed;

  /// No description provided for @attachmentUploading.
  ///
  /// In ar, this message translates to:
  /// **'جارٍ رفع الملف...'**
  String get attachmentUploading;

  /// No description provided for @attachmentRemove.
  ///
  /// In ar, this message translates to:
  /// **'حذف المرفق'**
  String get attachmentRemove;

  /// No description provided for @attachmentRemoveConfirmTitle.
  ///
  /// In ar, this message translates to:
  /// **'حذف المرفق؟'**
  String get attachmentRemoveConfirmTitle;

  /// No description provided for @attachmentRemoveConfirmBody.
  ///
  /// In ar, this message translates to:
  /// **'سيتم حذف «{name}» من هذه الشهادة.'**
  String attachmentRemoveConfirmBody(String name);

  /// No description provided for @certificateDelete.
  ///
  /// In ar, this message translates to:
  /// **'حذف الشهادة'**
  String get certificateDelete;

  /// No description provided for @certificateDeleteConfirmTitle.
  ///
  /// In ar, this message translates to:
  /// **'حذف الشهادة؟'**
  String get certificateDeleteConfirmTitle;

  /// No description provided for @certificateDeleteConfirmBody.
  ///
  /// In ar, this message translates to:
  /// **'سيتم حذف هذه المسودة ومرفقاتها.'**
  String get certificateDeleteConfirmBody;

  /// No description provided for @certificateDraftSaved.
  ///
  /// In ar, this message translates to:
  /// **'تم حفظ المسودة'**
  String get certificateDraftSaved;

  /// No description provided for @certificateAmountInvalid.
  ///
  /// In ar, this message translates to:
  /// **'أدخل مبلغًا صحيحًا بحد أقصى منزلتين عشريتين'**
  String get certificateAmountInvalid;

  /// No description provided for @deleteButton.
  ///
  /// In ar, this message translates to:
  /// **'حذف'**
  String get deleteButton;

  /// No description provided for @actionApproveForSigning.
  ///
  /// In ar, this message translates to:
  /// **'موافقة مبدئية'**
  String get actionApproveForSigning;

  /// No description provided for @actionReturn.
  ///
  /// In ar, this message translates to:
  /// **'إرجاع بملاحظة'**
  String get actionReturn;

  /// No description provided for @actionReopen.
  ///
  /// In ar, this message translates to:
  /// **'إعادة فتح'**
  String get actionReopen;

  /// No description provided for @returnDialogTitle.
  ///
  /// In ar, this message translates to:
  /// **'إرجاع الشهادة بملاحظة'**
  String get returnDialogTitle;

  /// No description provided for @returnNoteLabel.
  ///
  /// In ar, this message translates to:
  /// **'ملاحظة الإرجاع'**
  String get returnNoteLabel;

  /// No description provided for @reopenDialogTitle.
  ///
  /// In ar, this message translates to:
  /// **'إعادة فتح الشهادة'**
  String get reopenDialogTitle;

  /// No description provided for @reopenReasonLabel.
  ///
  /// In ar, this message translates to:
  /// **'سبب إعادة الفتح'**
  String get reopenReasonLabel;

  /// No description provided for @attachmentsTitle.
  ///
  /// In ar, this message translates to:
  /// **'المرفقات'**
  String get attachmentsTitle;

  /// No description provided for @attachmentOpen.
  ///
  /// In ar, this message translates to:
  /// **'فتح الملف'**
  String get attachmentOpen;

  /// No description provided for @attachmentPreviewFailed.
  ///
  /// In ar, this message translates to:
  /// **'تعذر عرض الصورة'**
  String get attachmentPreviewFailed;

  /// No description provided for @attachmentOpenFailed.
  ///
  /// In ar, this message translates to:
  /// **'تعذر فتح الملف على هذا الجهاز'**
  String get attachmentOpenFailed;

  /// No description provided for @certificateApproved.
  ///
  /// In ar, this message translates to:
  /// **'تمت الموافقة المبدئية على الشهادة'**
  String get certificateApproved;

  /// No description provided for @certificateReturned.
  ///
  /// In ar, this message translates to:
  /// **'تم إرجاع الشهادة إلى الموقع'**
  String get certificateReturned;

  /// No description provided for @certificateReopened.
  ///
  /// In ar, this message translates to:
  /// **'تمت إعادة فتح الشهادة'**
  String get certificateReopened;

  /// No description provided for @adminRecordsTitle.
  ///
  /// In ar, this message translates to:
  /// **'سجلات الشهادات'**
  String get adminRecordsTitle;

  /// No description provided for @recordsSearchHint.
  ///
  /// In ar, this message translates to:
  /// **'ابحث برمز الموقع أو اسمه'**
  String get recordsSearchHint;

  /// No description provided for @recordsEmpty.
  ///
  /// In ar, this message translates to:
  /// **'لا توجد شهادات مسجّلة'**
  String get recordsEmpty;

  /// No description provided for @recordsEmptySearch.
  ///
  /// In ar, this message translates to:
  /// **'لا توجد نتائج مطابقة للتصفية'**
  String get recordsEmptySearch;

  /// No description provided for @filterSite.
  ///
  /// In ar, this message translates to:
  /// **'الموقع'**
  String get filterSite;

  /// No description provided for @filterPeriod.
  ///
  /// In ar, this message translates to:
  /// **'الفترة'**
  String get filterPeriod;

  /// No description provided for @filterStatus.
  ///
  /// In ar, this message translates to:
  /// **'الحالة'**
  String get filterStatus;

  /// No description provided for @filterAll.
  ///
  /// In ar, this message translates to:
  /// **'الكل'**
  String get filterAll;

  /// No description provided for @filtersClear.
  ///
  /// In ar, this message translates to:
  /// **'مسح عوامل التصفية'**
  String get filtersClear;

  /// No description provided for @auditTitle.
  ///
  /// In ar, this message translates to:
  /// **'سجل التغييرات'**
  String get auditTitle;

  /// No description provided for @auditEmpty.
  ///
  /// In ar, this message translates to:
  /// **'لا توجد تغييرات مسجّلة'**
  String get auditEmpty;

  /// No description provided for @auditActorUnknown.
  ///
  /// In ar, this message translates to:
  /// **'مستخدم غير معروف'**
  String get auditActorUnknown;

  /// No description provided for @auditChangedFields.
  ///
  /// In ar, this message translates to:
  /// **'الحقول المتغيرة'**
  String get auditChangedFields;

  /// No description provided for @auditReason.
  ///
  /// In ar, this message translates to:
  /// **'السبب'**
  String get auditReason;

  /// No description provided for @auditBefore.
  ///
  /// In ar, this message translates to:
  /// **'قبل'**
  String get auditBefore;

  /// No description provided for @auditAfter.
  ///
  /// In ar, this message translates to:
  /// **'بعد'**
  String get auditAfter;

  /// No description provided for @auditValueEmpty.
  ///
  /// In ar, this message translates to:
  /// **'—'**
  String get auditValueEmpty;

  /// No description provided for @auditEntityCertificate.
  ///
  /// In ar, this message translates to:
  /// **'شهادة'**
  String get auditEntityCertificate;

  /// No description provided for @auditEntityAttachment.
  ///
  /// In ar, this message translates to:
  /// **'مرفق'**
  String get auditEntityAttachment;

  /// No description provided for @auditEntitySite.
  ///
  /// In ar, this message translates to:
  /// **'موقع'**
  String get auditEntitySite;

  /// No description provided for @auditEntityProfile.
  ///
  /// In ar, this message translates to:
  /// **'مستخدم'**
  String get auditEntityProfile;

  /// No description provided for @auditActionSubmitCertificate.
  ///
  /// In ar, this message translates to:
  /// **'تقديم شهادة'**
  String get auditActionSubmitCertificate;

  /// No description provided for @auditActionReturnCertificate.
  ///
  /// In ar, this message translates to:
  /// **'إعادة شهادة للتعديل'**
  String get auditActionReturnCertificate;

  /// No description provided for @auditActionApproveForSigning.
  ///
  /// In ar, this message translates to:
  /// **'اعتماد للتوقيع'**
  String get auditActionApproveForSigning;

  /// No description provided for @auditActionReopenCertificate.
  ///
  /// In ar, this message translates to:
  /// **'إعادة فتح شهادة'**
  String get auditActionReopenCertificate;

  /// No description provided for @auditActionDeleteCertificate.
  ///
  /// In ar, this message translates to:
  /// **'حذف شهادة'**
  String get auditActionDeleteCertificate;

  /// No description provided for @auditActionFinalizeWithSignedCopy.
  ///
  /// In ar, this message translates to:
  /// **'إرفاق النسخة الموقّعة'**
  String get auditActionFinalizeWithSignedCopy;

  /// No description provided for @auditActionRemoveAttachment.
  ///
  /// In ar, this message translates to:
  /// **'حذف مرفق'**
  String get auditActionRemoveAttachment;

  /// No description provided for @auditActionRecordInitialFileDeleted.
  ///
  /// In ar, this message translates to:
  /// **'تسجيل حذف الملف الأولي'**
  String get auditActionRecordInitialFileDeleted;

  /// No description provided for @auditActionSiteCreated.
  ///
  /// In ar, this message translates to:
  /// **'إنشاء موقع'**
  String get auditActionSiteCreated;

  /// No description provided for @auditActionSiteUpdated.
  ///
  /// In ar, this message translates to:
  /// **'تعديل موقع'**
  String get auditActionSiteUpdated;

  /// No description provided for @auditActionProfileUpdated.
  ///
  /// In ar, this message translates to:
  /// **'تعديل ملف مستخدم'**
  String get auditActionProfileUpdated;

  /// No description provided for @auditActionAuditUserCreated.
  ///
  /// In ar, this message translates to:
  /// **'إنشاء مستخدم'**
  String get auditActionAuditUserCreated;

  /// No description provided for @auditActionUserSiteAdded.
  ///
  /// In ar, this message translates to:
  /// **'إضافة مستخدم إلى موقع'**
  String get auditActionUserSiteAdded;

  /// No description provided for @auditActionUserSiteRemoved.
  ///
  /// In ar, this message translates to:
  /// **'إزالة مستخدم من موقع'**
  String get auditActionUserSiteRemoved;

  /// No description provided for @auditFieldId.
  ///
  /// In ar, this message translates to:
  /// **'المعرّف'**
  String get auditFieldId;

  /// No description provided for @auditFieldStatus.
  ///
  /// In ar, this message translates to:
  /// **'الحالة'**
  String get auditFieldStatus;

  /// No description provided for @auditFieldReturnNote.
  ///
  /// In ar, this message translates to:
  /// **'ملاحظة الإعادة'**
  String get auditFieldReturnNote;

  /// No description provided for @auditFieldDeletedAt.
  ///
  /// In ar, this message translates to:
  /// **'تاريخ الحذف'**
  String get auditFieldDeletedAt;

  /// No description provided for @auditFieldDeleteReason.
  ///
  /// In ar, this message translates to:
  /// **'سبب الحذف'**
  String get auditFieldDeleteReason;

  /// No description provided for @auditFieldSiteId.
  ///
  /// In ar, this message translates to:
  /// **'الموقع'**
  String get auditFieldSiteId;

  /// No description provided for @auditFieldSiteIds.
  ///
  /// In ar, this message translates to:
  /// **'المواقع'**
  String get auditFieldSiteIds;

  /// No description provided for @auditFieldCertificateId.
  ///
  /// In ar, this message translates to:
  /// **'الشهادة'**
  String get auditFieldCertificateId;

  /// No description provided for @auditFieldStoragePath.
  ///
  /// In ar, this message translates to:
  /// **'مسار الملف'**
  String get auditFieldStoragePath;

  /// No description provided for @auditFieldSha256.
  ///
  /// In ar, this message translates to:
  /// **'بصمة الملف'**
  String get auditFieldSha256;

  /// No description provided for @auditFieldRole.
  ///
  /// In ar, this message translates to:
  /// **'الدور'**
  String get auditFieldRole;

  /// No description provided for @auditFieldFullName.
  ///
  /// In ar, this message translates to:
  /// **'الاسم الكامل'**
  String get auditFieldFullName;

  /// No description provided for @auditFieldIsActive.
  ///
  /// In ar, this message translates to:
  /// **'نشط'**
  String get auditFieldIsActive;

  /// No description provided for @auditFieldCode.
  ///
  /// In ar, this message translates to:
  /// **'الكود'**
  String get auditFieldCode;

  /// No description provided for @auditFieldName.
  ///
  /// In ar, this message translates to:
  /// **'الاسم'**
  String get auditFieldName;

  /// No description provided for @auditFieldArchivedAt.
  ///
  /// In ar, this message translates to:
  /// **'تاريخ الأرشفة'**
  String get auditFieldArchivedAt;

  /// No description provided for @auditFieldCreatedAt.
  ///
  /// In ar, this message translates to:
  /// **'تاريخ الإنشاء'**
  String get auditFieldCreatedAt;

  /// No description provided for @auditFieldUpdatedAt.
  ///
  /// In ar, this message translates to:
  /// **'تاريخ التعديل'**
  String get auditFieldUpdatedAt;

  /// No description provided for @auditFieldAmount.
  ///
  /// In ar, this message translates to:
  /// **'المبلغ'**
  String get auditFieldAmount;

  /// No description provided for @auditFieldCertificateDate.
  ///
  /// In ar, this message translates to:
  /// **'تاريخ الشهادة'**
  String get auditFieldCertificateDate;

  /// No description provided for @auditFieldNotes.
  ///
  /// In ar, this message translates to:
  /// **'ملاحظات'**
  String get auditFieldNotes;

  /// No description provided for @auditFieldSubmittedAt.
  ///
  /// In ar, this message translates to:
  /// **'تاريخ التقديم'**
  String get auditFieldSubmittedAt;

  /// No description provided for @auditFieldLockedAt.
  ///
  /// In ar, this message translates to:
  /// **'تاريخ القفل'**
  String get auditFieldLockedAt;

  /// No description provided for @auditFieldKind.
  ///
  /// In ar, this message translates to:
  /// **'النوع'**
  String get auditFieldKind;

  /// No description provided for @cumulativeTitle.
  ///
  /// In ar, this message translates to:
  /// **'الجودة المالية التراكمية'**
  String get cumulativeTitle;

  /// No description provided for @navCumulative.
  ///
  /// In ar, this message translates to:
  /// **'الجودة التراكمية'**
  String get navCumulative;

  /// No description provided for @totalTests.
  ///
  /// In ar, this message translates to:
  /// **'إجمالي الاختبارات'**
  String get totalTests;

  /// No description provided for @totalCollected.
  ///
  /// In ar, this message translates to:
  /// **'إجمالي المحصل'**
  String get totalCollected;

  /// No description provided for @totalRemaining.
  ///
  /// In ar, this message translates to:
  /// **'المتبقي'**
  String get totalRemaining;

  /// No description provided for @totalTestsInclusive.
  ///
  /// In ar, this message translates to:
  /// **'إجمالي الاختبارات شاملًا قيد المراجعة'**
  String get totalTestsInclusive;

  /// No description provided for @totalRemainingInclusive.
  ///
  /// In ar, this message translates to:
  /// **'المتبقي شاملًا قيد المراجعة'**
  String get totalRemainingInclusive;

  /// No description provided for @exportCsv.
  ///
  /// In ar, this message translates to:
  /// **'تصدير CSV'**
  String get exportCsv;

  /// No description provided for @exportSaved.
  ///
  /// In ar, this message translates to:
  /// **'تم حفظ الملف'**
  String get exportSaved;

  /// No description provided for @exportCancelled.
  ///
  /// In ar, this message translates to:
  /// **'أُلغي الحفظ'**
  String get exportCancelled;

  /// No description provided for @pendingTests.
  ///
  /// In ar, this message translates to:
  /// **'قيد المراجعة'**
  String get pendingTests;

  /// No description provided for @overpaidMarker.
  ///
  /// In ar, this message translates to:
  /// **'محصل بالزيادة'**
  String get overpaidMarker;

  /// No description provided for @openingSettled.
  ///
  /// In ar, this message translates to:
  /// **'مسدد سابق'**
  String get openingSettled;

  /// No description provided for @openingUnsettled.
  ///
  /// In ar, this message translates to:
  /// **'متبقي من الموازنة السابقة'**
  String get openingUnsettled;

  /// No description provided for @siteCount.
  ///
  /// In ar, this message translates to:
  /// **'عدد المواقع'**
  String get siteCount;

  /// No description provided for @siteFinanceTitle.
  ///
  /// In ar, this message translates to:
  /// **'البيانات المالية للموقع'**
  String get siteFinanceTitle;

  /// No description provided for @openingBalanceTitle.
  ///
  /// In ar, this message translates to:
  /// **'الرصيد الافتتاحي'**
  String get openingBalanceTitle;

  /// No description provided for @cutoffDateLabel.
  ///
  /// In ar, this message translates to:
  /// **'تاريخ القطع'**
  String get cutoffDateLabel;

  /// No description provided for @worksToCutoffLabel.
  ///
  /// In ar, this message translates to:
  /// **'أعمال حتى تاريخ القطع'**
  String get worksToCutoffLabel;

  /// No description provided for @settledFirstLabel.
  ///
  /// In ar, this message translates to:
  /// **'مسدد — الموازنة الأولى'**
  String get settledFirstLabel;

  /// No description provided for @settledSecondLabel.
  ///
  /// In ar, this message translates to:
  /// **'مسدد — الموازنة الثانية'**
  String get settledSecondLabel;

  /// No description provided for @sourceNoteLabel.
  ///
  /// In ar, this message translates to:
  /// **'مصدر البيانات'**
  String get sourceNoteLabel;

  /// No description provided for @collectionsTitle.
  ///
  /// In ar, this message translates to:
  /// **'التحصيلات'**
  String get collectionsTitle;

  /// No description provided for @collectionBucketLabel.
  ///
  /// In ar, this message translates to:
  /// **'بند التحصيل'**
  String get collectionBucketLabel;

  /// No description provided for @collectionAmountLabel.
  ///
  /// In ar, this message translates to:
  /// **'مبلغ التحصيل'**
  String get collectionAmountLabel;

  /// No description provided for @collectionDateLabel.
  ///
  /// In ar, this message translates to:
  /// **'تاريخ التحصيل'**
  String get collectionDateLabel;

  /// No description provided for @collectionReferenceLabel.
  ///
  /// In ar, this message translates to:
  /// **'رقم السند'**
  String get collectionReferenceLabel;

  /// No description provided for @collectionAddButton.
  ///
  /// In ar, this message translates to:
  /// **'إضافة تحصيل'**
  String get collectionAddButton;

  /// No description provided for @collectionsEmpty.
  ///
  /// In ar, this message translates to:
  /// **'لا توجد تحصيلات مسجلة'**
  String get collectionsEmpty;

  /// No description provided for @collectionDeleteReason.
  ///
  /// In ar, this message translates to:
  /// **'سبب الحذف'**
  String get collectionDeleteReason;

  /// No description provided for @collectionAmountInvalid.
  ///
  /// In ar, this message translates to:
  /// **'أدخل مبلغًا صحيحًا بحد أقصى منزلتين عشريتين، ويجوز أن يكون سالبًا'**
  String get collectionAmountInvalid;

  /// No description provided for @entryTabTests.
  ///
  /// In ar, this message translates to:
  /// **'الاختبارات'**
  String get entryTabTests;

  /// No description provided for @entryTabCollections.
  ///
  /// In ar, this message translates to:
  /// **'التحصيلات'**
  String get entryTabCollections;

  /// No description provided for @declaredTestsTotalLabel.
  ///
  /// In ar, this message translates to:
  /// **'إجمالي الاختبارات حتى تاريخه'**
  String get declaredTestsTotalLabel;

  /// No description provided for @declaredCollectedTotalLabel.
  ///
  /// In ar, this message translates to:
  /// **'إجمالي ما تم تحصيله'**
  String get declaredCollectedTotalLabel;

  /// No description provided for @computedBySystemLabel.
  ///
  /// In ar, this message translates to:
  /// **'حسب النظام'**
  String get computedBySystemLabel;

  /// No description provided for @declaredVarianceHint.
  ///
  /// In ar, this message translates to:
  /// **'الرقم المكتوب يختلف عن حسب النظام بمقدار {difference}'**
  String declaredVarianceHint(String difference);

  /// No description provided for @declaredFigureUnreadableHint.
  ///
  /// In ar, this message translates to:
  /// **'تعذّرت قراءة هذا الرقم، فلن يُحفظ. اكتبه بالأرقام فقط'**
  String get declaredFigureUnreadableHint;

  /// No description provided for @declaredVarianceTitle.
  ///
  /// In ar, this message translates to:
  /// **'الإجمالي المكتوب مقابل حسب النظام'**
  String get declaredVarianceTitle;

  /// No description provided for @declaredVarianceMatches.
  ///
  /// In ar, this message translates to:
  /// **'مطابق لحسب النظام'**
  String get declaredVarianceMatches;

  /// No description provided for @declaredVarianceDiffers.
  ///
  /// In ar, this message translates to:
  /// **'الفرق {difference}'**
  String declaredVarianceDiffers(String difference);

  /// No description provided for @declaredVarianceMissing.
  ///
  /// In ar, this message translates to:
  /// **'لم يكتب الموقع إجماليًا على الشهادة'**
  String get declaredVarianceMissing;

  /// No description provided for @declaredVarianceUnreadable.
  ///
  /// In ar, this message translates to:
  /// **'تعذّرت مقارنة الرقمين'**
  String get declaredVarianceUnreadable;

  /// No description provided for @letterDateLabel.
  ///
  /// In ar, this message translates to:
  /// **'تاريخ آخر جواب'**
  String get letterDateLabel;

  /// No description provided for @letterAmountLabel.
  ///
  /// In ar, this message translates to:
  /// **'المبلغ المدفوع في الجواب'**
  String get letterAmountLabel;

  /// No description provided for @letterAttachmentLabel.
  ///
  /// In ar, this message translates to:
  /// **'مرفق الجواب'**
  String get letterAttachmentLabel;

  /// No description provided for @attachmentRequired.
  ///
  /// In ar, this message translates to:
  /// **'المرفق مطلوب'**
  String get attachmentRequired;

  /// No description provided for @collectionRecorded.
  ///
  /// In ar, this message translates to:
  /// **'تم تسجيل التحصيل'**
  String get collectionRecorded;

  /// No description provided for @errorAmountZero.
  ///
  /// In ar, this message translates to:
  /// **'المبلغ لا يمكن أن يكون صفرًا'**
  String get errorAmountZero;

  /// No description provided for @errorSettledExceedsWorks.
  ///
  /// In ar, this message translates to:
  /// **'مجموع المسدد من الموازنتين لا يصح أن يزيد على إجمالي الأعمال حتى تاريخ الفصل'**
  String get errorSettledExceedsWorks;

  /// No description provided for @collectionRate.
  ///
  /// In ar, this message translates to:
  /// **'نسبة التحصيل'**
  String get collectionRate;

  /// No description provided for @collectionRatePercent.
  ///
  /// In ar, this message translates to:
  /// **'{percent}٪'**
  String collectionRatePercent(int percent);

  /// No description provided for @collectionRateNone.
  ///
  /// In ar, this message translates to:
  /// **'لا توجد نسبة تحصيل'**
  String get collectionRateNone;

  /// No description provided for @topRemainingTitle.
  ///
  /// In ar, this message translates to:
  /// **'أعلى المواقع في المتبقي'**
  String get topRemainingTitle;

  /// No description provided for @chartSiteSemantics.
  ///
  /// In ar, this message translates to:
  /// **'{site}: إجمالي الاختبارات {tests}، إجمالي المحصل {collected}، المتبقي {remaining}'**
  String chartSiteSemantics(String site, String tests, String collected, String remaining);

  /// No description provided for @dashboardTitle.
  ///
  /// In ar, this message translates to:
  /// **'لوحة الجودة المالية'**
  String get dashboardTitle;

  /// No description provided for @dashboardPeriodSectionTitle.
  ///
  /// In ar, this message translates to:
  /// **'متابعة الفترة'**
  String get dashboardPeriodSectionTitle;

  /// No description provided for @dashboardStatusPanelTitle.
  ///
  /// In ar, this message translates to:
  /// **'الشهادات حسب الحالة'**
  String get dashboardStatusPanelTitle;

  /// No description provided for @dashboardPeriodTotalsTitle.
  ///
  /// In ar, this message translates to:
  /// **'مبالغ شهادات الفترة لكل موقع'**
  String get dashboardPeriodTotalsTitle;

  /// No description provided for @dashboardCertificateCount.
  ///
  /// In ar, this message translates to:
  /// **'عدد الشهادات'**
  String get dashboardCertificateCount;

  /// No description provided for @dashboardTotalAmount.
  ///
  /// In ar, this message translates to:
  /// **'مجموع المبالغ'**
  String get dashboardTotalAmount;

  /// No description provided for @dashboardNeedsAttentionTitle.
  ///
  /// In ar, this message translates to:
  /// **'تحتاج انتباه'**
  String get dashboardNeedsAttentionTitle;

  /// No description provided for @dashboardNeedsAttentionEmpty.
  ///
  /// In ar, this message translates to:
  /// **'لا شيء يحتاج انتباهًا في هذه الفترة'**
  String get dashboardNeedsAttentionEmpty;

  /// No description provided for @dashboardLateNotSubmitted.
  ///
  /// In ar, this message translates to:
  /// **'لم تُرفع حتى موعد {date}'**
  String dashboardLateNotSubmitted(String date);

  /// No description provided for @siteLateNotSubmitted.
  ///
  /// In ar, this message translates to:
  /// **'شهادة فترة {period} لم تُرفع وكان موعدها {date}'**
  String siteLateNotSubmitted(String period, String date);

  /// No description provided for @siteLateSubmitted.
  ///
  /// In ar, this message translates to:
  /// **'رُفعت شهادة فترة {period} بعد موعدها {date}'**
  String siteLateSubmitted(String period, String date);

  /// No description provided for @dashboardLateSubmitted.
  ///
  /// In ar, this message translates to:
  /// **'رُفعت متأخرة في {date}'**
  String dashboardLateSubmitted(String date);
}

class _AppLocalizationsDelegate extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) => <String>['ar'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'ar':
      return AppLocalizationsAr();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
