import 'package:flutter/material.dart';

void main() {
  runApp(const WasilApp());
}

class WasilApp extends StatelessWidget {
  const WasilApp({super.key});

  @override
  Widget build(BuildContext context) {
    const navy = Color(0xFF10234F);
    const blue = Color(0xFF1687B8);

    return MaterialApp(
      title: 'واصل',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: blue,
          primary: navy,
          secondary: blue,
          surface: const Color(0xFFF7F9FC),
        ),
        fontFamily: 'Arial',
        scaffoldBackgroundColor: const Color(0xFFF7F9FC),
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: Colors.white,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: const BorderSide(color: Color(0xFFD8E0EA)),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: const BorderSide(color: Color(0xFFD8E0EA)),
          ),
        ),
      ),
      builder: (context, child) => Directionality(
        textDirection: TextDirection.rtl,
        child: child ?? const SizedBox.shrink(),
      ),
      home: const WelcomeScreen(),
    );
  }
}

class WelcomeScreen extends StatelessWidget {
  const WelcomeScreen({super.key});

  static const welcomeText =
      'يرحب الصندوق الاجتماعي للتنمية باستقبال الشكاوى والبلاغات والملاحظات والمقترحات المقدمة من قبل المستفيدين من المشاريع والأنشطة والخدمات التي يقدمها الصندوق، ولضمان سرعة متابعة الشكوى واتخاذ الإجراءات المناسبة بشأنها، يُرجى عند تقديمها الالتزام بما يلي:';

  @override
  Widget build(BuildContext context) {
    const navy = Color(0xFF10234F);
    const blue = Color(0xFF1687B8);

    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(22, 20, 22, 28),
          children: [
            const SizedBox(height: 10),
            Center(
              child: Column(
                children: [
                  Container(
                    width: 88,
                    height: 88,
                    decoration: BoxDecoration(
                      color: navy,
                      borderRadius: BorderRadius.circular(18),
                    ),
                    alignment: Alignment.center,
                    child: const Text(
                      'SFD',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 27,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 2,
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                  const Text(
                    'الصندوق الاجتماعي للتنمية',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: navy,
                      fontSize: 20,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 4),
                  const Text(
                    'Social Fund for Development',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: Color(0xFF526078), fontSize: 12),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 28),
            const Text(
              'مرحباً بك في واصل',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: navy,
                fontSize: 25,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 14),
            Container(
              padding: const EdgeInsets.all(17),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: const Color(0xFFE1E7EF)),
              ),
              child: const Text(
                welcomeText,
                textAlign: TextAlign.justify,
                style: TextStyle(
                  color: Color(0xFF273449),
                  fontSize: 14,
                  height: 1.8,
                ),
              ),
            ),
            const SizedBox(height: 14),
            const _GuidanceItem(
              text: 'كتابة اسم مقدم الشكوى ورقم الهاتف وصفته.',
            ),
            const _GuidanceItem(
              text: 'ذكر اسم المشروع كاملاً وتحديد المديرية والعزلة والقرية/الحي.',
            ),
            const _GuidanceItem(
              text: 'كتابة المعلومات بوضوح ودقة وتحديد.',
            ),
            const _GuidanceItem(
              text: 'تصوير المستند بوضوح وإرفاقه مع الشكوى أو البلاغ.',
            ),
            const _GuidanceItem(
              text: 'سيتم التعامل مع الشكاوى والبلاغات بمنتهى السرية والشفافية.',
            ),
            const SizedBox(height: 22),
            FilledButton(
              onPressed: () => Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => const StartScreen(),
                ),
              ),
              style: FilledButton.styleFrom(
                backgroundColor: blue,
                minimumSize: const Size.fromHeight(54),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(15),
                ),
              ),
              child: const Text(
                'ابدأ الآن',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
            ),
            const SizedBox(height: 10),
            const Text(
              'يتطلب استخدام التطبيق اتصالاً بالإنترنت.',
              textAlign: TextAlign.center,
              style: TextStyle(color: Color(0xFF68758A), fontSize: 12),
            ),
          ],
        ),
      ),
    );
  }
}

class _GuidanceItem extends StatelessWidget {
  const _GuidanceItem({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Padding(
            padding: EdgeInsets.only(top: 5),
            child: Icon(Icons.check_circle, color: Color(0xFF1687B8), size: 17),
          ),
          const SizedBox(width: 9),
          Expanded(
            child: Text(
              text,
              style: const TextStyle(
                color: Color(0xFF273449),
                fontSize: 13,
                height: 1.6,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class StartScreen extends StatelessWidget {
  const StartScreen({super.key});

  @override
  Widget build(BuildContext context) {
    const navy = Color(0xFF10234F);
    return Scaffold(
      appBar: AppBar(
        title: const Text('واصل'),
        backgroundColor: Colors.white,
        foregroundColor: navy,
      ),
      body: Padding(
        padding: const EdgeInsets.all(22),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text(
              'كيف يمكننا مساعدتك؟',
              style: TextStyle(
                color: navy,
                fontSize: 23,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'اختر الخدمة التي تريد تنفيذها.',
              style: TextStyle(color: Color(0xFF68758A)),
            ),
            const SizedBox(height: 22),
            _ActionCard(
              icon: Icons.add_comment_outlined,
              title: 'تقديم عملية جديدة',
              subtitle: 'شكوى أو بلاغ أو طلب أو استفسار أو مقترح أو إطراء',
              onTap: () => _showNotReady(context),
            ),
            const SizedBox(height: 12),
            _ActionCard(
              icon: Icons.track_changes_outlined,
              title: 'متابعة عملية سابقة',
              subtitle: 'الاستعلام عن حالة عملية باستخدام رقمها المرجعي',
              onTap: () => _showNotReady(context),
            ),
          ],
        ),
      ),
    );
  }

  void _showNotReady(BuildContext context) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('هذه الوظيفة ضمن مراحل التطوير التالية.'),
      ),
    );
  }
}

class _ActionCard extends StatelessWidget {
  const _ActionCard({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Card(
      color: Colors.white,
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(17),
        side: const BorderSide(color: Color(0xFFE1E7EF)),
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 17, vertical: 12),
        leading: CircleAvatar(
          backgroundColor: const Color(0xFFEAF5FA),
          child: Icon(icon, color: const Color(0xFF1687B8)),
        ),
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
        subtitle: Padding(
          padding: const EdgeInsets.only(top: 5),
          child: Text(subtitle),
        ),
        trailing: const Icon(Icons.chevron_left),
        onTap: onTap,
      ),
    );
  }
}
