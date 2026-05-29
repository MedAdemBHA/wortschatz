/// All app text in Tunisian Arabic (Derja)
/// الكل بالدارجة التونسية
class DerjaStrings {
  // ============ Navigation ============
  static const String home = 'الرئيسية';
  static const String papers = 'الأوراق';
  static const String practice = 'تمرين';
  static const String stats = 'الإحصائيات';
  static const String settings = 'الإعدادات';

  // ============ Actions ============
  static const String save = 'إحفظ';
  static const String cancel = 'بطّل';
  static const String delete = 'إمسح';
  static const String edit = 'بدّل';
  static const String add = 'زيد';
  static const String confirm = 'تأكيد';
  static const String start = 'إبدا';
  static const String startReview = 'إبدا المراجعة';
  static const String letsStart = 'يا الله نبداو';
  static const String continueAction = 'كمّل';
  static const String finish = 'سالينا';
  static const String skip = 'تجاوز';
  static const String next = 'اللي بعدو';
  static const String previous = 'اللي قبلو';
  static const String ok = 'باهي';
  static const String yes = 'إيه';
  static const String no = 'لا';
  static const String search = 'لوّج';
  static const String back = 'إرجع';
  static const String close = 'سكّر';

  // ============ Greetings ============
  static const String hello = 'أهلا بيك';
  static const String goodMorning = 'صباح الخير';
  static const String goodEvening = 'مسا الخير';
  static const String welcomeBack = 'مرحبا بيك مرة أخرى';

  // ============ Cards ============
  static const String card = 'بطاقة';
  static const String cards = 'بطاقات';
  static const String paper = 'ورقة';
  static const String newPaper = 'ورقة جديدة';
  static const String addPaper = 'زيد ورقة';
  static const String paperName = 'إسم الورقة';
  static const String paperNameHint = 'مثلا: ورقة 1 - 17 ماي';
  static const String description = 'وصف صغير (اختياري)';

  static const String phrase = 'جملة';
  static const String verb = 'فعل';
  static const String word = 'كلمة';
  static const String noun = 'إسم';
  static const String preposition = 'حرف جر';

  static const String translation = 'الترجمة';
  static const String inGerman = 'بالألماني';
  static const String inDerja = 'بالدارجة';
  static const String example = 'مثال';
  static const String exampleOptional = 'مثال (اختياري)';
  static const String notes = 'ملاحظات';
  static const String notesHint = 'اكتب أي حاجة تساعدك تتفكر';
  static const String tags = 'أوسمة';

  // ============ Form placeholders ============
  static const String typeGermanHint = 'اكتب الجملة بالألماني';
  static const String typeDerjaHint = 'اكتب الترجمة بالدارجة';
  static const String typePhraseHint = 'مثلا: Ich gehe ins Kino';

  // ============ SRS Rating buttons ============
  static const String ratingAgain = 'نسيتها';
  static const String ratingHard = 'صعيبة';
  static const String ratingGood = 'مليحة';
  static const String ratingEasy = 'ساهلة برشا';

  // ============ Status ============
  static const String statusNew = 'جديدة';
  static const String statusLearning = 'نقراها';
  static const String statusMastered = 'حفظتها';
  static const String dueToday = 'لازمك تراجعها اليوم';
  static const String streak = 'السلسلة';
  static const String dayStreak = 'يوم متواصل';
  static const String bestStreak = 'أحسن سلسلة';

  // ============ Empty states ============
  static const String noPapersYet = 'مازلت ما عندكش حتى ورقة';
  static const String noPapersSubtitle =
      'إبدا بإضافة ورقة جديدة وحط فيها الجمل والكلمات اللي تحب تحفظهم';
  static const String noCardsYet = 'الورقة هاذي خاوية';
  static const String noCardsSubtitle = 'زيد بطاقات جديدة باش تبدا تراجع';
  static const String noCardsDue = 'ما عندكش بطاقات لازمك تراجعها اليوم 🎉';
  static const String noCardsDueSubtitle = 'إرتاح ولا زيد بطاقات جديدة';
  static const String noResults = 'ما لقيتش حتى حاجة';

  // ============ Confirmations ============
  static const String deleteCardTitle = 'تحب تمسح البطاقة هاذي؟';
  static const String deleteCardMsg = 'إذا مسحتها ما تنجمش ترجّعها';
  static const String deletePaperTitle = 'تحب تمسح الورقة كاملة؟';
  static const String deletePaperMsg = 'بطاقاتها الكل بش تتمسح';
  static const String unsavedTitle = 'تحب تخرج بلا ما تحفظ؟';
  static const String unsavedMsg = 'التبديلات اللي عملتها بش تضيع';
  static const String areYouSure = 'متأكد؟';

  // ============ Success messages ============
  static const String saved = 'تحفظت ✅';
  static const String cardAdded = 'زيدت البطاقة في الورقة';
  static const String paperCreated = 'الورقة جاهزة!';
  static const String sessionComplete = 'برافو عليك! كمّلت المراجعة';
  static const String wellDone = 'برافو عليك يا بطل! 🎉';

  // ============ Errors ============
  static const String genericError = 'صار مشكل، عاود جرّب';
  static const String emptyField = 'هاذا المكان فارغ، لازمك تعمرو';
  static const String fieldRequired = 'لازمك تعمر هاذا';

  // ============ Onboarding ============
  static const String onboarding1Title = 'أهلا بيك في Wortschatz';
  static const String onboarding1Subtitle =
      'التطبيق اللي يعاونك تتعلّم الألماني على طريقتك';
  static const String onboarding2Title = 'نظّم دروسك في أوراق';
  static const String onboarding2Subtitle =
      'كل ورقة فيها الجمل والكلمات والأفعال اللي تحب تحفظهم';
  static const String onboarding3Title = 'راجع بطاقاتك كل يوم';
  static const String onboarding3Subtitle =
      'التطبيق يعرّفك آش لازمك تراجع وأمتى، باش ما تنساش';

  // ============ Verb specific ============
  static const String infinitiv = 'Infinitiv';
  static const String verbType = 'نوع الفعل';
  static const String verbRegular = 'عادي';
  static const String verbIrregular = 'شاذ';
  static const String verbSeparable = 'منفصل';
  static const String verbReflexive = 'انعكاسي';
  static const String auxiliary = 'الفعل المساعد';
  static const String stammformen = 'الصيغ الأساسية';
  static const String conjugations = 'التصريفات';
  static const String takesCase = 'تتبع حالة';

  // Tenses
  static const String praesens = 'Präsens (المضارع)';
  static const String praeteritum = 'Präteritum (الماضي)';
  static const String perfekt = 'Perfekt (الماضي التام)';
  static const String plusquamperfekt = 'Plusquamperfekt';
  static const String futur1 = 'Futur I (المستقبل)';
  static const String imperativ = 'Imperativ (الأمر)';

  // ============ Settings ============
  static const String appearance = 'المظهر';
  static const String theme = 'السمة';
  static const String themeLight = 'فاتح';
  static const String themeDark = 'مظلم';
  static const String themeSystem = 'حسب النظام';
  static const String language = 'اللغة';
  static const String studySettings = 'إعدادات الدراسة';
  static const String dailyNewCards = 'بطاقات جديدة في النهار';
  static const String dailyReviews = 'أقصى عدد للمراجعة';
  static const String notifications = 'التنبيهات';
  static const String reminderTime = 'وقت التذكير';
  static const String data = 'البيانات';
  static const String exportData = 'صدّر بياناتك';
  static const String importData = 'إستورد بيانات';
  static const String about = 'على التطبيق';
  static const String version = 'إصدار التطبيق';
  static const String madeIn = 'صنع بـ ❤️ في تونس';

  // ============ Stats ============
  static const String totalCards = 'البطاقات في الكل';
  static const String mastered = 'حفظتهم مليح';
  static const String learning = 'نقراهم';
  static const String dailyReviewsLabel = 'مراجعاتك اليومية';
  static const String yourProgress = 'شوف كيفاش تتقدم';
  static const String difficultCards = 'البطاقات الصعيبة عليك';
  static const String difficultCardsSubtitle =
      'البطاقات اللي تنساهم برشا، رجّع راجعها';

  // ============ Practice ============
  static const String chooseMode = 'إختار كيفاش تحب تتمرّن اليوم';
  static const String practiceCards = 'البطاقات';
  static const String practiceCardsDesc = 'إقلب البطاقات وتذكر';
  static const String practiceTyping = 'الكتابة';
  static const String practiceTypingDesc = 'إكتب الترجمة بيدك';
  static const String practiceCloze = 'الفراغات';
  static const String practiceClozeDesc = 'إملا الكلمات الناقصة';
  static const String practiceVerbDrill = 'تحدي الأفعال';
  static const String practiceVerbDrillDesc = 'صرّف الأفعال بسرعة';
  static const String flipCard = 'إقلب البطاقة';

  // ============ Motivational ============
  static const List<String> motivationalQuotes = [
    'كل يوم كلمة جديدة، أحسن من قاعد',
    'الألماني صعيب بس مش مستحيل',
    'روح بشويا بشويا، أهم حاجة ما تتوقفش',
    'البطل اللي يحاول كل يوم',
    'Schritt für Schritt = خطوة بخطوة',
    '5 دقائق في النهار، خير من ساعة في الجمعة',
  ];

  static String greetingByTime() {
    final hour = DateTime.now().hour;
    if (hour < 12) return goodMorning;
    if (hour < 18) return hello;
    return goodEvening;
  }
}
