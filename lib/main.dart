import 'package:flutter/material.dart';

void main() {
  runApp(const FreeEditApp());
}

class FreeEditApp extends StatelessWidget {
  const FreeEditApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'مونتاج برو المجاني',
      debugShowCheckedModeBanner: false,
      theme: ThemeData.dark().copyWith(
        scaffoldBackgroundColor: const Color(0xFF0F111A),
        primaryColor: const Color(0xFF6C63FF),
        cardColor: const Color(0xFF1A1D2D),
      ),
      home: const Directionality(
        textDirection: TextDirection.rtl,
        child: HomeScreen(),
      ),
    );
  }
}

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  final List<Map<String, dynamic>> tools = const [
    {
      'title': 'قص السكتات تلقائياً',
      'desc': 'حذف فترات الصمت من الفيديو بضغطة واحدة',
      'icon': Icons.content_cut,
      'color': Color(0xFF6C63FF),
    },
    {
      'title': 'تسريع الفيديو (Speed Ramp)',
      'desc': 'التحكم في سرعة المقاطع بسلاسة',
      'icon': Icons.speed,
      'color': Color(0xFFFF6584),
    },
    {
      'title': 'كابشن تلقائي مجاني',
      'desc': 'تحويل الكلام في الفيديو إلى نص مكتوب',
      'icon': Icons.subtitles,
      'color': Color(0xFF43E97B),
    },
    {
      'title': 'إزالة الكروما',
      'desc': 'حذف الخلفية الخضراء من الفيديو',
      'icon': Icons.layers_clear,
      'color': Color(0xFF38F9D7),
    },
    {
      'title': 'تأثير فلاش وصوت',
      'desc': 'إضافة وميض بصري وصوتي في لحظة محددة',
      'icon': Icons.flash_on,
      'color': Color(0xFFFA709A),
    },
    {
      'title': 'قص مقاطع ريلز',
      'desc': 'تحويل الفيديو الطويل إلى مقاطع قصيرة',
      'icon': Icons.movie_filter,
      'color': Color(0xFFFEE140),
    },
  ];

  void _onToolPressed(BuildContext context, String toolName) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          'تم اختيار أداة: $toolName - سنربطها بالمعالجة في الخطوة القادمة',
          style: const TextStyle(fontSize: 16),
        ),
        duration: const Duration(seconds: 3),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'مونتاج برو (مجاني بالكامل)',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
        backgroundColor: const Color(0xFF1A1D2D),
        elevation: 0,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Semantics(
              button: true,
              label: 'بدء مشروع مونتاج يدوي جديد مجاناً',
              child: ElevatedButton.icon(
                onPressed: () => _onToolPressed(context, 'مونتاج يدوي جديد'),
                icon: const Icon(Icons.video_library, size: 28),
                label: const Padding(
                  padding: EdgeInsets.symmetric(vertical: 16.0),
                  child: Text(
                    'ابدأ مونتاج جديد (مجاني 100%)',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF6C63FF),
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 20),
            const Text(
              'الأدوات السريعة والذكية',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            Expanded(
              child: ListView.builder(
                itemCount: tools.length,
                itemBuilder: (context, index) {
                  final tool = tools[index];
                  return Semantics(
                    button: true,
                    label: '${tool['title']}. ${tool['desc']}',
                    child: Card(
                      margin: const EdgeInsets.only(bottom: 12),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: ListTile(
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 10,
                        ),
                        leading: CircleAvatar(
                          backgroundColor: (tool['color'] as Color).withOpacity(0.2),
                          child: Icon(tool['icon'], color: tool['color']),
                        ),
                        title: Text(
                          tool['title'],
                          style: const TextStyle(
                            fontSize: 17,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        subtitle: Padding(
                          padding: const EdgeInsets.only(top: 4.0),
                          child: Text(
                            tool['desc'],
                            style: const TextStyle(color: Colors.white70),
                          ),
                        ),
                        trailing: const Icon(Icons.arrow_forward_ios, size: 18),
                        onTap: () => _onToolPressed(context, tool['title']),
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
