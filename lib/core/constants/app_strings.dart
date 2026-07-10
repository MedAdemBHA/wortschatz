import 'package:flutter/material.dart';

enum AppLanguage { derja, english, deutsch, arabic }

abstract class AppStrings {
  // ===== Factory =====
  factory AppStrings.of(AppLanguage lang) {
    switch (lang) {
      case AppLanguage.derja:
        return const _DerjaStrings();
      case AppLanguage.english:
        return const _EnglishStrings();
      case AppLanguage.deutsch:
        return const _DeutschStrings();
      case AppLanguage.arabic:
        return const _ArabicStrings();
    }
  }

  // ===== Navigation =====
  String get home;
  String get papers;
  String get practice;
  String get stats;
  String get settings;

  // ===== Onboarding =====
  String get onboardingSubtitle;
  String get haveAccount;
  String get continueReview;
  String get onboardingLearnTitle;
  String get onboardingLearnSubtitle;
  String get startWithDemo;
  String get startEmpty;

  // ===== Actions =====
  String get save;
  String get cancel;
  String get delete;
  String get edit;
  String get add;
  String get addCard;
  String get confirm;
  String get start;
  String get startReview;
  String get letsStart;
  String get continueAction;
  String get finish;
  String get retry;
  String get skip;
  String get next;
  String get previous;
  String get ok;
  String get yes;
  String get no;
  String get search;
  String get back;
  String get close;
  String get goHome;
  String get comingSoon;
  String get all;
  String get searchHint;

  // ===== Greetings =====
  String get hello;
  String get goodMorning;
  String get goodEvening;
  String get welcomeBack;
  String greetingByTime() {
    final hour = DateTime.now().hour;
    if (hour < 12) return goodMorning;
    if (hour < 18) return hello;
    return goodEvening;
  }

  // ===== Decks =====
  String get card;
  String get cards;
  String get paper;
  String get newPaper;
  String get editPaper;
  String get addPaper;
  String get paperName;
  String get paperNameHint;
  String get description;
  String get chooseColor;
  String get chooseIcon;
  String get yourPapers;

  // ===== Card types =====
  String get phrase;
  String get verb;
  String get word;
  String get noun;
  String get preposition;

  // ===== Card fields =====
  String get translation;
  String get inGerman;
  String get inNative;
  String get example;
  String get exampleOptional;
  String get notes;
  String get notesHint;
  String get tags;
  String get typeGermanHint;
  String get typeNativeHint;
  String get typePhraseHint;

  // ===== Noun form =====
  String get article;
  String get nounWord;
  String get nounWordHint;
  String get prepositionLabel;
  String get prepositionHint;
  String get caseLabel;
  String get verbInfinitivHint;

  // ===== SRS ratings =====
  String get ratingAgain;
  String get ratingHard;
  String get ratingGood;
  String get ratingEasy;
  String get tapToFlip;
  String get flipCard;

  // ===== Status =====
  String get statusNew;
  String get statusLearning;
  String get statusMastered;
  String get dueToday;
  String get streak;
  String get dayStreak;
  String get bestStreak;
  String get streakActiveMsg;
  String get streakInactiveMsg;

  // ===== Empty states =====
  String get noPapersYet;
  String get noPapersSubtitle;
  String get noCardsYet;
  String get noCardsSubtitle;
  String get noCardsDue;
  String get noCardsDueSubtitle;
  String get noResults;
  String get noActivityYet;

  // ===== Confirmations =====
  String get deleteCardTitle;
  String get deleteCardMsg;
  String get deletePaperTitle;
  String get deletePaperMsg;
  String get unsavedTitle;
  String get unsavedMsg;
  String get areYouSure;

  // ===== Success =====
  String get saved;
  String get cardAdded;
  String get cardUpdated;
  String get editCard;
  String get paperCreated;
  String get sessionComplete;
  String get wellDone;

  // ===== Errors =====
  String get genericError;
  String get emptyField;
  String get fieldRequired;

  // ===== Session =====
  String get reviewed;
  String get correct;

  // ===== Verb specifics =====
  String get infinitiv;
  String get verbType;
  String get verbRegular;
  String get verbIrregular;
  String get verbSeparable;
  String get verbReflexive;
  String get auxiliary;
  String get stammformen;
  String get conjugations;
  String get takesCase;

  // ===== Tenses =====
  String get praesens;
  String get praeteritum;
  String get perfekt;
  String get plusquamperfekt;
  String get futur1;
  String get imperativ;

  // ===== Settings =====
  String get appearance;
  String get theme;
  String get themeLight;
  String get themeDark;
  String get themeSystem;
  String get language;
  String get studySettings;
  String get dailyNewCards;
  String get dailyReviews;
  String get notifications;
  String get reminderTime;
  String get data;
  String get exportData;
  String get importData;
  String get about;
  String get version;
  String get madeIn;
  String get madeBy;
  String get defaultUsername;
  String get defaultUserBio;

  // ===== Stats =====
  String get totalCards;
  String get mastered;
  String get learning;
  String get dailyReviewsLabel;
  String get yourProgress;
  String get difficultCards;
  String get difficultCardsSubtitle;
  String get yourCards;

  // ===== Practice =====
  String get chooseMode;
  String get chooseModeDesc;
  String get practiceCards;
  String get practiceCardsDesc;
  String get practiceTyping;
  String get practiceTypingDesc;
  String get practiceCloze;
  String get practiceClozeDesc;
  String get practiceVerbDrill;
  String get practiceVerbDrillDesc;
  String get practiceMixedReview;
  String get practiceMixedReviewDesc;
  String get practicePhrases;
  String get practicePhrasesDesc;
  String get practiceVocabulary;
  String get practiceVocabularyDesc;
  String get practiceVerbsConjugation;
  String get practiceVerbsConjugationDesc;
  String get chooseExercise;

  // ===== Stats extras =====
  String get activity;
  String get reviewAllDifficult;
  String get missedLabel;
  String get seeAll;
  String get deckCarousel;

  // ===== Self-grading + History =====
  String get markCorrect;
  String get sessionHistory;
  String get noSessionsYet;
  String get seeHistory;
  String get duration;
  String get sessionScore;

  // ===== Practice config =====
  String get configureSession;
  String get allDecks;
  String get sessionSize;
  String get startSession;
  String get presetFocusNew;
  String get presetBalanced;
  String get presetRevision;
  String get presetMastered;
  String get presetFocusNewDesc;
  String get presetBalancedDesc;
  String get presetRevisionDesc;
  String get presetMasteredDesc;

  // ===== Settings: data + notifications + about =====
  String get resetData;
  String get resetDataDesc;
  String get resetDataConfirm;
  String get resetDone;
  String get resetFailed;
  String get exportFailed;
  String get importDone;
  String get importInvalidFile;
  String get importFailed;
  String get testNotification;
  String get testNotificationDesc;
  String get testNotificationSent;
  String get notificationsBlocked;
  String get notificationsBlockedMsg;
  String get openSettings;
  String get notificationsOnMsg;
  String get notificationsFailed;
  String get reminderChanged;
  String get reminderChangeFailed;
  String get aboutDescription;
  String get backupReminder;
  String get backupReminderDesc;
  String get backupReminderTitle;
  String get backupReminderBody;

  // ===== Direction / cram / stammformen drill =====
  String get direction;
  String get directionNormal;
  String get directionReverse;
  String get cramMode;
  String get cramModeDesc;
  String get listen;

  // ===== Speaking practice =====
  String get practiceSpeaking;
  String get repeatWord;
  String get doYourBest;
  String get reveal;
  String get micUnavailable;

  // ===== Gender practice =====
  String get practiceGenders;
  String get whichArticle;

  // ===== Motivational =====
  List<String> get motivationalQuotes;
}

// ──────────────────────────────────────────
// Tunisian Arabic (Derja) — RTL
// ──────────────────────────────────────────
class _DerjaStrings implements AppStrings {
  const _DerjaStrings();

  @override
  String get home => 'الرئيسية';
  @override
  String get papers => 'الأوراق';
  @override
  String get practice => 'تمرين';
  @override
  String get stats => 'الإحصائيات';
  @override
  String get settings => 'الإعدادات';

  @override
  String get onboardingSubtitle => 'تعلّم الألماني على طريقتك';
  @override
  String get haveAccount => 'تخطّى وابدأ فارغ';
  @override
  String get continueReview => 'كمّل مراجعة';
  @override
  String get onboardingLearnTitle => 'بطاقات وتصريف';
  @override
  String get onboardingLearnSubtitle =>
      'تعلّم الكلمات والأفعال الألمانية بطريقة مرتبة وواضحة';
  @override
  String get startWithDemo => 'ابدأ ببيانات تجريبية';
  @override
  String get startEmpty => 'ابدأ فارغ';
  @override
  String get save => 'إحفظ';
  @override
  String get cancel => 'بطّل';
  @override
  String get delete => 'إمسح';
  @override
  String get edit => 'بدّل';
  @override
  String get add => 'زيد';
  @override
  String get addCard => 'زيد بطاقة';
  @override
  String get confirm => 'تأكيد';
  @override
  String get start => 'إبدا';
  @override
  String get startReview => 'إبدا المراجعة';
  @override
  String get letsStart => 'يا الله نبداو';
  @override
  String get continueAction => 'كمّل';
  @override
  String get finish => 'سالينا';
  @override
  String get retry => 'عاود';
  @override
  String get skip => 'تجاوز';
  @override
  String get next => 'اللي بعدو';
  @override
  String get previous => 'اللي قبلو';
  @override
  String get ok => 'باهي';
  @override
  String get yes => 'إيه';
  @override
  String get no => 'لا';
  @override
  String get search => 'لوّج';
  @override
  String get back => 'إرجع';
  @override
  String get close => 'سكّر';
  @override
  String get goHome => 'إرجع للرئيسية';
  @override
  String get comingSoon => 'قريبا إن شاء الله 🚀';
  @override
  String get all => 'الكل';
  @override
  String get searchHint => 'لوّج على ورقة...';

  @override
  String get hello => 'أهلا بيك';
  @override
  String get goodMorning => 'صباح الخير';
  @override
  String get goodEvening => 'مسا الخير';
  @override
  String get welcomeBack => 'مرحبا بيك مرة أخرى';
  @override
  String greetingByTime() {
    final h = DateTime.now().hour;
    if (h < 12) return goodMorning;
    if (h < 18) return hello;
    return goodEvening;
  }

  @override
  String get card => 'بطاقة';
  @override
  String get cards => 'بطاقات';
  @override
  String get paper => 'ورقة';
  @override
  String get newPaper => 'ورقة جديدة';
  @override
  String get editPaper => 'بدّل الورقة';
  @override
  String get addPaper => 'زيد ورقة';
  @override
  String get paperName => 'إسم الورقة';
  @override
  String get paperNameHint => 'مثلا: ورقة 1 - 17 ماي';
  @override
  String get description => 'وصف صغير (اختياري)';
  @override
  String get chooseColor => 'اختار لون';
  @override
  String get chooseIcon => 'اختار أيقونة';
  @override
  String get yourPapers => 'الأوراق متاعك';

  @override
  String get phrase => 'جملة';
  @override
  String get verb => 'فعل';
  @override
  String get word => 'كلمة';
  @override
  String get noun => 'إسم';
  @override
  String get preposition => 'حرف جر';

  @override
  String get translation => 'الترجمة';
  @override
  String get inGerman => 'بالألماني';
  @override
  String get inNative => 'بالدارجة';
  @override
  String get example => 'مثال';
  @override
  String get exampleOptional => 'مثال (اختياري)';
  @override
  String get notes => 'ملاحظات';
  @override
  String get notesHint => 'اكتب أي حاجة تساعدك تتفكر';
  @override
  String get tags => 'أوسمة';
  @override
  String get typeGermanHint => 'اكتب الجملة بالألماني';
  @override
  String get typeNativeHint => 'اكتب الترجمة بالدارجة';
  @override
  String get typePhraseHint => 'مثلا: Ich gehe ins Kino';

  @override
  String get article => 'الأداة';
  @override
  String get nounWord => 'الكلمة';
  @override
  String get nounWordHint => 'مثلا: Tisch';
  @override
  String get prepositionLabel => 'حرف الجر';
  @override
  String get prepositionHint => 'مثلا: mit';
  @override
  String get caseLabel => 'الحالة';
  @override
  String get verbInfinitivHint => 'مثلا: gehen';

  @override
  String get ratingAgain => 'نسيتها';
  @override
  String get ratingHard => 'صعيبة';
  @override
  String get ratingGood => 'مليحة';
  @override
  String get ratingEasy => 'ساهلة برشا';
  @override
  String get tapToFlip => 'إضغط للقلب';
  @override
  String get flipCard => 'إقلب البطاقة';

  @override
  String get statusNew => 'جديدة';
  @override
  String get statusLearning => 'نقراها';
  @override
  String get statusMastered => 'حفظتها';
  @override
  String get dueToday => 'لازمك تراجعها اليوم';
  @override
  String get streak => 'السلسلة';
  @override
  String get dayStreak => 'يوم متواصل';
  @override
  String get bestStreak => 'أحسن سلسلة';
  @override
  String get streakActiveMsg => 'إستمر هكا، أنت ماشي ملاح!';
  @override
  String get streakInactiveMsg => 'إبدا تراجع اليوم وزيد سلسلتك';

  @override
  String get noPapersYet => 'مازلت ما عندكش حتى ورقة';
  @override
  String get noPapersSubtitle =>
      'إبدا بإضافة ورقة جديدة وحط فيها الجمل والكلمات اللي تحب تحفظهم';
  @override
  String get noCardsYet => 'الورقة هاذي خاوية';
  @override
  String get noCardsSubtitle => 'زيد بطاقات جديدة باش تبدا تراجع';
  @override
  String get noCardsDue => 'ما عندكش بطاقات لازمك تراجعها اليوم 🎉';
  @override
  String get noCardsDueSubtitle => 'إرتاح ولا زيد بطاقات جديدة';
  @override
  String get noResults => 'ما لقيتش حتى حاجة';
  @override
  String get noActivityYet => 'إبدا تراجع باش تشوف النشاط متاعك';

  @override
  String get deleteCardTitle => 'تحب تمسح البطاقة هاذي؟';
  @override
  String get deleteCardMsg => 'إذا مسحتها ما تنجمش ترجّعها';
  @override
  String get deletePaperTitle => 'تحب تمسح الورقة كاملة؟';
  @override
  String get deletePaperMsg => 'بطاقاتها الكل بش تتمسح';
  @override
  String get unsavedTitle => 'تحب تخرج بلا ما تحفظ؟';
  @override
  String get unsavedMsg => 'التبديلات اللي عملتها بش تضيع';
  @override
  String get areYouSure => 'متأكد؟';

  @override
  String get saved => 'تحفظت ✅';
  @override
  String get cardAdded => 'زيدت البطاقة في الورقة';
  @override
  String get cardUpdated => 'تحدّثت البطاقة ✅';
  @override
  String get editCard => 'عدّل البطاقة';
  @override
  String get paperCreated => 'الورقة جاهزة!';
  @override
  String get sessionComplete => 'برافو عليك! كمّلت المراجعة';
  @override
  String get wellDone => 'برافو عليك يا بطل! 🎉';

  @override
  String get genericError => 'صار مشكل، عاود جرّب';
  @override
  String get emptyField => 'هاذا المكان فارغ، لازمك تعمرو';
  @override
  String get fieldRequired => 'لازمك تعمر هاذا';

  @override
  String get reviewed => 'راجعت';
  @override
  String get correct => 'صح';

  @override
  String get infinitiv => 'Infinitiv';
  @override
  String get verbType => 'نوع الفعل';
  @override
  String get verbRegular => 'عادي';
  @override
  String get verbIrregular => 'شاذ';
  @override
  String get verbSeparable => 'منفصل';
  @override
  String get verbReflexive => 'انعكاسي';
  @override
  String get auxiliary => 'الفعل المساعد';
  @override
  String get stammformen => 'الصيغ الأساسية';
  @override
  String get conjugations => 'التصريفات';
  @override
  String get takesCase => 'تتبع حالة';

  @override
  String get praesens => 'Präsens (المضارع)';
  @override
  String get praeteritum => 'Präteritum (الماضي)';
  @override
  String get perfekt => 'Perfekt (الماضي التام)';
  @override
  String get plusquamperfekt => 'Plusquamperfekt';
  @override
  String get futur1 => 'Futur I (المستقبل)';
  @override
  String get imperativ => 'Imperativ (الأمر)';

  @override
  String get appearance => 'المظهر';
  @override
  String get theme => 'السمة';
  @override
  String get themeLight => 'فاتح';
  @override
  String get themeDark => 'مظلم';
  @override
  String get themeSystem => 'حسب النظام';
  @override
  String get language => 'اللغة';
  @override
  String get studySettings => 'إعدادات الدراسة';
  @override
  String get dailyNewCards => 'بطاقات جديدة في النهار';
  @override
  String get dailyReviews => 'أقصى عدد للمراجعة';
  @override
  String get notifications => 'التنبيهات';
  @override
  String get reminderTime => 'وقت التذكير';
  @override
  String get data => 'البيانات';
  @override
  String get exportData => 'صدّر بياناتك';
  @override
  String get importData => 'إستورد بيانات';
  @override
  String get about => 'على التطبيق';
  @override
  String get version => 'إصدار التطبيق';
  @override
  String get madeIn => 'صنع بـ ❤️ في تونس';
  @override
  String get madeBy => 'تصمّم من طرف MedAdemBHA';
  @override
  String get defaultUsername => 'مستخدم Wortschatz';
  @override
  String get defaultUserBio => 'إقرا الألماني وبس!';

  @override
  String get totalCards => 'البطاقات في الكل';
  @override
  String get mastered => 'حفظتهم مليح';
  @override
  String get learning => 'نقراهم';
  @override
  String get dailyReviewsLabel => 'مراجعاتك اليومية';
  @override
  String get yourProgress => 'شوف كيفاش تتقدم';
  @override
  String get difficultCards => 'البطاقات الصعيبة عليك';
  @override
  String get difficultCardsSubtitle => 'البطاقات اللي تنساهم برشا، رجّع راجعها';
  @override
  String get yourCards => 'البطاقات متاعك';

  @override
  String get chooseMode => 'إختار كيفاش تحب تتمرّن اليوم';
  @override
  String get chooseModeDesc => 'اختار الطريقة اللي تعجبك';
  @override
  String get practiceCards => 'البطاقات';
  @override
  String get practiceCardsDesc => 'إقلب البطاقات وتذكر';
  @override
  String get practiceTyping => 'الكتابة';
  @override
  String get practiceTypingDesc => 'إكتب الترجمة بيدك';
  @override
  String get practiceCloze => 'الفراغات';
  @override
  String get practiceClozeDesc => 'إملا الكلمات الناقصة';
  @override
  String get practiceVerbDrill => 'تحدي الأفعال';
  @override
  String get practiceVerbDrillDesc => 'صرّف الأفعال بسرعة';
  @override
  String get practiceMixedReview => 'مراجعة مخلوطة';
  @override
  String get practiceMixedReviewDesc => 'راجع بطاقات من كل الأوراق مخلوطة';
  @override
  String get practicePhrases => 'الجُمَل';
  @override
  String get practicePhrasesDesc => 'تمرّن على الجمل بالبطاقات ولا بالفراغات';
  @override
  String get practiceVocabulary => 'المفردات';
  @override
  String get practiceVocabularyDesc => 'إكتب ترجمة الكلمات';
  @override
  String get practiceVerbsConjugation => 'الأفعال والتصريف';
  @override
  String get practiceVerbsConjugationDesc => 'عمّر جدول تصريف الفعل';
  @override
  String get chooseExercise => 'إختار نوع التمرين';
  @override
  String get activity => 'نشاطك';
  @override
  String get reviewAllDifficult => 'راجع هاذي الكل';
  @override
  String get missedLabel => 'مرة نسيتها';
  @override
  String get seeAll => 'عرض الكل';
  @override
  String get deckCarousel => 'أوراقك';

  @override
  String get markCorrect => 'صح في الحقيقة ↩';
  @override
  String get sessionHistory => 'تاريخ الجلسات';
  @override
  String get noSessionsYet => 'ما عندكش جلسات بعد';
  @override
  String get seeHistory => 'شوف الكل';
  @override
  String get duration => 'المدة';
  @override
  String get sessionScore => 'النتيجة';

  @override
  String get configureSession => 'اختار الجلسة';
  @override
  String get allDecks => 'كل الأوراق';
  @override
  String get sessionSize => 'عدد البطاقات';
  @override
  String get startSession => 'إبدا';
  @override
  String get presetFocusNew => 'بطاقات جديدة';
  @override
  String get presetBalanced => 'متوازن';
  @override
  String get presetRevision => 'مراجعة';
  @override
  String get presetMastered => 'تعمّق';
  @override
  String get presetFocusNewDesc => '٦٠٪ جديدة + ١٠٪ قديمة';
  @override
  String get presetBalancedDesc => '٣٠٪ جديدة + ٢٠٪ قديمة';
  @override
  String get presetRevisionDesc => '١٠٪ جديدة + ٣٥٪ قديمة';
  @override
  String get presetMasteredDesc => 'صفر جديدة + ٧٠٪ قديمة';

  @override
  String get resetData => 'مسح البيانات';
  @override
  String get resetDataDesc => 'إمسح الكل وإبدا فارغ';
  @override
  String get resetDataConfirm =>
      'هذا باش يمسح كل الأوراق والبطاقات والتقدم نهائيا. التطبيق باش يولّي فارغ. تكمّل؟';
  @override
  String get resetDone => 'تمسحت البيانات الكل ✅';
  @override
  String get resetFailed => 'فشل المسح';
  @override
  String get exportFailed => 'فشل التصدير';
  @override
  String get importDone => 'تم الاستيراد ✅';
  @override
  String get importInvalidFile => 'ملف غير صالح';
  @override
  String get importFailed => 'فشل الاستيراد';
  @override
  String get testNotification => 'جرّب التنبيه';
  @override
  String get testNotificationDesc => 'إبعث تنبيه توا';
  @override
  String get testNotificationSent => 'تبعث التنبيه ✅';
  @override
  String get notificationsBlocked => 'التنبيهات محجوبة';
  @override
  String get notificationsBlockedMsg => 'فعّل التنبيهات لهذا التطبيق من إعدادات الهاتف.';
  @override
  String get openSettings => 'فتح الإعدادات';
  @override
  String get notificationsOnMsg => 'تفعّلت التنبيهات';
  @override
  String get notificationsFailed => 'ما نجمناش نفعّلو التنبيهات';
  @override
  String get reminderChanged => 'تبدّل وقت التنبيه';
  @override
  String get reminderChangeFailed => 'ما نجمناش نبدّلو وقت التنبيه';
  @override
  String get aboutDescription =>
      'تعلّم الألماني بطريقة ذكية مع بطاقات التعلّم وخوارزمية التكرار المتباعد.';
  @override
  String get backupReminder => 'تذكير بالنسخة الاحتياطية';
  @override
  String get backupReminderDesc => 'تنبيه أسبوعي باش تصدّر نسخة من بياناتك';
  @override
  String get backupReminderTitle => 'وقت النسخة الاحتياطية 💾';
  @override
  String get backupReminderBody => 'صدّر نسخة من بطاقاتك باش ما تضيعش.';

  @override
  String get direction => 'الاتجاه';
  @override
  String get directionNormal => 'ألماني ← ترجمة';
  @override
  String get directionReverse => 'ترجمة ← ألماني';
  @override
  String get cramMode => 'مراجعة حرة';
  @override
  String get cramModeDesc => 'التقييمات ما تبدلش جدولة المراجعة';
  @override
  String get listen => 'إسمع';
  @override
  String get practiceSpeaking => 'نطق وترديد';
  @override
  String get repeatWord => 'عاود الكلمة';
  @override
  String get doYourBest => 'جرّب على روحك!';
  @override
  String get reveal => 'كشف الإجابة';
  @override
  String get micUnavailable => 'التعرّف على الصوت ما يخدمش في جهازك';
  @override
  String get practiceGenders => 'der / die / das';
  @override
  String get whichArticle => 'شنية أداة التعريف الصحيحة؟';

  @override
  List<String> get motivationalQuotes => [
        'كل يوم كلمة جديدة، أحسن من قاعد',
        'الألماني صعيب بس مش مستحيل',
        'روح بشويا بشويا، أهم حاجة ما تتوقفش',
        'البطل اللي يحاول كل يوم',
        'Schritt für Schritt = خطوة بخطوة',
        '5 دقائق في النهار، خير من ساعة في الجمعة',
      ];
}

// ──────────────────────────────────────────
// Arabic (Modern Standard) — RTL
// ──────────────────────────────────────────
class _ArabicStrings extends _DerjaStrings {
  const _ArabicStrings();

  @override
  String get onboardingSubtitle => 'تعلّم الألمانية بالطريقة التي تناسبك';
  @override
  String get haveAccount => 'تخطّي والبدء بدون بيانات';
  @override
  String get continueReview => 'متابعة المراجعة';
  @override
  String get save => 'حفظ';
  @override
  String get cancel => 'إلغاء';
  @override
  String get delete => 'حذف';
  @override
  String get edit => 'تعديل';
  @override
  String get add => 'إضافة';
  @override
  String get addCard => 'إضافة بطاقة';
  @override
  String get start => 'ابدأ';
  @override
  String get startReview => 'بدء المراجعة';
  @override
  String get letsStart => 'لنبدأ';
  @override
  String get continueAction => 'متابعة';
  @override
  String get finish => 'إنهاء';
  @override
  String get skip => 'تخطّي';
  @override
  String get next => 'التالي';
  @override
  String get previous => 'السابق';
  @override
  String get ok => 'حسنًا';
  @override
  String get yes => 'نعم';
  @override
  String get search => 'بحث';
  @override
  String get back => 'رجوع';
  @override
  String get close => 'إغلاق';
  @override
  String get goHome => 'العودة إلى الرئيسية';
  @override
  String get comingSoon => 'قريبًا';
  @override
  String get searchHint => 'ابحث عن مجموعة...';

  @override
  String get hello => 'مرحبًا بك';
  @override
  String get welcomeBack => 'مرحبًا بعودتك';

  @override
  String get papers => 'المجموعات';
  @override
  String get paper => 'مجموعة';
  @override
  String get newPaper => 'مجموعة جديدة';
  @override
  String get editPaper => 'تعديل المجموعة';
  @override
  String get addPaper => 'إضافة مجموعة';
  @override
  String get paperName => 'اسم المجموعة';
  @override
  String get paperNameHint => 'مثال: الأسبوع 1 - التحيات';
  @override
  String get description => 'وصف قصير (اختياري)';
  @override
  String get chooseColor => 'اختر لونًا';
  @override
  String get chooseIcon => 'اختر أيقونة';
  @override
  String get yourPapers => 'مجموعاتك';

  @override
  String get noun => 'اسم';
  @override
  String get inNative => 'بالعربية';
  @override
  String get notesHint => 'اكتب أي ملاحظة تساعدك على التذكّر';
  @override
  String get typeGermanHint => 'اكتب الجملة بالألمانية';
  @override
  String get typeNativeHint => 'اكتب الترجمة بالعربية';
  @override
  String get typePhraseHint => 'مثال: Ich gehe ins Kino';

  @override
  String get ratingAgain => 'نسيت';
  @override
  String get ratingHard => 'صعب';
  @override
  String get ratingGood => 'جيد';
  @override
  String get ratingEasy => 'سهل جدًا';
  @override
  String get tapToFlip => 'اضغط لقلب البطاقة';
  @override
  String get flipCard => 'اقلب البطاقة';

  @override
  String get statusLearning => 'قيد التعلّم';
  @override
  String get statusMastered => 'تم إتقانها';
  @override
  String get dueToday => 'مطلوبة للمراجعة اليوم';
  @override
  String get dayStreak => 'يومًا متتاليًا';
  @override
  String get bestStreak => 'أفضل سلسلة';
  @override
  String get streakActiveMsg => 'استمر، أنت تتقدم بشكل جيد!';
  @override
  String get streakInactiveMsg => 'ابدأ المراجعة اليوم وابنِ سلسلتك';

  @override
  String get noPapersYet => 'لا توجد مجموعات بعد';
  @override
  String get noPapersSubtitle =>
      'ابدأ بإضافة مجموعة جديدة وضع فيها الجمل والكلمات التي تريد حفظها';
  @override
  String get noCardsYet => 'هذه المجموعة فارغة';
  @override
  String get noCardsSubtitle => 'أضف بطاقات جديدة لبدء المراجعة';
  @override
  String get noCardsDue => 'لا توجد بطاقات للمراجعة اليوم';
  @override
  String get noCardsDueSubtitle => 'يمكنك أخذ استراحة أو إضافة بطاقات جديدة';
  @override
  String get noResults => 'لا توجد نتائج';
  @override
  String get noActivityYet => 'ابدأ المراجعة لعرض نشاطك';

  @override
  String get deleteCardTitle => 'هل تريد حذف هذه البطاقة؟';
  @override
  String get deleteCardMsg => 'لا يمكن التراجع عن هذا الإجراء';
  @override
  String get deletePaperTitle => 'هل تريد حذف هذه المجموعة؟';
  @override
  String get deletePaperMsg => 'سيتم حذف كل البطاقات داخل هذه المجموعة';
  @override
  String get unsavedTitle => 'هل تريد الخروج بدون حفظ؟';
  @override
  String get unsavedMsg => 'ستفقد التغييرات غير المحفوظة';
  @override
  String get areYouSure => 'هل أنت متأكد؟';

  @override
  String get saved => 'تم الحفظ';
  @override
  String get cardAdded => 'تمت إضافة البطاقة إلى المجموعة';
  @override
  String get cardUpdated => 'تم تحديث البطاقة';
  @override
  String get editCard => 'تعديل البطاقة';
  @override
  String get paperCreated => 'تم إنشاء المجموعة';
  @override
  String get sessionComplete => 'أحسنت! اكتملت الجلسة';
  @override
  String get wellDone => 'أحسنت!';

  @override
  String get genericError => 'حدث خطأ، حاول مرة أخرى';
  @override
  String get emptyField => 'هذا الحقل مطلوب';
  @override
  String get fieldRequired => 'يرجى ملء هذا الحقل';

  @override
  String get reviewed => 'تمت المراجعة';
  @override
  String get correct => 'صحيح';

  @override
  String get verbRegular => 'منتظم';
  @override
  String get verbIrregular => 'غير منتظم';
  @override
  String get takesCase => 'يتطلب حالة إعرابية';

  @override
  String get themeLight => 'فاتح';
  @override
  String get themeDark => 'داكن';
  @override
  String get themeSystem => 'حسب النظام';
  @override
  String get dailyNewCards => 'بطاقات جديدة يوميًا';
  @override
  String get dailyReviews => 'الحد الأقصى للمراجعات اليومية';
  @override
  String get exportData => 'تصدير البيانات';
  @override
  String get importData => 'استيراد البيانات';
  @override
  String get about => 'حول التطبيق';
  @override
  String get madeIn => 'صُنع في تونس';
  @override
  String get defaultUsername => 'مستخدم Wortschatz';
  @override
  String get defaultUserBio => 'أتعلّم الألمانية';

  @override
  String get totalCards => 'إجمالي البطاقات';
  @override
  String get mastered => 'تم إتقانها';
  @override
  String get learning => 'قيد التعلّم';
  @override
  String get yourProgress => 'تقدّمك';
  @override
  String get difficultCards => 'البطاقات الصعبة';
  @override
  String get difficultCardsSubtitle =>
      'البطاقات التي تنساها كثيرًا، راجعها مرة أخرى';
  @override
  String get yourCards => 'بطاقاتك';

  @override
  String get chooseMode => 'اختر طريقة التمرين اليوم';
  @override
  String get chooseModeDesc => 'اختر الوضع المناسب لك';
  @override
  String get practiceCards => 'بطاقات تعليمية';
  @override
  String get practiceCardsDesc => 'اقلب البطاقات وتذكّر الإجابة';
  @override
  String get practiceTyping => 'الكتابة';
  @override
  String get practiceTypingDesc => 'اكتب الترجمة بنفسك';
  @override
  String get practiceCloze => 'ملء الفراغات';
  @override
  String get practiceClozeDesc => 'أكمل الكلمات الناقصة';
  @override
  String get practiceVerbDrill => 'تمرين الأفعال';
  @override
  String get practiceVerbDrillDesc => 'صرّف الأفعال بسرعة';
  @override
  String get practiceMixedReview => 'مراجعة مختلطة';
  @override
  String get practiceMixedReviewDesc => 'راجع بطاقات من كل المجموعات';
  @override
  String get activity => 'النشاط';
  @override
  String get reviewAllDifficult => 'راجع كل البطاقات الصعبة';
  @override
  String get missedLabel => 'مرات النسيان';
  @override
  String get seeAll => 'عرض الكل';
  @override
  String get deckCarousel => 'مجموعاتك';

  @override
  String get markCorrect => 'كانت إجابتي صحيحة';
  @override
  String get noSessionsYet => 'لا توجد جلسات بعد';
  @override
  String get seeHistory => 'عرض الكل';
  @override
  String get configureSession => 'إعداد الجلسة';
  @override
  String get allDecks => 'كل المجموعات';
  @override
  String get sessionSize => 'عدد البطاقات في الجلسة';
  @override
  String get startSession => 'ابدأ';
  @override
  String get presetFocusNew => 'بطاقات جديدة';
  @override
  String get presetMastered => 'مراجعة عميقة';
  @override
  String get presetFocusNewDesc => '٦٠٪ جديدة + ١٠٪ متقنة';
  @override
  String get presetBalancedDesc => '٣٠٪ جديدة + ٢٠٪ متقنة';
  @override
  String get presetRevisionDesc => '١٠٪ جديدة + ٣٥٪ متقنة';
  @override
  String get presetMasteredDesc => '٠٪ جديدة + ٧٠٪ متقنة';

  @override
  String get direction => 'الاتجاه';
  @override
  String get directionNormal => 'من الألمانية إلى الترجمة';
  @override
  String get directionReverse => 'من الترجمة إلى الألمانية';
  @override
  String get cramMode => 'مراجعة حرة';
  @override
  String get cramModeDesc => 'التقييمات لا تؤثر على جدولة المراجعة';
  @override
  String get listen => 'استمع';
  @override
  String get practiceSpeaking => 'نطق وترديد';
  @override
  String get repeatWord => 'ردّد الكلمة';
  @override
  String get doYourBest => 'ابذل جهدك!';
  @override
  String get reveal => 'إظهار الإجابة';
  @override
  String get micUnavailable => 'التعرّف على الكلام غير متاح على هذا الجهاز';
  @override
  String get practiceGenders => 'der / die / das';
  @override
  String get whichArticle => 'ما أداة التعريف الصحيحة؟';

  @override
  List<String> get motivationalQuotes => [
        'كلمة جديدة كل يوم أفضل من التوقف',
        'الألمانية صعبة لكنها ليست مستحيلة',
        'تقدّم ببطء ولا تتوقف',
        'المهم أن تحاول كل يوم',
        'Schritt für Schritt — خطوة بخطوة',
        'خمس دقائق يوميًا أفضل من ساعة مرة واحدة في الأسبوع',
      ];
}

// ──────────────────────────────────────────
// English — LTR
// ──────────────────────────────────────────
class _EnglishStrings implements AppStrings {
  const _EnglishStrings();

  @override
  String get home => 'Home';
  @override
  String get papers => 'Decks';
  @override
  String get practice => 'Practice';
  @override
  String get stats => 'Stats';
  @override
  String get settings => 'Settings';

  @override
  String get onboardingSubtitle => 'Learn German your way';
  @override
  String get haveAccount => 'Skip and start empty';
  @override
  String get continueReview => 'Continue reviewing';
  @override
  String get onboardingLearnTitle => 'Cards & Conjugation';
  @override
  String get onboardingLearnSubtitle =>
      'Learn German words and verbs in a clear, organized way';
  @override
  String get startWithDemo => 'Start with sample data';
  @override
  String get startEmpty => 'Start empty';
  @override
  String get save => 'Save';
  @override
  String get cancel => 'Cancel';
  @override
  String get delete => 'Delete';
  @override
  String get edit => 'Edit';
  @override
  String get add => 'Add';
  @override
  String get addCard => 'Add Card';
  @override
  String get confirm => 'Confirm';
  @override
  String get start => 'Start';
  @override
  String get startReview => 'Start Review';
  @override
  String get letsStart => "Let's go!";
  @override
  String get continueAction => 'Continue';
  @override
  String get finish => 'Done';
  @override
  String get retry => 'Try again';
  @override
  String get skip => 'Skip';
  @override
  String get next => 'Next';
  @override
  String get previous => 'Previous';
  @override
  String get ok => 'OK';
  @override
  String get yes => 'Yes';
  @override
  String get no => 'No';
  @override
  String get search => 'Search';
  @override
  String get back => 'Back';
  @override
  String get close => 'Close';
  @override
  String get goHome => 'Go Home';
  @override
  String get comingSoon => 'Coming soon 🚀';
  @override
  String get all => 'All';
  @override
  String get searchHint => 'Search a deck...';

  @override
  String get hello => 'Hello!';
  @override
  String get goodMorning => 'Good morning';
  @override
  String get goodEvening => 'Good evening';
  @override
  String get welcomeBack => 'Welcome back!';
  @override
  String greetingByTime() {
    final h = DateTime.now().hour;
    if (h < 12) return goodMorning;
    if (h < 18) return hello;
    return goodEvening;
  }

  @override
  String get card => 'Card';
  @override
  String get cards => 'cards';
  @override
  String get paper => 'Deck';
  @override
  String get newPaper => 'New Deck';
  @override
  String get editPaper => 'Edit Deck';
  @override
  String get addPaper => 'Add Deck';
  @override
  String get paperName => 'Deck name';
  @override
  String get paperNameHint => 'e.g.: Week 1 – Greetings';
  @override
  String get description => 'Short description (optional)';
  @override
  String get chooseColor => 'Choose color';
  @override
  String get chooseIcon => 'Choose icon';
  @override
  String get yourPapers => 'Your Decks';

  @override
  String get phrase => 'Phrase';
  @override
  String get verb => 'Verb';
  @override
  String get word => 'Word';
  @override
  String get noun => 'Noun';
  @override
  String get preposition => 'Preposition';

  @override
  String get translation => 'Translation';
  @override
  String get inGerman => 'In German';
  @override
  String get inNative => 'In English';
  @override
  String get example => 'Example';
  @override
  String get exampleOptional => 'Example (optional)';
  @override
  String get notes => 'Notes';
  @override
  String get notesHint => 'Write anything that helps you remember';
  @override
  String get tags => 'Tags';
  @override
  String get typeGermanHint => 'Type the German phrase';
  @override
  String get typeNativeHint => 'Type the English translation';
  @override
  String get typePhraseHint => 'e.g.: Ich gehe ins Kino';

  @override
  String get article => 'Article';
  @override
  String get nounWord => 'Word';
  @override
  String get nounWordHint => 'e.g.: Tisch';
  @override
  String get prepositionLabel => 'Preposition';
  @override
  String get prepositionHint => 'e.g.: mit';
  @override
  String get caseLabel => 'Case';
  @override
  String get verbInfinitivHint => 'e.g.: gehen';

  @override
  String get ratingAgain => 'Again';
  @override
  String get ratingHard => 'Hard';
  @override
  String get ratingGood => 'Good';
  @override
  String get ratingEasy => 'Easy';
  @override
  String get tapToFlip => 'Tap to flip';
  @override
  String get flipCard => 'Flip Card';

  @override
  String get statusNew => 'New';
  @override
  String get statusLearning => 'Learning';
  @override
  String get statusMastered => 'Mastered';
  @override
  String get dueToday => 'Due today';
  @override
  String get streak => 'Streak';
  @override
  String get dayStreak => 'day streak';
  @override
  String get bestStreak => 'Best streak';
  @override
  String get streakActiveMsg => 'Keep it up, you\'re doing great!';
  @override
  String get streakInactiveMsg => 'Start reviewing today to build your streak';

  @override
  String get noPapersYet => 'No decks yet';
  @override
  String get noPapersSubtitle =>
      'Create a deck and add words you want to learn';
  @override
  String get noCardsYet => 'This deck is empty';
  @override
  String get noCardsSubtitle => 'Add cards to start studying';
  @override
  String get noCardsDue => 'No cards due today 🎉';
  @override
  String get noCardsDueSubtitle => 'Take a break or add new cards';
  @override
  String get noResults => 'Nothing found';
  @override
  String get noActivityYet => 'Start reviewing to see your activity';

  @override
  String get deleteCardTitle => 'Delete this card?';
  @override
  String get deleteCardMsg => 'This cannot be undone';
  @override
  String get deletePaperTitle => 'Delete this deck?';
  @override
  String get deletePaperMsg => 'All cards in this deck will be deleted';
  @override
  String get unsavedTitle => 'Discard changes?';
  @override
  String get unsavedMsg => 'Unsaved changes will be lost';
  @override
  String get areYouSure => 'Are you sure?';

  @override
  String get saved => 'Saved ✅';
  @override
  String get cardAdded => 'Card added to deck';
  @override
  String get cardUpdated => 'Card updated ✅';
  @override
  String get editCard => 'Edit card';
  @override
  String get paperCreated => 'Deck created!';
  @override
  String get sessionComplete => 'Great job! Session complete';
  @override
  String get wellDone => 'Well done! 🎉';

  @override
  String get genericError => 'Something went wrong, try again';
  @override
  String get emptyField => 'This field is required';
  @override
  String get fieldRequired => 'Please fill this in';

  @override
  String get reviewed => 'Reviewed';
  @override
  String get correct => 'Correct';

  @override
  String get infinitiv => 'Infinitiv';
  @override
  String get verbType => 'Verb type';
  @override
  String get verbRegular => 'Regular';
  @override
  String get verbIrregular => 'Irregular';
  @override
  String get verbSeparable => 'Separable';
  @override
  String get verbReflexive => 'Reflexive';
  @override
  String get auxiliary => 'Auxiliary verb';
  @override
  String get stammformen => 'Principal parts';
  @override
  String get conjugations => 'Conjugations';
  @override
  String get takesCase => 'Takes case';

  @override
  String get praesens => 'Präsens (Present)';
  @override
  String get praeteritum => 'Präteritum (Simple past)';
  @override
  String get perfekt => 'Perfekt (Perfect)';
  @override
  String get plusquamperfekt => 'Plusquamperfekt';
  @override
  String get futur1 => 'Futur I (Future)';
  @override
  String get imperativ => 'Imperativ (Imperative)';

  @override
  String get appearance => 'Appearance';
  @override
  String get theme => 'Theme';
  @override
  String get themeLight => 'Light';
  @override
  String get themeDark => 'Dark';
  @override
  String get themeSystem => 'System default';
  @override
  String get language => 'Language';
  @override
  String get studySettings => 'Study Settings';
  @override
  String get dailyNewCards => 'New cards per day';
  @override
  String get dailyReviews => 'Max reviews per day';
  @override
  String get notifications => 'Notifications';
  @override
  String get reminderTime => 'Reminder time';
  @override
  String get data => 'Data';
  @override
  String get exportData => 'Export data';
  @override
  String get importData => 'Import data';
  @override
  String get about => 'About';
  @override
  String get version => 'App version';
  @override
  String get madeIn => 'Made with ❤️ in Tunisia';
  @override
  String get madeBy => 'Made by MedAdemBHA';
  @override
  String get defaultUsername => 'Wortschatz User';
  @override
  String get defaultUserBio => 'Learning German!';

  @override
  String get totalCards => 'Total cards';
  @override
  String get mastered => 'Mastered';
  @override
  String get learning => 'Learning';
  @override
  String get dailyReviewsLabel => 'Daily reviews';
  @override
  String get yourProgress => 'Your progress';
  @override
  String get difficultCards => 'Difficult cards';
  @override
  String get difficultCardsSubtitle =>
      'Cards you keep forgetting — review them again';
  @override
  String get yourCards => 'Your cards';

  @override
  String get chooseMode => 'Choose how to practice today';
  @override
  String get chooseModeDesc => 'Pick the mode you like';
  @override
  String get practiceCards => 'Flashcards';
  @override
  String get practiceCardsDesc => 'Flip cards and remember';
  @override
  String get practiceTyping => 'Typing';
  @override
  String get practiceTypingDesc => 'Type the translation';
  @override
  String get practiceCloze => 'Fill the gap';
  @override
  String get practiceClozeDesc => 'Complete the missing words';
  @override
  String get practiceVerbDrill => 'Verb Drill';
  @override
  String get practiceVerbDrillDesc => 'Conjugate verbs quickly';
  @override
  String get practiceMixedReview => 'Mixed Review';
  @override
  String get practiceMixedReviewDesc => 'Review cards from all your decks';
  @override
  String get practicePhrases => 'Phrases';
  @override
  String get practicePhrasesDesc => 'Practice phrases with cards or gaps';
  @override
  String get practiceVocabulary => 'Vocabulary';
  @override
  String get practiceVocabularyDesc => 'Type the translation of words';
  @override
  String get practiceVerbsConjugation => 'Verbs & Conjugation';
  @override
  String get practiceVerbsConjugationDesc => 'Fill in the verb conjugation table';
  @override
  String get chooseExercise => 'Choose exercise';
  @override
  String get activity => 'Activity';
  @override
  String get reviewAllDifficult => 'Review all difficult';
  @override
  String get missedLabel => 'times missed';
  @override
  String get seeAll => 'See all';
  @override
  String get deckCarousel => 'Your Decks';

  @override
  String get markCorrect => 'I was right ↩';
  @override
  String get sessionHistory => 'Session History';
  @override
  String get noSessionsYet => 'No sessions yet';
  @override
  String get seeHistory => 'See all';
  @override
  String get duration => 'Duration';
  @override
  String get sessionScore => 'Score';

  @override
  String get configureSession => 'Configure Session';
  @override
  String get allDecks => 'All Decks';
  @override
  String get sessionSize => 'Cards per session';
  @override
  String get startSession => 'Start';
  @override
  String get presetFocusNew => 'New Cards';
  @override
  String get presetBalanced => 'Balanced';
  @override
  String get presetRevision => 'Revision';
  @override
  String get presetMastered => 'Deep Review';
  @override
  String get presetFocusNewDesc => '60% new + 10% mastered';
  @override
  String get presetBalancedDesc => '30% new + 20% mastered';
  @override
  String get presetRevisionDesc => '10% new + 35% mastered';
  @override
  String get presetMasteredDesc => '0% new + 70% mastered';

  @override
  String get resetData => 'Reset Data';
  @override
  String get resetDataDesc => 'Delete everything and start empty';
  @override
  String get resetDataConfirm =>
      'This permanently deletes all decks, cards and progress. The app will be empty. Continue?';
  @override
  String get resetDone => 'All data cleared ✅';
  @override
  String get resetFailed => 'Reset failed';
  @override
  String get exportFailed => 'Export failed';
  @override
  String get importDone => 'Imported ✅';
  @override
  String get importInvalidFile => 'Invalid file';
  @override
  String get importFailed => 'Import failed';
  @override
  String get testNotification => 'Test notification';
  @override
  String get testNotificationDesc => 'Send a notification now';
  @override
  String get testNotificationSent => 'Notification sent ✅';
  @override
  String get notificationsBlocked => 'Notifications blocked';
  @override
  String get notificationsBlockedMsg =>
      'Enable notifications for this app in your phone settings.';
  @override
  String get openSettings => 'Open settings';
  @override
  String get notificationsOnMsg => 'Notifications enabled';
  @override
  String get notificationsFailed => "Couldn't enable notifications";
  @override
  String get reminderChanged => 'Reminder time updated';
  @override
  String get reminderChangeFailed => "Couldn't change reminder time";
  @override
  String get aboutDescription =>
      'Learn German smartly with flashcards and spaced repetition.';
  @override
  String get backupReminder => 'Backup reminder';
  @override
  String get backupReminderDesc => 'Weekly reminder to export your data';
  @override
  String get backupReminderTitle => 'Time to back up 💾';
  @override
  String get backupReminderBody =>
      'Export a copy of your cards so you never lose them.';

  @override
  String get direction => 'Direction';
  @override
  String get directionNormal => 'German → translation';
  @override
  String get directionReverse => 'Translation → German';
  @override
  String get cramMode => 'Free review';
  @override
  String get cramModeDesc => 'Ratings don\'t affect scheduling';
  @override
  String get listen => 'Listen';
  @override
  String get practiceSpeaking => 'Speaking';
  @override
  String get repeatWord => 'Repeat the word';
  @override
  String get doYourBest => 'Do your best!';
  @override
  String get reveal => 'Reveal';
  @override
  String get micUnavailable => 'Speech recognition is not available on this device';
  @override
  String get practiceGenders => 'Genders';
  @override
  String get whichArticle => 'What is the correct definite article?';

  @override
  List<String> get motivationalQuotes => [
        'One new word a day beats staying still',
        'German is hard but not impossible',
        'Go slow but never stop',
        'A hero is someone who tries every day',
        'Schritt für Schritt — step by step',
        '5 minutes a day beats an hour once a week',
      ];
}

// ──────────────────────────────────────────
// German (Deutsch) — LTR
// ──────────────────────────────────────────
class _DeutschStrings implements AppStrings {
  const _DeutschStrings();

  @override
  String get home => 'Start';
  @override
  String get papers => 'Stapel';
  @override
  String get practice => 'Übung';
  @override
  String get stats => 'Statistik';
  @override
  String get settings => 'Einstellungen';

  @override
  String get onboardingSubtitle => 'Lerne Deutsch auf deine Weise';
  @override
  String get haveAccount => 'Überspringen und leer starten';
  @override
  String get continueReview => 'Weiter üben';
  @override
  String get onboardingLearnTitle => 'Karten & Konjugation';
  @override
  String get onboardingLearnSubtitle =>
      'Lerne deutsche Wörter und Verben klar und strukturiert';
  @override
  String get startWithDemo => 'Mit Beispieldaten starten';
  @override
  String get startEmpty => 'Leer starten';
  @override
  String get save => 'Speichern';
  @override
  String get cancel => 'Abbrechen';
  @override
  String get delete => 'Löschen';
  @override
  String get edit => 'Bearbeiten';
  @override
  String get add => 'Hinzufügen';
  @override
  String get addCard => 'Karte hinzufügen';
  @override
  String get confirm => 'Bestätigen';
  @override
  String get start => 'Starten';
  @override
  String get startReview => 'Wiederholung starten';
  @override
  String get letsStart => 'Los geht\'s!';
  @override
  String get continueAction => 'Weiter';
  @override
  String get finish => 'Fertig';
  @override
  String get retry => 'Nochmal';
  @override
  String get skip => 'Überspringen';
  @override
  String get next => 'Nächste';
  @override
  String get previous => 'Vorherige';
  @override
  String get ok => 'OK';
  @override
  String get yes => 'Ja';
  @override
  String get no => 'Nein';
  @override
  String get search => 'Suchen';
  @override
  String get back => 'Zurück';
  @override
  String get close => 'Schließen';
  @override
  String get goHome => 'Zur Startseite';
  @override
  String get comingSoon => 'Demnächst 🚀';
  @override
  String get all => 'Alle';
  @override
  String get searchHint => 'Stapel suchen...';

  @override
  String get hello => 'Hallo!';
  @override
  String get goodMorning => 'Guten Morgen';
  @override
  String get goodEvening => 'Guten Abend';
  @override
  String get welcomeBack => 'Willkommen zurück!';
  @override
  String greetingByTime() {
    final h = DateTime.now().hour;
    if (h < 12) return goodMorning;
    if (h < 18) return hello;
    return goodEvening;
  }

  @override
  String get card => 'Karte';
  @override
  String get cards => 'Karten';
  @override
  String get paper => 'Stapel';
  @override
  String get newPaper => 'Neuer Stapel';
  @override
  String get editPaper => 'Stapel bearbeiten';
  @override
  String get addPaper => 'Stapel hinzufügen';
  @override
  String get paperName => 'Name des Stapels';
  @override
  String get paperNameHint => 'z.B.: Woche 1 – Begrüßung';
  @override
  String get description => 'Kurze Beschreibung (optional)';
  @override
  String get chooseColor => 'Farbe wählen';
  @override
  String get chooseIcon => 'Symbol wählen';
  @override
  String get yourPapers => 'Deine Stapel';

  @override
  String get phrase => 'Satz';
  @override
  String get verb => 'Verb';
  @override
  String get word => 'Wort';
  @override
  String get noun => 'Nomen';
  @override
  String get preposition => 'Präposition';

  @override
  String get translation => 'Übersetzung';
  @override
  String get inGerman => 'Auf Deutsch';
  @override
  String get inNative => 'Auf Deutsch';
  @override
  String get example => 'Beispiel';
  @override
  String get exampleOptional => 'Beispiel (optional)';
  @override
  String get notes => 'Notizen';
  @override
  String get notesHint => 'Schreib, was dir hilft';
  @override
  String get tags => 'Tags';
  @override
  String get typeGermanHint => 'Deutschen Satz eingeben';
  @override
  String get typeNativeHint => 'Übersetzung eingeben';
  @override
  String get typePhraseHint => 'z.B.: Ich gehe ins Kino';

  @override
  String get article => 'Artikel';
  @override
  String get nounWord => 'Wort';
  @override
  String get nounWordHint => 'z.B.: Tisch';
  @override
  String get prepositionLabel => 'Präposition';
  @override
  String get prepositionHint => 'z.B.: mit';
  @override
  String get caseLabel => 'Kasus';
  @override
  String get verbInfinitivHint => 'z.B.: gehen';

  @override
  String get ratingAgain => 'Nochmal';
  @override
  String get ratingHard => 'Schwer';
  @override
  String get ratingGood => 'Gut';
  @override
  String get ratingEasy => 'Einfach';
  @override
  String get tapToFlip => 'Tippen zum Umdrehen';
  @override
  String get flipCard => 'Karte umdrehen';

  @override
  String get statusNew => 'Neu';
  @override
  String get statusLearning => 'In Bearbeitung';
  @override
  String get statusMastered => 'Gelernt';
  @override
  String get dueToday => 'Heute fällig';
  @override
  String get streak => 'Serie';
  @override
  String get dayStreak => 'Tage in Folge';
  @override
  String get bestStreak => 'Beste Serie';
  @override
  String get streakActiveMsg => 'Weiter so, du machst das super!';
  @override
  String get streakInactiveMsg => 'Fang heute an, deine Serie aufzubauen';

  @override
  String get noPapersYet => 'Noch keine Stapel';
  @override
  String get noPapersSubtitle => 'Erstelle einen Stapel und füge Wörter hinzu';
  @override
  String get noCardsYet => 'Dieser Stapel ist leer';
  @override
  String get noCardsSubtitle => 'Karten hinzufügen, um zu lernen';
  @override
  String get noCardsDue => 'Keine Karten für heute 🎉';
  @override
  String get noCardsDueSubtitle =>
      'Mach eine Pause oder füge neue Karten hinzu';
  @override
  String get noResults => 'Nichts gefunden';
  @override
  String get noActivityYet => 'Fange an zu lernen, um deine Aktivität zu sehen';

  @override
  String get deleteCardTitle => 'Diese Karte löschen?';
  @override
  String get deleteCardMsg => 'Dies kann nicht rückgängig gemacht werden';
  @override
  String get deletePaperTitle => 'Diesen Stapel löschen?';
  @override
  String get deletePaperMsg => 'Alle Karten in diesem Stapel werden gelöscht';
  @override
  String get unsavedTitle => 'Änderungen verwerfen?';
  @override
  String get unsavedMsg => 'Nicht gespeicherte Änderungen gehen verloren';
  @override
  String get areYouSure => 'Bist du sicher?';

  @override
  String get saved => 'Gespeichert ✅';
  @override
  String get cardAdded => 'Karte zum Stapel hinzugefügt';
  @override
  String get cardUpdated => 'Karte aktualisiert ✅';
  @override
  String get editCard => 'Karte bearbeiten';
  @override
  String get paperCreated => 'Stapel erstellt!';
  @override
  String get sessionComplete => 'Super! Sitzung abgeschlossen';
  @override
  String get wellDone => 'Gut gemacht! 🎉';

  @override
  String get genericError => 'Etwas ist schiefgelaufen, versuche es erneut';
  @override
  String get emptyField => 'Dieses Feld ist leer';
  @override
  String get fieldRequired => 'Bitte fülle dieses Feld aus';

  @override
  String get reviewed => 'Wiederholt';
  @override
  String get correct => 'Richtig';

  @override
  String get infinitiv => 'Infinitiv';
  @override
  String get verbType => 'Verbtyp';
  @override
  String get verbRegular => 'Regelmäßig';
  @override
  String get verbIrregular => 'Unregelmäßig';
  @override
  String get verbSeparable => 'Trennbar';
  @override
  String get verbReflexive => 'Reflexiv';
  @override
  String get auxiliary => 'Hilfsverb';
  @override
  String get stammformen => 'Stammformen';
  @override
  String get conjugations => 'Konjugationen';
  @override
  String get takesCase => 'Kasus';

  @override
  String get praesens => 'Präsens';
  @override
  String get praeteritum => 'Präteritum';
  @override
  String get perfekt => 'Perfekt';
  @override
  String get plusquamperfekt => 'Plusquamperfekt';
  @override
  String get futur1 => 'Futur I';
  @override
  String get imperativ => 'Imperativ';

  @override
  String get appearance => 'Darstellung';
  @override
  String get theme => 'Design';
  @override
  String get themeLight => 'Hell';
  @override
  String get themeDark => 'Dunkel';
  @override
  String get themeSystem => 'System';
  @override
  String get language => 'Sprache';
  @override
  String get studySettings => 'Lerneinstellungen';
  @override
  String get dailyNewCards => 'Neue Karten pro Tag';
  @override
  String get dailyReviews => 'Max. Wiederholungen pro Tag';
  @override
  String get notifications => 'Benachrichtigungen';
  @override
  String get reminderTime => 'Erinnerungszeit';
  @override
  String get data => 'Daten';
  @override
  String get exportData => 'Daten exportieren';
  @override
  String get importData => 'Daten importieren';
  @override
  String get about => 'Über die App';
  @override
  String get version => 'App-Version';
  @override
  String get madeIn => 'Mit ❤️ in Tunesien gemacht';
  @override
  String get madeBy => 'Erstellt von MedAdemBHA';
  @override
  String get defaultUsername => 'Wortschatz-Nutzer';
  @override
  String get defaultUserBio => 'Deutsch lernen!';

  @override
  String get totalCards => 'Karten gesamt';
  @override
  String get mastered => 'Gelernt';
  @override
  String get learning => 'In Bearbeitung';
  @override
  String get dailyReviewsLabel => 'Tägliche Wiederholungen';
  @override
  String get yourProgress => 'Dein Fortschritt';
  @override
  String get difficultCards => 'Schwierige Karten';
  @override
  String get difficultCardsSubtitle => 'Karten, die du immer wieder vergisst';
  @override
  String get yourCards => 'Deine Karten';

  @override
  String get chooseMode => 'Wie möchtest du heute üben?';
  @override
  String get chooseModeDesc => 'Wähle deinen Modus';
  @override
  String get practiceCards => 'Karteikarten';
  @override
  String get practiceCardsDesc => 'Karten umdrehen und merken';
  @override
  String get practiceTyping => 'Schreiben';
  @override
  String get practiceTypingDesc => 'Übersetzung eintippen';
  @override
  String get practiceCloze => 'Lückentext';
  @override
  String get practiceClozeDesc => 'Fehlende Wörter ergänzen';
  @override
  String get practiceVerbDrill => 'Verbübung';
  @override
  String get practiceVerbDrillDesc => 'Verben schnell konjugieren';
  @override
  String get practiceMixedReview => 'Gemischte Wiederholung';
  @override
  String get practiceMixedReviewDesc => 'Karten aus allen Stapeln wiederholen';
  @override
  String get practicePhrases => 'Sätze';
  @override
  String get practicePhrasesDesc => 'Sätze mit Karten oder Lücken üben';
  @override
  String get practiceVocabulary => 'Wortschatz';
  @override
  String get practiceVocabularyDesc => 'Übersetzung der Wörter eintippen';
  @override
  String get practiceVerbsConjugation => 'Verben & Konjugation';
  @override
  String get practiceVerbsConjugationDesc => 'Die Konjugationstabelle ausfüllen';
  @override
  String get chooseExercise => 'Übung wählen';
  @override
  String get activity => 'Aktivität';
  @override
  String get reviewAllDifficult => 'Alle schwierigen wiederholen';
  @override
  String get missedLabel => 'Mal vergessen';
  @override
  String get seeAll => 'Alle anzeigen';
  @override
  String get deckCarousel => 'Deine Stapel';

  @override
  String get markCorrect => 'Ich hatte recht ↩';
  @override
  String get sessionHistory => 'Sitzungsverlauf';
  @override
  String get noSessionsYet => 'Noch keine Sitzungen';
  @override
  String get seeHistory => 'Alle anzeigen';
  @override
  String get duration => 'Dauer';
  @override
  String get sessionScore => 'Ergebnis';

  @override
  String get configureSession => 'Sitzung konfigurieren';
  @override
  String get allDecks => 'Alle Stapel';
  @override
  String get sessionSize => 'Karten pro Sitzung';
  @override
  String get startSession => 'Starten';
  @override
  String get presetFocusNew => 'Neue Karten';
  @override
  String get presetBalanced => 'Ausgewogen';
  @override
  String get presetRevision => 'Wiederholung';
  @override
  String get presetMastered => 'Tiefenübung';
  @override
  String get presetFocusNewDesc => '60% neu + 10% gemeistert';
  @override
  String get presetBalancedDesc => '30% neu + 20% gemeistert';
  @override
  String get presetRevisionDesc => '10% neu + 35% gemeistert';
  @override
  String get presetMasteredDesc => '0% neu + 70% gemeistert';

  @override
  String get resetData => 'Daten zurücksetzen';
  @override
  String get resetDataDesc => 'Alles löschen und leer starten';
  @override
  String get resetDataConfirm =>
      'Dies löscht alle Stapel, Karten und Fortschritte dauerhaft. Die App wird leer sein. Fortfahren?';
  @override
  String get resetDone => 'Alle Daten gelöscht ✅';
  @override
  String get resetFailed => 'Zurücksetzen fehlgeschlagen';
  @override
  String get exportFailed => 'Export fehlgeschlagen';
  @override
  String get importDone => 'Importiert ✅';
  @override
  String get importInvalidFile => 'Ungültige Datei';
  @override
  String get importFailed => 'Import fehlgeschlagen';
  @override
  String get testNotification => 'Test-Benachrichtigung';
  @override
  String get testNotificationDesc => 'Jetzt eine Benachrichtigung senden';
  @override
  String get testNotificationSent => 'Benachrichtigung gesendet ✅';
  @override
  String get notificationsBlocked => 'Benachrichtigungen blockiert';
  @override
  String get notificationsBlockedMsg =>
      'Aktiviere Benachrichtigungen für diese App in den Telefoneinstellungen.';
  @override
  String get openSettings => 'Einstellungen öffnen';
  @override
  String get notificationsOnMsg => 'Benachrichtigungen aktiviert';
  @override
  String get notificationsFailed =>
      'Benachrichtigungen konnten nicht aktiviert werden';
  @override
  String get reminderChanged => 'Erinnerungszeit aktualisiert';
  @override
  String get reminderChangeFailed =>
      'Erinnerungszeit konnte nicht geändert werden';
  @override
  String get aboutDescription =>
      'Lerne Deutsch clever mit Karteikarten und verteilter Wiederholung.';
  @override
  String get backupReminder => 'Backup-Erinnerung';
  @override
  String get backupReminderDesc =>
      'Wöchentliche Erinnerung, deine Daten zu exportieren';
  @override
  String get backupReminderTitle => 'Zeit für ein Backup 💾';
  @override
  String get backupReminderBody =>
      'Exportiere eine Kopie deiner Karten, damit nichts verloren geht.';

  @override
  String get direction => 'Richtung';
  @override
  String get directionNormal => 'Deutsch → Übersetzung';
  @override
  String get directionReverse => 'Übersetzung → Deutsch';
  @override
  String get cramMode => 'Freies Üben';
  @override
  String get cramModeDesc => 'Bewertungen ändern den Lernplan nicht';
  @override
  String get listen => 'Anhören';
  @override
  String get practiceSpeaking => 'Sprechen';
  @override
  String get repeatWord => 'Sprich das Wort nach';
  @override
  String get doYourBest => 'Gib dein Bestes!';
  @override
  String get reveal => 'Aufdecken';
  @override
  String get micUnavailable => 'Spracherkennung ist auf diesem Gerät nicht verfügbar';
  @override
  String get practiceGenders => 'Artikel';
  @override
  String get whichArticle => 'Wie lautet der richtige Artikel?';

  @override
  List<String> get motivationalQuotes => [
        'Ein neues Wort pro Tag ist besser als nichts',
        'Deutsch ist schwer, aber nicht unmöglich',
        'Schritt für Schritt — Hauptsache nicht aufhören',
        'Ein Held ist, wer jeden Tag versucht',
        'Schritt für Schritt zum Ziel',
        '5 Minuten täglich schlagen eine Stunde pro Woche',
      ];
}

// ──────────────────────────────────────────
// InheritedWidget scope — inject into app
// ──────────────────────────────────────────
class AppStringsScope extends InheritedWidget {
  final AppStrings strings;

  const AppStringsScope({
    super.key,
    required this.strings,
    required super.child,
  });

  static AppStrings of(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<AppStringsScope>();
    assert(scope != null, 'AppStringsScope not found in widget tree');
    return scope!.strings;
  }

  @override
  bool updateShouldNotify(AppStringsScope old) =>
      strings.runtimeType != old.strings.runtimeType;
}

// ──────────────────────────────────────────
// BuildContext extension for convenient access
// ──────────────────────────────────────────
extension AppStringsX on BuildContext {
  AppStrings get strings => AppStringsScope.of(this);
}
