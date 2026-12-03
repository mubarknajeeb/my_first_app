/// Centralized metadata, version info, changelog, and developer contact details.
abstract final class AppInfo {
  static const String appName = 'مدير المهام';
  static const String appEnglishName = 'Task Manager';
  static const String version = '2.1.0';
  static const String buildNumber = '3';
  static const String tagline =
      'تطبيق عربي عصري لإدارة المهام اليومية، الخطوات الفرعية، ومؤقت التركيز بواجهة سلسة تدعم الوضعين النهاري والليلي.';

  static const String developerName = 'م. مبارك نجيب الخولاني';
  static const String developerRole = 'مطور تطبيقات Flutter & Android';
  static const String developerBio =
      'أبني تطبيقات عملية سريعة ومصممة بعناية لتجربة مستخدم عربية أنيقة.';

  static const String email = 'mubarkalkhawlani@gmail.com';
  static const String githubHandle = 'github.com/mubarknajeeb';
  static const String githubUrl = 'https://github.com/mubarknajeeb';
  static const String telegramHandle = '@m5i12';
  static const String telegramUrl = 'https://t.me/m5i12';
  static const String whatsappDisplay = '+967 770 627 983';
  static const String whatsappUrl = 'https://wa.me/967770627983';

  static const List<({String title, String description})> features = [
    (
      title: 'تنظيم ذكي وتصنيفات مرنة',
      description: 'تصنيفات أساسية ومخصصة مع أولويات، تثبيت، وبحث فوري.',
    ),
    (
      title: 'الخطوات الفرعية والتكرار التلقائي',
      description: 'قسّم مهامك لخطوات متتابعة وجدول التكرار يومياً أو أسبوعياً أو شهرياً.',
    ),
    (
      title: 'مؤقت التركيز (بومودورو)',
      description: 'جلسات تركيز مدمجة مع تتبع إجمالي الدقائق والجلسات المنجزة.',
    ),
    (
      title: 'التذكيرات والنسخ الاحتياطي',
      description: 'تنبيهات محلية للمواعيد وتصدير/استيراد JSON وملخصات نصية.',
    ),
    (
      title: 'تخصيص كامل من الإعدادات',
      description: 'تحكم بألوان السمة، العرض المدمج، الترتيب الافتراضي، وتأكيد الحذف.',
    ),
  ];

  static const List<String> changelogV21 = [
    'تصميم أيقونة جديدة مخصصة للتطبيق عبر جميع المنصات.',
    'إضافة شاشة الإعدادات الكاملة مع تخصيص ألوان السمة والوضع المدمج.',
    'إضافة شاشتي "حول التطبيق" و"تواصل معي" مع نموذج اقتراحات سريع.',
    'قوالب مهام جاهزة داخل نموذج الإنشاء ونسخ المهام بضغطة واحدة.',
    'تتبع جلسات ودقائق التركيز في الإحصائيات وتصدير ملخص نصي.',
  ];
}
