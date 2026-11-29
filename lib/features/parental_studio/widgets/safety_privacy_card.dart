import 'package:flutter/material.dart' hide Text;
import 'package:haneen_kids_vod/core/regional/dialect_text.dart';
import 'package:haneen_kids_vod/haneen_kids_exports.dart';
import 'package:haneen_kids_vod/core/security/local_credential_security_service.dart';

const String kPrivacyPolicyDate = '2026-11-28';

/// Shown at the top of the parent "account settings" tab:
///  - a warning while the parent PIN is still the factory default 123456
///  - a button that opens the in-app privacy policy
class SafetyPrivacyCard extends StatefulWidget {
  final AppStateManager appState;
  final bool showPinWarning;
  final bool showPrivacyButton;
  const SafetyPrivacyCard({
    super.key,
    required this.appState,
    this.showPinWarning = true,
    this.showPrivacyButton = true,
  });

  @override
  State<SafetyPrivacyCard> createState() => _SafetyPrivacyCardState();
}

class _SafetyPrivacyCardState extends State<SafetyPrivacyCard> {
  bool _usesDefaultPin = false;

  @override
  void initState() {
    super.initState();
    _usesDefaultPin = _checkDefaultPin();
  }

  /// Checks without counting a failed attempt (verifyParentalPin would
  /// count one and could lock the gate).
  bool _checkDefaultPin() {
    final acc = widget.appState.currentAccount;
    if (acc == null) return false;
    try {
      return LocalCredentialSecurityService.verifySecret(
        inputSecret: '123456',
        storedHashOrLegacy: acc.pinHash,
        fallbackSalt: acc.pinSalt,
        accountEmail: acc.emailOrPhone,
      );
    } catch (_) {
      return false;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (widget.showPinWarning && _usesDefaultPin)
          Container(
            margin: EdgeInsets.only(bottom: 12),
            padding: EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: Color(0xFF7C2D12),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: Color(0xFFF59E0B), width: 1.5),
            ),
            child: Row(
              children: [
                Icon(Icons.warning_amber_rounded, color: Color(0xFFF59E0B)),
                SizedBox(width: 10),
                Expanded(
                  child: Text(
                    'الرمز السري للوالدين ما زال هو الرمز الافتراضي 123456، '
                    'ويسهل على الطفل تخمينه. غيّره من خانة «الرمز السري» أدناه.',
                    style: TextStyle(color: Colors.white, fontSize: 13),
                  ),
                ),
              ],
            ),
          ),
        if (widget.showPrivacyButton)
        OutlinedButton.icon(
          onPressed: () => Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => PrivacyPolicyScreen()),
          ),
          icon: Icon(Icons.privacy_tip_outlined),
          label: Text('سياسة الخصوصية وحماية بيانات الأطفال'),
        ),
        SizedBox(height: 14),
      ],
    );
  }
}

/// Plain Arabic privacy policy, written from what the app actually does.
/// DRAFT: have it reviewed before publishing, and keep it in sync with the
/// Play Console "Data safety" form.
class PrivacyPolicyScreen extends StatelessWidget {
  PrivacyPolicyScreen({super.key});

  static List<List<String>> sections = [
    [
      'من نحن',
      'حنين كيدز تطبيق تعليمي للأطفال. هذه السياسة تشرح ما نحفظه وما لا نحفظه. التطبيق موجّه للأطفال، والوالدان هما المسؤولان عن الحساب.',
    ],
    [
      'ما البيانات التي نحفظها',
      '• بيانات حساب ولي الأمر: الاسم، والبريد أو رقم الهاتف، وكلمة المرور والرمز السري '
          '(تُحفظ مشفّرة بصيغة هاش، ولا تُحفظ كنص ظاهر).\n'
          '• ملف الطفل: الاسم أو اللقب، والعمر، والصورة الرمزية، والنجوم والمستوى '
          'والدروس والألعاب المنجزة والمفردات التي تدرب عليها.\n'
          '• وقت الاستخدام اليومي وسجل النشاط ليراه ولي الأمر فقط.\n'
          'كل ده بيتحفظ على جهازك. مفيش سيرفر بتاعنا بياخد نسخة منه. الحاجات الوحيدة اللي '
          'بتخرج من الجهاز هي النسخة الاحتياطية على حساب جوجل بتاع ولي الأمر، وتنبيهات البريد '
          'لو ولي الأمر فعّلها بنفسه.',
    ],
    [
      'النسخة الاحتياطية على جوجل',
      'الدخول بحساب جوجل مطلوب مرة واحدة عند أول تشغيل، ومن جهة ولي الأمر فقط، '
          'وبيُستخدم لغرض واحد: حفظ نسخة احتياطية من بيانات الأسرة.\n'
          'النسخة بتشمل حساب ولي الأمر وملفات الأطفال: الاسم أو اللقب، والعمر، والنجوم، '
          'والتقدم والدروس والألعاب المنجزة، والإعدادات.\n'
          'بتتحفظ في مساحة التطبيق الخاصة جوه Google Drive بتاع حساب ولي الأمر نفسه، '
          'وبتتحدّث لوحدها بعد ما تقدم الطفل يتغيّر، من غير رسائل ولا إعلانات. '
          'ولو ولي الأمر دخل بنفس الحساب على موبايل جديد، التطبيق بيرجّع الأسرة من النسخة دي.\n'
          'إحنا مش عندنا سيرفر، ولا بنشوف النسخة دي ولا بنحفظها عندنا. الحساب المربوط بالأسرة '
          'بس هو اللي بياخد النسخة؛ ولو الجهاز داخل بحساب جوجل تاني، التطبيق بيرفض يرفع أو يستعيد.\n'
          'لحذف النسخة: إعدادات Google Drive > إدارة بيانات التطبيقات. '
          'ولفصل الحساب: اضغط مطول على كارت «نسخة احتياطية على جوجل» في بوابة الوالدين.',
    ],
    [
      'الصوت والميكروفون',
      'الميكروفون يُستخدم فقط عندما يسجّل ولي الأمر صوته (صوت الأب أو الأم). '
          'التسجيل يُحفظ في مجلد التطبيق الخاص على الجهاز ولا يُرفع ولا يُشارك. '
          'التطبيق لا يسجّل صوت الطفل.',
    ],
    [
      'الأصوات المنطوقة',
      'معظم أصوات حنين مدمجة داخل التطبيق ولا تحتاج تحميلًا. التطبيق نفسه يحتاج إنترنت للتحقق من الاشتراك. كل الكلام يأتي من تسجيلات داخل التطبيق، ولا يُرسل أي نص أو اسم للطفل إلى أي خدمة صوت عبر الإنترنت.',
    ],
    [
      'ما لا نفعله',
      '• لا إعلانات ولا تتبع إعلاني.\n'
          '• لا نبيع بيانات الأطفال ولا نشاركها لأغراض تسويقية.\n'
          '• لا خادم تابع لنا بيستقبل بيانات الأسرة.\n'
          '• لا روابط خارجية يمكن للطفل فتحها من داخل التطبيق.\n'
          '• لا نطلب من الطفل بيانات شخصية غير الاسم أو اللقب والعمر.',
    ],
    [
      'تنبيهات البريد لولي الأمر',
      'إذا فعّل ولي الأمر تنبيهات البريد، تُرسل ملخصات عن تقدم الطفل إلى بريد ولي الأمر.',
    ],
    [
      'التحكم والحذف',
      'يستطيع ولي الأمر في أي وقت: تغيير الرمز السري، وتعطيل الميكروفون، '
          'وفصل حساب جوجل (بالضغط المطول على كارت «نسخة احتياطية على جوجل»)، '
          'وحذف حساب ولي الأمر وبيانات الأطفال نهائياً من «إعدادات الحساب» داخل بوابة الوالدين.',
    ],
    [
      'التواصل',
      'لأي سؤال أو طلب حذف بيانات، استخدم زر «إرسال ملاحظة أو شكوى» في صفحة الدعم والتقييم.',
    ],
  ];

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        appBar: AppBar(title: Text('سياسة الخصوصية')),
        body: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            Text('آخر تحديث: ${kPrivacyPolicyDate}',
                style: const TextStyle(fontSize: 12, color: Colors.grey)),
            const SizedBox(height: 12),
            for (final s in sections) ...[
              Text(s[0],
                  style: const TextStyle(
                      fontSize: 17, fontWeight: FontWeight.w800)),
              const SizedBox(height: 6),
              Text(s[1], style: const TextStyle(fontSize: 14, height: 1.6)),
              const SizedBox(height: 18),
            ],
          ],
        ),
      ),
    );
  }
}
